// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later

// The lock screen of the shell package, as the build stages it, with stand-ins
// for what kscreenlocker's greeter gives it. The person here is made up. The
// greeter itself is not run here (docs/lock-screen.md says how to).

#include <KLocalizedQmlContext>

#include <QDBusConnection>
#include <QDBusError>
#include <QDBusMessage>
#include <QDBusVariant>
#include <QDBusVirtualObject>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QElapsedTimer>
#include <QFont>
#include <QFontDatabase>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QJSValue>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMutex>
#include <QProcess>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlPropertyMap>
#include <QQuickItem>
#include <QQuickView>
#include <QScopeGuard>
#include <QScreen>
#include <QRegularExpression>
#include <QSignalSpy>
#include <QStandardPaths>
#include <QTemporaryDir>
#include <QTemporaryFile>
#include <QPointingDevice>
#include <QTest>
#include <QThread>
#include <QTouchEvent>
#include <QtMath>

#include <memory>

#include <unistd.h>

using namespace Qt::StringLiterals;

// The greeter's PamAuthenticators, without PAM. The password is "secret".
class Authenticator : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString prompt MEMBER prompt NOTIFY promptChanged)
    Q_PROPERTY(QString promptForSecret MEMBER promptForSecret NOTIFY promptForSecretChanged)
    Q_PROPERTY(QString infoMessage MEMBER infoMessage NOTIFY infoMessageChanged)
    Q_PROPERTY(QString errorMessage MEMBER errorMessage NOTIFY errorMessageChanged)
    Q_PROPERTY(int authenticatorTypes MEMBER types NOTIFY authenticatorTypesChanged)
    Q_PROPERTY(bool hadPrompt MEMBER hadPrompt NOTIFY hadPromptChanged)
    // Plasma 6.8's; undefined in QML until a test sets them, as before 6.8.
    Q_PROPERTY(QVariant authenticator MEMBER selected NOTIFY authenticatorChanged)
    Q_PROPERTY(QVariant inPasswordDelay MEMBER inPasswordDelay NOTIFY inPasswordDelayChanged)
public:
    enum Type { Fingerprint = 1, Smartcard = 2 };
    Q_ENUM(Type)

    QString prompt, promptForSecret, infoMessage, errorMessage;
    QVariant selected, inPasswordDelay;
    int types = 0;
    bool hadPrompt = false, needsPassword = true, unlocked = false;
    int started = 0, stopped = 0;
    QStringList responses;

    Q_INVOKABLE void startAuthenticating()
    {
        ++started;
        if (!needsPassword) {
            unlocked = true;
            Q_EMIT succeeded();
        } else if (!hadPrompt) {
            hadPrompt = true;
            promptForSecret = u"Password: "_s;
            Q_EMIT promptForSecretChanged();
        }
    }
    Q_INVOKABLE void stopAuthenticating() { ++stopped; }
    Q_INVOKABLE void respond(const QByteArray &response)
    {
        responses << QString::fromUtf8(response);
        if (response == "secret") {
            unlocked = true;
            Q_EMIT succeeded();
        } else {
            Q_EMIT failed(0, nullptr);
        }
    }
Q_SIGNALS:
    void promptChanged();
    void promptForSecretChanged();
    void infoMessageChanged();
    void errorMessageChanged();
    void authenticatorTypesChanged();
    void hadPromptChanged();
    void authenticatorChanged();
    void inPasswordDelayChanged();
    void succeeded();
    void failed(int what, QObject *authenticator);
    void noninteractiveError(int what, QObject *authenticator);
};

// Plasma's SessionManagement, which would really do it.
class Session : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool canSwitchUser MEMBER user NOTIFY changed)
    Q_PROPERTY(bool canSuspend MEMBER suspends NOTIFY changed)
    Q_PROPERTY(bool canHibernate MEMBER hibernates NOTIFY changed)
    Q_PROPERTY(bool canReboot MEMBER reboots NOTIFY changed)
    Q_PROPERTY(bool canShutdown MEMBER shutsDown NOTIFY changed)
public:
    bool user = true, suspends = true, hibernates = false, reboots = true, shutsDown = true;
    QStringList asked;
    Q_INVOKABLE void switchUser() { asked << u"user"_s; }
    Q_INVOKABLE void suspend() { asked << u"suspend"_s; }
    Q_INVOKABLE void hibernate() { asked << u"hibernate"_s; }
    // What the lock screen must never ask for.
    Q_INVOKABLE void requestReboot(int = 0) { asked << u"reboot"_s; }
    Q_INVOKABLE void requestShutdown(int = 0) { asked << u"shutdown"_s; }
    Q_INVOKABLE void requestLogout(int = 0) { asked << u"logout"_s; }
    Q_INVOKABLE void requestLogoutPrompt() { asked << u"logout"_s; }
Q_SIGNALS:
    void changed();
};

// The greeter's WallpaperItem, as far as the lock screen asks it.
class Wallpaper : public QQuickItem
{
    Q_OBJECT
    Q_PROPERTY(QString pluginName MEMBER pluginName NOTIFY changed)
    Q_PROPERTY(QVariantMap configuration MEMBER configuration NOTIFY changed)
public:
    QString pluginName = u"org.kde.image"_s;
    QVariantMap configuration;
Q_SIGNALS:
    void changed();
};

// A service on the test's own bus that writes down all it is asked, and answers
// RecallCount. With `hangs` it answers nothing.
class Service : public QDBusVirtualObject
{
    Q_OBJECT
public:
    QStringList calls;
    QStringList handovers;
    int count = 0;
    bool hangs = false;
    QDBusConnection bus;

    explicit Service(const QString &name)
        : bus(QDBusConnection::connectToBus(QDBusConnection::SessionBus, name))
        , m_name(name)
    {
        bus.registerVirtualObject(u"/"_s, this, QDBusConnection::SubPath);
        owned = bus.registerService(name);
    }
    ~Service() override
    {
        bus.unregisterService(m_name);
        QDBusConnection::disconnectFromBus(m_name);
    }
    bool owned = false;
    QString introspect(const QString &) const override { return {}; }
    bool handleMessage(const QDBusMessage &message, const QDBusConnection &connection) override
    {
        QStringList words{message.path(), message.interface(), message.member()};
        if (message.member() == u"UnlockFrom"_s && message.signature() == u"s"_s)
            handovers << message.arguments().constFirst().toString();
        else
            for (const QVariant &argument : message.arguments())
                words << argument.toString();
        calls << words.join(u' ');
        if (!hangs && message.member() == u"Get"_s)
            return connection.send(message.createReply(QVariant::fromValue(QDBusVariant(count))));
        return true; // as one that hangs: no answer
    }

private:
    QString m_name;
};

// KWin's on-screen keyboard on the test's own bus (org.kde.KWin
// /VirtualKeyboard), as both KWin 6.6 (with `enabled`) and 6.7 and later
// (without it) offer it. It writes down what it is asked; forceActivate shows
// the keyboard and setting `active` to false hides it, as KWin does.
// Plasma's module reads its properties with calls that wait, so it answers from
// a thread of its own: in this one it could not answer while the call waits.
class KWinKeyboard : public QDBusVirtualObject
{
    Q_OBJECT
public:
    QVariantMap properties{{u"available"_s, true}, {u"active"_s, false}, {u"visible"_s, false}, {u"activeClientSupportsTextInput"_s, true}};
    QDBusConnection bus;
    explicit KWinKeyboard(bool hasEnabled)
        : bus(QDBusConnection::connectToBus(QDBusConnection::SessionBus, u"kwin"_s))
    {
        if (hasEnabled)
            properties.insert(u"enabled"_s, false);
        moveToThread(&m_thread);
        m_thread.start();
        bus.registerVirtualObject(u"/VirtualKeyboard"_s, this);
        owned = bus.registerService(u"org.kde.KWin"_s);
    }
    ~KWinKeyboard() override
    {
        bus.unregisterService(u"org.kde.KWin"_s);
        bus.unregisterObject(u"/VirtualKeyboard"_s);
        m_thread.quit();
        m_thread.wait();
        QDBusConnection::disconnectFromBus(u"kwin"_s);
    }
    bool owned = false;
    /// What it was asked so far, as "name=value" for a property set and the
    /// name for a call.
    QStringList calls() const
    {
        QMutexLocker lock(&m_mutex);
        return m_calls;
    }
    void forget()
    {
        QMutexLocker lock(&m_mutex);
        m_calls.clear();
    }
    void note(const QString &what)
    {
        QMutexLocker lock(&m_mutex);
        m_calls << what;
    }
    QString introspect(const QString &) const override { return {}; }
    void set(const QString &name, const QVariant &value)
    {
        properties.insert(name, value);
        bus.send(QDBusMessage::createSignal(u"/VirtualKeyboard"_s, u"org.kde.kwin.VirtualKeyboard"_s, name + u"Changed"_s));
    }
    bool handleMessage(const QDBusMessage &message, const QDBusConnection &connection) override
    {
        const QVariantList args = message.arguments();
        const QString member = message.member();
        if (member == u"Get"_s && args.size() == 2) {
            const QString name = args.at(1).toString();
            if (!properties.contains(name))
                return connection.send(message.createErrorReply(QDBusError::UnknownProperty, name));
            return connection.send(message.createReply(QVariant::fromValue(QDBusVariant(properties.value(name)))));
        }
        if (member == u"GetAll"_s)
            return connection.send(message.createReply(QVariant::fromValue(properties)));
        if (member == u"Set"_s && args.size() == 3) {
            const QString name = args.at(1).toString();
            const QVariant value = args.at(2).value<QDBusVariant>().variant();
            note(name + u'=' + value.toString());
            if (!properties.contains(name))
                return connection.send(message.createErrorReply(QDBusError::UnknownProperty, name));
            set(name, value);
            if (name == u"active"_s && !value.toBool())
                set(u"visible"_s, false);
            return connection.send(message.createReply());
        }
        if (member == u"willShowOnActive"_s)
            return connection.send(message.createReply(false));
        note(member);
        if (member == u"forceActivate"_s) {
            set(u"active"_s, true);
            set(u"visible"_s, true);
        }
        return connection.send(message.createReply());
    }

private:
    QThread m_thread;
    mutable QMutex m_mutex;
    QStringList m_calls;
};

static QStringList s_warnings;

// Qt Virtual Keyboard before 6.8.3, which Plasma's own lock screen loads here,
// keeps its InputContext by the engine's address, also when that engine is gone,
// and crashes with a later engine in the same place (tick-tock-themes,
// docs/login-screen.md). So there every engine stays for good.
static QQmlEngine *newEngine(QObject *owner)
{
#if QT_VERSION < QT_VERSION_CHECK(6, 8, 3)
    Q_UNUSED(owner)
    static auto *const all = new QObject; // never deleted: at exit it is too late
    return new QQmlEngine(all);
#else
    return new QQmlEngine(owner);
#endif
}

// One greeter: an engine that every screen's view shares.
struct Greeter {
    Authenticator authenticator;
    Session session;
    QQmlPropertyMap config;
    QObject owner; // of the engine, so that the views go first
    QQmlEngine &engine = *newEngine(&owner);
    int unlocks = 0; // as the greeter: quitting counts only when unlocked
    QUrl source;
    std::vector<std::unique_ptr<QQuickView>> views;

    explicit Greeter(const QString &folder = QStringLiteral(LOCK_SCREEN), const QString &modules = QStringLiteral(QML_IMPORT_DIR))
        : source(QUrl::fromLocalFile(folder + u"/LockScreen.qml"_s))
    {
        if (modules != QStringLiteral(QML_IMPORT_DIR)) { // which is also this program's own folder
            QStringList paths = engine.importPathList();
            paths.removeIf([](const QString &path) { return QFileInfo(path).canonicalFilePath() == QFileInfo(QStringLiteral(QML_IMPORT_DIR)).canonicalFilePath(); });
            engine.setImportPathList(paths);
        }
        engine.addImportPath(modules);
        config.insert(u"alwaysShowClock"_s, true);
        config.insert(u"hideClockWhenIdle"_s, false);
        config.insert(u"showMediaControls"_s, true);
        engine.rootContext()->setContextObject(new KLocalizedQmlContext(&engine));
        engine.rootContext()->setContextProperty(u"authenticator"_s, &authenticator);
        engine.rootContext()->setContextProperty(u"config"_s, &config);
        engine.rootContext()->setContextProperty(u"kscreenlocker_userName"_s, u"Alex"_s);
        engine.rootContext()->setContextProperty(u"kscreenlocker_userImage"_s, QString());
        QObject::connect(&engine, &QQmlEngine::quit, &authenticator, [this] { unlocks += authenticator.unlocked; });
        auto *wallpaper = new Wallpaper;
        wallpaper->setParent(&authenticator);
        engine.rootContext()->setContextProperty(u"wallpaper"_s, wallpaper);
    }
    ~Greeter() { views.clear(); }

    bool show(QSize size = {1920, 1080}, int screen = 0)
    {
        auto *view = new QQuickView(&engine, nullptr);
        views.emplace_back(view);
        view->setColor(Qt::black);
        view->setResizeMode(QQuickView::SizeRootObjectToView);
        view->resize(size);
        view->setScreen(QGuiApplication::screens().at(screen));
        view->setPosition(QGuiApplication::screens().at(screen)->geometry().topLeft());
        view->setSource(source);
        if (view->status() != QQuickView::Ready)
            return false;
        view->show();
        view->requestActivate();
        if (!QTest::qWaitForWindowActive(view))
            return false;
        if (QQuickItem *ember = item("ember", int(views.size()) - 1))
            ember->setProperty("session", QVariant::fromValue<QObject *>(&session));
        view->rootObject()->setProperty("viewVisible", true);
        view->rootObject()->setProperty("locked", true);
        return true;
    }
    QQuickItem *root(int view = 0) const { return views.at(view)->rootObject(); }
    QQuickItem *item(const char *name, int view = 0) const { return root(view)->findChild<QQuickItem *>(QLatin1String(name)); }
    bool isEmber() const { return item("ember"); }
    QRectF rect(const char *name) const
    {
        QQuickItem *i = item(name);
        return i->mapRectToScene(QRectF(0, 0, i->width(), i->height()));
    }
    bool awake(int view = 0) const { return item("ember", view)->property("uiVisible").toBool(); }
    bool atLogin(int view = 0) const
    {
        return QTest::qWaitFor([=, this] { return item("login", view)->opacity() == 1 && item("ember", view)->property("home").toReal() == 0 && item("stage", view)->opacity() == 1; }, 3000);
    }
    bool atClock(int view = 0) const
    {
        return QTest::qWaitFor([=, this] { return item("login", view)->opacity() == 0 && item("ember", view)->property("home").toReal() == 1 && item("stage", view)->opacity() == 1; }, 3000);
    }
    /// All that loads after the field has had its turn.
    bool complete(int view = 0) const
    {
        return QTest::qWaitFor([=, this] { return item("ember", view)->property("extras").toInt() >= 6; }, 3000);
    }
    /// A click on the picture; true when the lock pie is open.
    bool openPie()
    {
        click("avatar");
        return QTest::qWaitFor([this] { return pieOpen(); }, 10000);
    }
    /// The pie's slices as the lock screen makes them, by their ids. It makes no
    /// empty place: one would come out as "gap".
    QStringList slices() const
    {
        QVariant all;
        QMetaObject::invokeMethod(item("ember"), "slices", Q_RETURN_ARG(QVariant, all));
        QStringList out;
        for (const QVariant &each : list(all)) {
            const QVariantMap slice = each.toMap();
            out << (slice.value(u"gap"_s).toBool() ? u"gap"_s : slice.value(u"id"_s).toString());
        }
        return out;
    }
    static QVariantList list(const QVariant &value) { return (value.canConvert<QJSValue>() ? value.value<QJSValue>().toVariant() : value).toList(); }
    static QVariantMap map(const QVariant &value) { return (value.canConvert<QJSValue>() ? value.value<QJSValue>().toVariant() : value).toMap(); }
    /// The two for the keyboard, as the buttons under the field have them, here
    /// set by hand instead of by this computer.
    void offer(bool keyboard, bool layout)
    {
        item("onScreenKeyboard")->setProperty("on", keyboard);
        item("layout")->setProperty("on", layout);
    }
    /// The open pie's slices as the engine lays them out: id, and where its middle is.
    QList<std::pair<QString, qreal>> drawn() const
    {
        QList<std::pair<QString, qreal>> out;
        for (const QVariant &each : list(map(item("pieName")->property("level")).value(u"slices"_s))) {
            const QVariantMap slice = map(each);
            out << std::pair(slice.value(u"gap"_s).toBool() ? u"gap"_s : slice.value(u"id"_s).toString(), slice.value(u"center"_s).toReal());
        }
        return out;
    }
    /// The id of the slice that is pointed at, or "" for none.
    QString aimed() const { return map(item("pieName")->property("slice")).value(u"id"_s).toString(); }
    bool pieOpen() const { return item("pie")->property("open").toBool(); }
    /// Where a slice is drawn: `angle` clockwise from 12, `far` from the middle.
    QPoint slice(qreal angle, qreal far = 180) const
    {
        const qreal a = qDegreesToRadians(angle);
        return (rect("avatar").center() + QPointF(std::sin(a), -std::cos(a)) * far).toPoint();
    }
    void pointAt(QPoint at)
    {
        QTest::mouseMove(views[0].get(), at - QPoint(3, 3));
        QTest::qWait(30);
        QTest::mouseMove(views[0].get(), at);
        QTest::qWait(30);
    }
    /// Pressed on a slice and pulled outward, far past the rim.
    void pull(qreal angle)
    {
        pointAt(slice(angle));
        QTest::mousePress(views[0].get(), Qt::LeftButton, {}, slice(angle));
        for (qreal far = 180; far <= 460; far += 20) {
            QTest::mouseMove(views[0].get(), slice(angle, far));
            QTest::qWait(10);
        }
        QTest::mouseRelease(views[0].get(), Qt::LeftButton, {}, slice(angle, 460));
        QTest::qWait(100);
    }
    QString typed(int view = 0) const { return item("password", view)->property("text").toString(); }
    QString status() const { return item("status")->property("text").toString(); }
    void key(int key, Qt::KeyboardModifiers modifiers = {}, int view = 0) { QTest::keyClick(views.at(view).get(), Qt::Key(key), modifiers); }
    void type(const char *text, int view = 0)
    {
        for (; *text; ++text)
            QTest::keyClick(views.at(view).get(), *text);
    }
    /// Whichever of Plasma's it is: the installed one, or the stand-in for the
    /// greeter's own where this Plasma's needs the greeter.
    bool unlocksWithThePassword()
    {
        auto *shown = item("ui")->property("item").value<QQuickItem *>();
        if (!shown || isEmber())
            return false;
        type("secret");
        if (!views[0]->activeFocusItem() || views[0]->activeFocusItem()->property("text").toString() != u"secret"_s)
            return false;
        for (const int x : {300, 320, 340}) // Plasma's takes Enter once it shows itself
            QTest::mouseMove(views[0].get(), {x, 300});
        return QTest::qWaitFor([this] { key(Qt::Key_Return); return unlocks > 0; }, 3000);
    }
    /// Awake, with Switch User at 12 o'clock and Sleep at 6.
    bool ready()
    {
        if (!show() || !atClock())
            return false;
        offer(false, false);
        root()->setProperty("suspendToRamSupported", true);
        key(Qt::Key_Shift);
        return atLogin() && slices() == QStringList{u"user"_s, u"sleep"_s};
    }
    void click(const char *name) { QTest::mouseClick(views.at(0).get(), Qt::LeftButton, {}, rect(name).center().toPoint()); }
};

class LockScreenTest : public QObject
{
    Q_OBJECT

    static void globalTheme(const QString &package)
    {
        const QString dir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        QDir().mkpath(dir);
        QFile file(dir + u"/kdeglobals"_s);
        if (file.open(QIODevice::WriteOnly | QIODevice::Truncate))
            file.write("[KDE]\nLookAndFeelPackage=" + package.toUtf8() + "\n");
    }
    static void allEffects(const QByteArray &value)
    {
        QFile file(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + u"/ticktockrc"_s);
        if (file.open(QIODevice::WriteOnly | QIODevice::Truncate))
            file.write("[Animation]\nAllEffects=" + value + "\n");
    }
    /// The staged lock screen in a folder of its own, to break.
    static bool copy(const QString &to)
    {
        const QDir from(QStringLiteral(LOCK_SCREEN));
        bool ok = true;
        for (const QString &sub : {QString(), u"ember"_s, u"ember/dial"_s, u"ember/dial/images"_s, u"ember/images"_s}) {
            ok = ok && QDir(to).mkpath(sub.isEmpty() ? u"."_s : sub);
            for (const QString &name : QDir(from.filePath(sub)).entryList(QDir::Files))
                ok = ok && QFile::copy(from.filePath(sub) + u'/' + name, to + u'/' + sub + u'/' + name);
        }
        return ok;
    }

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterUncreatableType<Authenticator>("org.kde.kscreenlocker", 1, 0, "Authenticator", u"from the context"_s);
        qInstallMessageHandler([](QtMsgType type, const QMessageLogContext &, const QString &text) {
            // Plasma's audio module is not on every computer; EmberVolume.qml does without.
            if (type >= QtWarningMsg && text.contains("/lockscreen/ember/"_L1) && !text.contains("\"org.kde.plasma.private.volume\" is not installed"_L1))
                s_warnings << text;
            fprintf(stderr, "%s\n", qPrintable(text));
        });
    }
    void init()
    {
        s_warnings.clear();
        globalTheme(u"org.ticktock.ember.desktop"_s);
        allEffects("normal");
    }
    void cleanup() { QVERIFY2(s_warnings.isEmpty(), qPrintable(s_warnings.join(u'\n'))); }

    // Ember's with Ember; with any other global theme Plasma's, as it is.
    void whoseItIs_data()
    {
        QTest::addColumn<bool>("ember");
        QTest::addColumn<bool>("still");
        QTest::newRow("org.ticktock.ember.desktop") << true << false;
        QTest::newRow("org.ticktock.ember.still.desktop") << true << true;
        QTest::newRow("org.kde.breezedark.desktop") << false << false;
        QTest::newRow("") << false << false;
    }
    void whoseItIs()
    {
        QFETCH(bool, ember);
        QFETCH(bool, still);
        globalTheme(QString::fromLatin1(QTest::currentDataTag()));
        Greeter g;
        QVERIFY(g.show());
        QCOMPARE(g.isEmber(), ember);
        if (ember) {
            QCOMPARE(g.item("ember")->property("still").toBool(), still);
            return;
        }
        QVERIFY(g.unlocksWithThePassword());
    }

    // Nobody is there: the clock, which draws once a second. The first key is typed.
    void theFirstKeyIsKept()
    {
        Greeter g;
        QVERIFY(g.show() && g.atClock());
        const QTime now = QTime::currentTime();
        QVERIFY(qAbs(g.item("ring")->property("time").toInt() - (now.hour() * 60 + now.minute())) % 1439 <= 1);
        QTRY_COMPARE(g.item("ring")->property("lit").toInt(), QTime::currentTime().second() + 1);
        QVERIFY(!g.item("time")->property("text").toString().isEmpty());
        QVERIFY(!g.item("date")->property("text").toString().contains(QString::number(QDate::currentDate().year())));
        QVERIFY(!g.item("login")->isVisible());
        QTRY_VERIFY(!g.item("cover")->isVisible());
        QVERIFY(g.complete());
        QTest::qWait(1500); // what comes in softly
        QSignalSpy frames(g.views[0].get(), &QQuickWindow::frameSwapped);
        QTest::qWait(2000);
        QVERIFY2(frames.count() <= 3, qPrintable(QString::number(frames.count())));
        const int started = g.authenticator.started;
        g.type("s");
        QVERIFY(g.awake());
        QVERIFY(g.authenticator.started > started);
        g.type("ecret"); // while the clock moves
        QCOMPARE(g.typed(), u"secret"_s);
        QVERIFY(g.atLogin());
        QCOMPARE(g.typed(), u"secret"_s);
        g.key(Qt::Key_Return);
        QCOMPARE(g.authenticator.responses, QStringList{u"secret"_s});
        QCOMPARE(g.unlocks, 1);
        // The field has not the focus when the greeter ends (QTBUG-55460).
        QVERIFY(!g.views[0]->activeFocusItem()->inherits("QQuickTextInput"));
    }

    // What only wakes it: Enter sends no empty password, Escape does nothing.
    void whatWakesIt()
    {
        Greeter g;
        QVERIFY(g.show() && g.atClock());
        g.key(Qt::Key_Escape);
        QVERIFY(!g.awake());
        g.key(Qt::Key_Return);
        QVERIFY(g.awake());
        QVERIFY(g.authenticator.responses.isEmpty());
        g.key(Qt::Key_Escape);
        QVERIFY(!g.awake() && g.atClock());
        g.key(Qt::Key_Tab); // the field keeps the focus
        QVERIFY(g.awake());
        g.type("a");
        QCOMPARE(g.typed(), u"a"_s);
        g.key(Qt::Key_Escape);
        QVERIFY(g.atClock());
        QCOMPARE(g.typed(), QString());
        QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, {300, 300});
        QVERIFY(g.awake());
        g.key(Qt::Key_Escape);
        QVERIFY(g.atClock());
        // The pointer is where it was; then it moves.
        QTest::mouseMove(g.views[0].get(), {310, 300});
        QTRY_VERIFY((QTest::mouseMove(g.views[0].get(), {g.awake() ? 310 : 320, 300}), g.awake()));
    }

    // The login goes with the pointer to another screen. A finger ends the hover
    // too, but the pointer went nowhere: the login and its buttons stay.
    void whatThePointerTakesAway()
    {
        QCOMPARE(QGuiApplication::screens().size(), 2);
        Greeter g;
        QVERIFY(g.show() && g.complete());
        QTest::mouseMove(g.views[0].get(), {310, 300});
        QTRY_VERIFY((QTest::mouseMove(g.views[0].get(), {g.awake() ? 310 : 320, 300}), g.awake()));
        QVERIFY(g.atLogin());
        static QPointingDevice *touch = QTest::createTouchDevice();
        QTest::touchEvent(g.views[0].get(), touch).press(0, QPoint(200, 200));
        QTest::touchEvent(g.views[0].get(), touch).release(0, QPoint(200, 200));
        QTest::qWait(100);
        QVERIFY(g.awake());
        // The pointer again, then gone.
        QTest::mouseMove(g.views[0].get(), {330, 300});
        QTest::qWait(100);
        QVERIFY(g.awake());
        QEvent leave(QEvent::Leave);
        QCoreApplication::sendEvent(g.views[0].get(), &leave);
        QTRY_VERIFY(!g.awake());
    }

    void backToTheClock()
    {
        Greeter g;
        QVERIFY(g.show());
        QCOMPARE(g.item("ember")->property("idleAfter").toInt(), 10000);
        g.item("ember")->setProperty("idleAfter", 1200);
        g.type("sec");
        QVERIFY(g.atLogin());
        QTest::qWait(300);
        g.type("r"); // it counts from the last key
        QTest::qWait(700);
        QVERIFY(g.awake());
        QTRY_VERIFY(!g.awake());
        QCOMPARE(g.typed(), QString()); // nothing typed is left
        QVERIFY(g.atClock());
        g.type("secret");
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    void aWrongPassword()
    {
        Greeter g;
        QVERIFY(g.show());
        g.item("ember")->setProperty("capsLock", false);
        g.type("SECRET");
        QVERIFY(g.atLogin());
        QCOMPARE(g.status(), QString());
        QVERIFY(!g.item("capsLock")->isVisible());
        g.item("ember")->setProperty("capsLock", true);
        QVERIFY(g.item("capsLock")->isVisible());
        QCOMPARE(g.item("ring")->property("color").value<QColor>(), QColor(u"#ffb23f"_s));
        g.key(Qt::Key_Return);
        QCOMPARE(g.authenticator.responses, QStringList{u"SECRET"_s});
        QCOMPARE(g.status(), u"Unlocking failed"_s);
        QCOMPARE(g.unlocks, 0);
        QVERIFY(g.item("ring")->property("color").value<QColor>() != QColor(u"#ffb23f"_s));
        QCOMPARE(g.item("ring")->property("lit").toInt(), 60);
        // As Plasma's: nothing can be typed for three seconds. Then it is empty,
        // has the focus, and the authenticator is started again.
        QVERIFY(!g.item("password")->isEnabled());
        const int started = g.authenticator.started;
        g.type("x");
        QCOMPARE(g.authenticator.responses.size(), 1);
        QTRY_VERIFY_WITH_TIMEOUT(g.item("password")->isEnabled(), 4000);
        QCOMPARE(g.authenticator.started, started + 1);
        QCOMPARE(g.typed(), QString());
        QCOMPARE(g.item("password")->property("shake").toReal(), 0.0);
        QTRY_COMPARE(g.status(), QString());
        g.type("secret");
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // PAM's own words, and the other readers.
    void messages()
    {
        Greeter g;
        g.authenticator.types = Authenticator::Fingerprint;
        QVERIFY(g.show());
        g.item("ember")->setProperty("capsLock", false);
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QVERIFY(g.item("fingerprint")->isVisible());
        QVERIFY(!g.item("smartcard")->isVisible());
        g.authenticator.infoMessage = u"<b>Plain</b>"_s;
        Q_EMIT g.authenticator.infoMessageChanged();
        QCOMPARE(g.status(), u"<b>Plain</b>"_s);
        QCOMPARE(g.item("status")->property("textFormat").toInt(), int(Qt::PlainText));
        g.authenticator.errorMessage = u"Worse"_s;
        Q_EMIT g.authenticator.errorMessageChanged();
        QCOMPARE(g.status(), u"<b>Plain</b>\nWorse"_s);
        Authenticator reader;
        reader.errorMessage = u"Swipe again"_s;
        Q_EMIT g.authenticator.noninteractiveError(Authenticator::Fingerprint, &reader);
        QCOMPARE(g.item("fingerprint")->property("text").toString(), u"Swipe again"_s);
        Q_EMIT g.authenticator.failed(Authenticator::Fingerprint, &reader); // not the password
        QVERIFY(g.item("password")->isEnabled());
    }

    // No password is asked for: a button unlocks, and only when it is seen.
    void withoutAPassword()
    {
        Greeter g;
        g.authenticator.needsPassword = false;
        QVERIFY(g.show() && g.atClock());
        g.key(Qt::Key_Return);
        QVERIFY(g.awake());
        QCOMPARE(g.unlocks, 0);
        QVERIFY(g.atLogin());
        QVERIFY(!g.item("password")->isVisible());
        QVERIFY(g.item("unlock")->isVisible());
        g.key(Qt::Key_Escape);
        QVERIFY(g.atClock());
        for (const int key : {int(Qt::Key_Space), int(Qt::Key_Return)}) {
            g.key(key);
            QCOMPARE(g.unlocks, 0);
            QVERIFY(g.atLogin());
            g.key(Qt::Key_Escape);
            QVERIFY(g.atClock());
        }
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
        g.click("unlock");
        QCOMPARE(g.unlocks, 2);
    }

    // At the login the parts are where the login screen has them; only the
    // picture is higher, by what its ring needs.
    void asTheLoginScreen()
    {
        Greeter g;
        QVERIFY(g.show());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QCOMPARE(g.rect("avatar"), QRectF(880, 380, 160, 160));
        QCOMPARE(g.rect("password"), QRectF(740, 660, 440, 68));
        QCOMPARE(g.item("ring")->position(), QPointF(960, 460));
        QCOMPARE(g.item("ring")->property("radius").toReal(), 100.0);
        // Without a scale of its own a larger screen has all of it as much larger.
        Greeter large;
        QVERIFY(large.show({3440, 1440}));
        QVERIFY(large.atClock());
        QVERIFY(qAbs(large.item("ring")->property("radius").toReal() - 302.0 * 1440 / 1080) < 0.01);
        large.key(Qt::Key_Shift);
        QVERIFY(large.atLogin());
        const QRectF field = large.rect("password");
        QVERIFY(qAbs(field.x() - (1720 - 220 * 4 / 3.0)) < 0.01 && qAbs(field.y() - 880) < 0.01 && qAbs(field.width() - 440 * 4 / 3.0) < 0.01);
    }

    void nothingOverlaps_data()
    {
        QTest::addColumn<QSize>("size");
        for (const QSize size : {QSize(800, 600), QSize(1024, 768), QSize(1280, 720), QSize(1280, 800), QSize(1280, 1024), QSize(1366, 768), QSize(1920, 1080), QSize(2560, 1440), QSize(3440, 1440), QSize(3840, 2160), QSize(1080, 1920)})
            QTest::newRow(qPrintable(u"%1x%2"_s.arg(size.width()).arg(size.height()))) << size;
    }
    void nothingOverlaps()
    {
        QFETCH(QSize, size);
        QLocale::setDefault(QLocale(u"en_US"_s)); // AM and PM take the most room
        const auto back = qScopeGuard([] { QLocale::setDefault(QLocale::system()); });
        // All there can be: stand-ins as large as the real ones, and weather,
        // which has no source yet.
        QTemporaryDir dir;
        QVERIFY(copy(dir.path()));
        const auto standIn = [&](const QString &name, int width, int height) {
            QFile file(dir.filePath(u"ember/"_s + name));
            return file.open(QIODevice::WriteOnly | QIODevice::Truncate)
                && file.write(u"import QtQuick\nItem { property real unit: 1; property bool there: true; signal used(); width: %1 * unit; height: %2 * unit }\n"_s.arg(width).arg(height).toUtf8()) > 0;
        };
        QVERIFY(standIn(u"EmberMediaControls.qml"_s, 400, 128) && standIn(u"Weather.qml"_s, 260, 50) && standIn(u"EmberBattery.qml"_s, 70, 20)
                && standIn(u"EmberNetwork.qml"_s, 22, 22) && standIn(u"EmberVolume.qml"_s, 22, 22));
        Greeter g(dir.path());
        g.authenticator.types = Authenticator::Fingerprint | Authenticator::Smartcard;
        QVERIFY(g.show(size));
        g.item("ember")->setProperty("weather", u"Weather.qml"_s);
        g.item("ember")->setProperty("capsLock", true);
        QVERIFY(g.complete());
        QVERIFY(g.item("media")->isVisible() && g.item("weather")->isVisible());
        const QRectF screen(QPointF(), size);
        const auto check = [&](QList<QPair<const char *, QRectF>> parts) {
            parts.removeIf([](const auto &part) { return part.second.isEmpty(); });
            for (int i = 0; i < parts.size(); ++i) {
                if (!screen.contains(parts[i].second))
                    return u"%1 is outside"_s.arg(QLatin1String(parts[i].first));
                for (int j = 0; j < i; ++j)
                    if (parts[i].second.intersects(parts[j].second))
                        return u"%1 and %2"_s.arg(QLatin1String(parts[j].first), QLatin1String(parts[i].first));
            }
            return QString();
        };
        const auto round = [&](const char *name) {
            const qreal r = g.item(name)->property("radius").toReal();
            return QRectF(g.item(name)->x() - r, g.item(name)->y() - r, 2 * r, 2 * r);
        };
        // The band's halves go in under its middle.
        const auto band = [&] { return g.rect("left") | g.rect("core") | g.rect("right"); };
        const auto named = [&](const char *name) { return qMakePair(name, g.rect(name)); };
        QVERIFY(g.atClock());
        QCOMPARE(check({{"ring", round("ring")}, {"band", band()}, named("media"), named("weather")}), QString());
        QVERIFY(round("ring").contains(g.rect("time")) && round("ring").contains(g.rect("suffix")) && round("ring").contains(g.rect("date")));
        QVERIFY(qAbs(g.rect("time").center().x() - size.width() / 2.0) < 1); // the digits, whatever stands after them
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QVERIFY(g.item("buttons")->isVisible());
        g.authenticator.infoMessage = u"One\nTwo"_s;
        Q_EMIT g.authenticator.infoMessageChanged();
        QSignalSpy frames(g.views[0].get(), &QQuickWindow::frameSwapped); // the rows are laid out for one
        g.views[0]->update();
        QVERIFY(frames.wait());
        QCOMPARE(check({{"ring", round("ring")}, named("time"), named("date"), named("password"), named("capsLock"), named("status"),
                        named("fingerprint"), named("smartcard"), named("buttons"), named("left"), named("right"), named("media"), named("weather")}), QString());
        QVERIFY(round("ring").contains(g.rect("avatar").center()));
        QVERIFY(g.rect("media").top() > g.rect("weather").bottom()); // the other way round than at rest
    }

    // The clock moves there and back. Ember Still, and Ember with Tick-Tock's
    // animations off, fade: the clock is at one place or the other.
    void motion_data()
    {
        QTest::addColumn<QString>("theme");
        QTest::addColumn<QByteArray>("effects");
        QTest::addColumn<bool>("moves");
        QTest::newRow("Ember") << u"org.ticktock.ember.desktop"_s << QByteArray("normal") << true;
        QTest::newRow("Ember Still") << u"org.ticktock.ember.still.desktop"_s << QByteArray("normal") << false;
        QTest::newRow("Ember, animations off") << u"org.ticktock.ember.desktop"_s << QByteArray("off") << false;
    }
    void motion()
    {
        QFETCH(QString, theme);
        QFETCH(QByteArray, effects);
        QFETCH(bool, moves);
        globalTheme(theme);
        allEffects(effects);
        Greeter g;
        QVERIFY(g.show() && g.atClock());
        QQuickItem *ring = g.item("ring");
        QSet<int> places, shades;
        connect(ring, &QQuickItem::yChanged, ring, [&] { places << qRound(ring->y()); });
        connect(g.item("login"), &QQuickItem::opacityChanged, ring, [&] { shades << qRound(g.item("login")->opacity() * 100); });
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        const auto few = [&] { return places.size() <= 1; };
        QCOMPARE(few(), !moves);
        QVERIFY(shades.size() > 3); // it fades in, either way
        places.clear();
        g.key(Qt::Key_Escape);
        QVERIFY(g.atClock());
        QCOMPARE(few(), !moves);
        // Turned round in the middle it still ends where it should.
        g.key(Qt::Key_Shift);
        QTest::qWait(200);
        g.key(Qt::Key_Escape);
        QTest::qWait(100);
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
    }

    // Plasma's settings for the clock.
    void theClockSettings()
    {
        Greeter never;
        never.config.insert(u"alwaysShowClock"_s, false);
        QVERIFY(never.show());
        QVERIFY(!never.item("face")->isVisible());
        never.type("secret");
        QVERIFY(QTest::qWaitFor([&] { return never.item("login")->opacity() == 1; }, 3000));
        QVERIFY(!never.item("face")->isVisible());
        never.key(Qt::Key_Return);
        QCOMPARE(never.unlocks, 1);

        Greeter prompt;
        prompt.config.insert(u"hideClockWhenIdle"_s, true);
        QVERIFY(prompt.show());
        QVERIFY(!prompt.item("ring")->isVisible());
        QCOMPARE(prompt.item("time")->parentItem()->parentItem()->opacity(), 0.0);
        prompt.key(Qt::Key_Shift);
        QVERIFY(prompt.atLogin());
        QVERIFY(prompt.item("ring")->isVisible());
        QCOMPARE(prompt.item("time")->parentItem()->parentItem()->opacity(), 1.0);
    }

    void theButtons()
    {
        Greeter g;
        QVERIFY(g.show());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QVERIFY(g.item("switchUser")->isVisible());
        QCOMPARE(g.item("switchUser")->property("caption").toString(), u"Switch User"_s); // without the "&"
        g.click("switchUser");
        QCOMPARE(g.session.asked, QStringList{u"user"_s});
        // What is typed while a button has the focus goes to the password again.
        g.item("switchUser")->forceActiveFocus();
        g.type("xsecret");
        QCOMPARE(g.typed(), u"secret"_s);
        // Going to sleep clears it.
        QMetaObject::invokeMethod(g.root(), "clearPassword");
        QCOMPARE(g.typed(), QString());
        // A button only where there is something for it to do.
        g.session.user = false;
        Q_EMIT g.session.changed();
        QVERIFY(!g.item("switchUser")->isVisible());
    }

    // ---- the lock pie
    void thePie()
    {
        Greeter g;
        QVERIFY(g.show() && g.atClock());
        g.offer(false, false);
        QSignalSpy sleep(g.root(), SIGNAL(suspendToRam()));
        g.root()->setProperty("suspendToRamSupported", true);
        // Nothing of it is there before the picture is pressed, at rest neither.
        g.click("avatar");
        QVERIFY(g.atLogin());
        QVERIFY(!g.item("pie")->property("active").toBool());
        QVERIFY(g.openPie());
        QTRY_COMPARE(g.item("face")->opacity(), 0.0); // its rim would cut the time in two
        // Switch User and Sleep: Sleep at 6 o'clock.
        g.pointAt(g.slice(180));
        QTRY_VERIFY(g.item("pieName")->isVisible());
        QCOMPARE(g.aimed(), u"sleep"_s);
        QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(180));
        QTRY_COMPARE(sleep.count(), 1);
        QTRY_VERIFY(!g.pieOpen());
        QVERIFY(g.session.asked.isEmpty());
        // A letter shuts it and is typed.
        QVERIFY(g.openPie());
        g.type("secret");
        QCOMPARE(g.typed(), u"secret"_s);
        QTRY_VERIFY(!g.pieOpen());
        // Escape shuts it, and only it.
        QVERIFY(g.openPie());
        g.key(Qt::Key_Escape);
        QTRY_VERIFY(!g.pieOpen());
        QVERIFY(g.awake());
        QCOMPARE(g.typed(), u"secret"_s);
        // Left alone it goes with the login.
        QVERIFY(g.openPie());
        g.item("ember")->setProperty("idleAfter", 300);
        g.pointAt(g.slice(0));
        QTRY_VERIFY(!g.awake());
        QTRY_VERIFY(!g.pieOpen());
        g.type("secret");
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // The shared press and hold on the picture (500 ms within 12 px), and the
    // stroke it goes on as: aimed as it moves, chosen as it is let go (artbook
    // rule 2.17). A finger and the mouse's button alike.
    void thePictureHeld_data()
    {
        QTest::addColumn<bool>("finger");
        QTest::newRow("finger") << true;
        QTest::newRow("mouse") << false;
    }
    void thePictureHeld()
    {
        QFETCH(bool, finger);
        Greeter g;
        QVERIFY(g.ready());
        QSignalSpy sleep(g.root(), SIGNAL(suspendToRam()));
        QQuickView *view = g.views[0].get();
        static QPointingDevice *touch = QTest::createTouchDevice();
        const auto press = [&](QPoint at) { finger ? void(QTest::touchEvent(view, touch).press(0, at)) : QTest::mousePress(view, Qt::LeftButton, {}, at); };
        const auto move = [&](QPoint at) { finger ? void(QTest::touchEvent(view, touch).move(0, at)) : QTest::mouseMove(view, at); };
        const auto lift = [&](QPoint at) { finger ? void(QTest::touchEvent(view, touch).release(0, at)) : QTest::mouseRelease(view, Qt::LeftButton, {}, at); };
        const QPoint picture = g.rect("avatar").center().toPoint();
        const auto slide = [&](qreal angle) {
            for (const qreal far : {40, 90, 140, 180}) {
                move(g.slice(angle, far));
                QTest::qWait(20);
            }
        };
        // Held until the pie is there.
        const auto hold = [&] {
            press(picture);
            QTest::qWait(250);
            if (g.pieOpen())
                return false;
            return QTest::qWaitFor([&] { return g.pieOpen(); }, 10000);
        };
        const auto shut = [&] {
            g.key(Qt::Key_Escape);
            return QTest::qWaitFor([&] { return !g.pieOpen(); });
        };

        // Let go before the pie was loaded, here with the timer late too: it
        // opens as after a click, and nothing is chosen.
        press(picture);
        QThread::msleep(600);
        lift(picture);
        QTRY_VERIFY_WITH_TIMEOUT(g.pieOpen(), 10000);
        QVERIFY(shut());

        // Hold, slide, lift.
        QVERIFY(hold());
        slide(180);
        QTRY_COMPARE(g.aimed(), u"sleep"_s);
        QCOMPARE(sleep.count(), 0);
        lift(g.slice(180));
        QTRY_COMPARE(sleep.count(), 1);
        QTRY_VERIFY(!g.pieOpen());

        // Held and lifted where it is: the pie stays, for a tap.
        QVERIFY(hold());
        lift(picture);
        QTest::qWait(200);
        QVERIFY(g.pieOpen());
        press(g.slice(180));
        QTest::qWait(50);
        lift(g.slice(180));
        QTRY_COMPARE(sleep.count(), 2);
        QTRY_VERIFY(!g.pieOpen());

        // Moved meanwhile: no hold.
        press(picture);
        move(picture + QPoint(14, 0));
        QTest::qWait(900);
        QVERIFY(!g.pieOpen());
        move(g.slice(90));
        lift(g.slice(90));
        QTest::qWait(100);
        QVERIFY(!g.pieOpen());

        if (finger) {
            // A second finger before the hold: nothing opens.
            press(picture);
            QTest::qWait(50);
            QTest::touchEvent(view, touch).stationary(0).press(1, g.slice(180));
            QTest::qWait(900);
            QTest::touchEvent(view, touch).stationary(0).release(1, g.slice(180));
            lift(picture);
            QTest::qWait(100);
            QVERIFY(!g.pieOpen());
            // After it, on a slice: neither finger chooses, whichever is up first.
            for (const int first : {1, 0}) {
                QVERIFY(hold());
                QTest::touchEvent(view, touch).stationary(0).press(1, g.slice(180));
                QTest::qWait(50);
                QTest::touchEvent(view, touch).move(0, g.slice(0)).stationary(1);
                QTest::qWait(50);
                QTest::touchEvent(view, touch).stationary(1 - first).release(first, g.slice(first ? 180 : 0));
                QTest::qWait(50);
                QTest::touchEvent(view, touch).release(1 - first, g.slice(first ? 0 : 180));
                QTest::qWait(200);
                QVERIFY(g.pieOpen());
                QCOMPARE(sleep.count(), 2);
                QVERIFY(g.session.asked.isEmpty());
                QVERIFY(shut());
            }
            // The touch is lost over a slice.
            QVERIFY(hold());
            slide(180);
            QTouchEvent cancel(QEvent::TouchCancel, touch);
            QCoreApplication::sendEvent(view, &cancel);
            QTest::qWait(200);
            QCOMPARE(sleep.count(), 2);
            QVERIFY(g.pieOpen());
            // And the pie takes the next finger again.
            press(g.slice(180));
            QTest::qWait(50);
            lift(g.slice(180));
            QTRY_COMPARE(sleep.count(), 3);
        }
        QCOMPARE(g.unlocks, 0);
        QVERIFY(g.awake());
        g.type("secret");
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // The lock pie opens in the mode of the input that asks for it (the input
    // matrix): a finger on a PC handheld has child rings. It has no submenu, so
    // it looks the same. Run a second time with the handheld's rows
    // (tests/CMakeLists.txt).
    void theLockPiesMode()
    {
        const bool handheld = qgetenv("TICKTOCK_HANDHELD") == "1";
        Greeter g;
        QVERIFY(g.ready());
        QSignalSpy sleep(g.root(), SIGNAL(suspendToRam()));
        QQuickView *view = g.views[0].get();
        static QPointingDevice *touch = QTest::createTouchDevice();
        const QPoint picture = g.rect("avatar").center().toPoint();
        QVERIFY(g.openPie());
        QQuickItem *input = g.item("lockPieInput");
        QVERIFY(input);
        QObject *pie = input->property("controller").value<QObject *>();
        QVERIFY(pie);
        int row = -1;
        QMetaObject::invokeMethod(input, "modeFor", Q_RETURN_ARG(int, row), Q_ARG(QString, u"touch-screen"_s));
        if (handheld && row != 1)
            QSKIP("this org.ticktock.input has no rows for a handheld");
        QCOMPARE(row, handheld ? 1 : 0);
        const auto shut = [&] {
            g.key(Qt::Key_Escape);
            return QTest::qWaitFor([&] { return !g.pieOpen(); });
        };
        QCOMPARE(pie->property("mode").toInt(), 0); // by a click
        QVERIFY(shut());
        for (int round = 1; round <= 2; ++round) {
            QTest::touchEvent(view, touch).press(0, picture);
            QTRY_VERIFY_WITH_TIMEOUT(g.pieOpen(), 10000);
            QCOMPARE(pie->property("mode").toInt(), row);
            for (const qreal far : {40, 90, 140, 180}) {
                QTest::touchEvent(view, touch).move(0, g.slice(180, far));
                QTest::qWait(20);
            }
            QTRY_COMPARE(g.aimed(), u"sleep"_s);
            QTest::touchEvent(view, touch).release(0, g.slice(180));
            QTRY_COMPARE(sleep.count(), round);
            QTRY_VERIFY(!g.pieOpen());
        }
        // The mouse after the finger, and the password as ever.
        QVERIFY(g.openPie());
        QCOMPARE(pie->property("mode").toInt(), 0);
        QVERIFY(shut());
        g.type("secret");
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // Until the pie is loaded the picture has the shared values as numbers of
    // its own: they are tick-tock-input's, and stay so once it is.
    void theSharedHold()
    {
        Greeter g;
        QVERIFY(g.ready());
        QQmlComponent shared(&g.engine);
        shared.setData("import QtQuick\nimport org.ticktock.input\nQtObject {\n"
                       "property int ms: typeof GestureValues === 'undefined' ? 0 : GestureValues.pressHoldMs\n"
                       "property real px: typeof GestureValues === 'undefined' ? 0 : GestureValues.pressHoldDistance }",
                       QUrl());
        std::unique_ptr<QObject> values(shared.create());
        QVERIFY2(values, qPrintable(shared.errorString()));
        if (values->property("ms").toInt() == 0)
            QSKIP("this org.ticktock.input has no GestureValues yet");
        QQuickItem *press = g.item("picturePress");
        QCOMPARE(press->property("holdMs"), values->property("ms"));
        QCOMPARE(press->property("holdDistance"), values->property("px"));
        QVERIFY(g.openPie());
        QCOMPARE(press->property("holdMs"), values->property("ms"));
        QCOMPARE(press->property("holdDistance"), values->property("px"));
    }

    // What Plasma's lock screen offers, where it offers it, in a fixed order, and
    // nothing else: no empty place either.
    void whatIsInThePie()
    {
        Greeter g;
        QVERIFY(g.show());
        g.offer(false, false);
        g.session.hibernates = true;
        QCOMPARE(g.slices(), QStringList({u"user"_s, u"hibernate"_s, u"sleep"_s}));
        g.offer(true, true);
        QCOMPARE(g.slices(), QStringList({u"user"_s, u"keyboard"_s, u"hibernate"_s, u"sleep"_s, u"layout"_s}));
        g.session.hibernates = g.session.suspends = g.session.user = false;
        QCOMPARE(g.slices(), QStringList({u"keyboard"_s, u"layout"_s}));
        g.offer(false, false);
        QCOMPARE(g.slices(), QStringList());
        // The greeter's own word for it, up to Plasma 6.6.
        g.root()->setProperty("suspendToRamSupported", true);
        g.root()->setProperty("suspendToDiskSupported", true);
        QCOMPARE(g.slices(), QStringList({u"hibernate"_s, u"sleep"_s}));
    }

    // The slices there are share the circle evenly (the maintainer, 2026-12-20):
    // the first at 12, the rest clockwise in the order above. Each is chosen
    // where it is drawn.
    void thePieIsEven_data()
    {
        QTest::addColumn<bool>("keyboard");
        QTest::addColumn<bool>("hibernate");
        QTest::addColumn<bool>("layout");
        QTest::addColumn<QStringList>("ids");
        QTest::newRow("3") << false << false << true << QStringList({u"user"_s, u"sleep"_s, u"layout"_s});
        QTest::newRow("4") << true << false << true << QStringList({u"user"_s, u"keyboard"_s, u"sleep"_s, u"layout"_s});
        QTest::newRow("4 with hibernate") << false << true << true << QStringList({u"user"_s, u"hibernate"_s, u"sleep"_s, u"layout"_s});
        QTest::newRow("5") << true << true << true << QStringList({u"user"_s, u"keyboard"_s, u"hibernate"_s, u"sleep"_s, u"layout"_s});
    }
    void thePieIsEven()
    {
        QFETCH(bool, keyboard);
        QFETCH(bool, hibernate);
        QFETCH(bool, layout);
        QFETCH(QStringList, ids);
        Greeter g;
        QVERIFY(g.show());
        g.offer(keyboard, layout);
        g.session.hibernates = hibernate;
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QVERIFY(g.openPie());
        const auto drawn = g.drawn();
        QCOMPARE(drawn.size(), ids.size());
        const qreal width = 360.0 / ids.size();
        for (qsizetype i = 0; i < ids.size(); ++i) {
            QCOMPARE(drawn[i].first, ids[i]);
            QVERIFY2(std::abs(std::remainder(drawn[i].second - i * width, 360.0)) < 0.01, qPrintable(u"%1 at %2"_s.arg(ids[i]).arg(drawn[i].second)));
            // Where it is drawn, its middle and near both its edges.
            for (const qreal off : {0.0, -0.4 * width, 0.4 * width}) {
                g.pointAt(g.slice(i * width + off));
                QTRY_COMPARE(g.aimed(), ids[i]);
            }
        }
        // The ones that ask the session do what they say, from where they are.
        for (const QString &what : {u"user"_s, u"hibernate"_s, u"sleep"_s}) {
            const qsizetype i = ids.indexOf(what);
            if (i < 0)
                continue;
            if (!g.awake())
                g.key(Qt::Key_Shift);
            if (!g.pieOpen())
                QVERIFY(g.openPie());
            g.session.asked.clear();
            g.pointAt(g.slice(i * width));
            QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(i * width));
            QTRY_VERIFY(!g.pieOpen());
            QCOMPARE(g.session.asked, QStringList({what == u"sleep"_s ? u"suspend"_s : what}));
        }
    }

    // With one slice it is still a pie: the whole ring is that slice, wherever
    // the pointer is round the picture, and a click there chooses it. Nothing is
    // done by the click on the picture alone.
    void thePieWithOneSlice()
    {
        Greeter g;
        QVERIFY(g.show());
        g.offer(false, false);
        g.session.user = false;
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QCOMPARE(g.slices(), QStringList({u"sleep"_s}));
        QVERIFY(g.openPie());
        QCOMPARE(g.session.asked, QStringList());
        QCOMPARE(g.drawn().size(), 1);
        QCOMPARE(g.drawn()[0].first, u"sleep"_s);
        for (const qreal angle : {0, 90, 180, 270}) {
            g.pointAt(g.slice(angle));
            QTRY_COMPARE(g.aimed(), u"sleep"_s);
        }
        QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(270));
        QTRY_VERIFY(!g.pieOpen());
        QCOMPARE(g.session.asked, QStringList({u"suspend"_s}));
        // And with none there is no pie: the click on the picture does nothing.
        g.session.suspends = false;
        g.key(Qt::Key_Shift);
        g.click("avatar");
        QTest::qWait(500);
        QVERIFY(!g.pieOpen());
        QCOMPARE(g.session.asked, QStringList({u"suspend"_s}));
    }

    // No way to restart, shut down or log out, as in Plasma's: not by any click,
    // pull or key on the pie, not by its name, and not in any of the files.
    void itEndsNoSession()
    {
        Greeter g;
        g.session.hibernates = true;
        QVERIFY(g.show());
        g.offer(false, false);
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        for (int angle = 0; angle < 360; angle += 30) {
            for (const bool pulled : {false, true}) {
                if (!g.awake())
                    g.key(Qt::Key_Shift);
                QVERIFY(g.atLogin());
                if (!g.pieOpen())
                    QVERIFY(g.openPie());
                if (pulled) {
                    g.pull(angle);
                } else {
                    g.pointAt(g.slice(angle));
                    QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(angle));
                    QTest::qWait(50);
                }
            }
        }
        for (const char *what : {"restart", "reboot", "shutdown", "poweroff", "logout", "empty", ""})
            QMetaObject::invokeMethod(g.item("ember"), "act", Q_ARG(QVariant, QString::fromLatin1(what)));
        for (const QString &asked : std::as_const(g.session.asked))
            QVERIFY2(QStringList({u"user"_s, u"suspend"_s, u"hibernate"_s}).contains(asked), qPrintable(asked));
        QVERIFY(g.session.asked.contains(u"suspend"_s)); // it did press something
        const QDir ember(QStringLiteral(LOCK_SCREEN "/ember"));
        static const QRegularExpression ends(u"reboot|shutdown\\b|requestShut|power.?off|log.?out|org\\.kde\\.Shutdown|login1|\"pull\""_s, QRegularExpression::CaseInsensitiveOption);
        for (const QString &name : ember.entryList({u"*.qml"_s})) {
            QFile file(ember.filePath(name));
            QVERIFY(file.open(QIODevice::ReadOnly));
            int number = 0;
            for (const QString &line : QString::fromUtf8(file.readAll()).split(u'\n')) {
                ++number;
                if (!line.trimmed().startsWith(u"//"_s))
                    QVERIFY2(!ends.match(line).hasMatch(), qPrintable(u"%1:%2: %3"_s.arg(name).arg(number).arg(line)));
            }
        }
    }

    // ---- The Timepiece: how many notifications wait, and the handover
    void theCount()
    {
        Service timepiece(u"org.ticktock.Timepiece"_s), ours(u"org.ticktock.Notifications"_s), theirs(u"org.freedesktop.Notifications"_s);
        QVERIFY(timepiece.owned && ours.owned && theirs.owned);
        timepiece.count = 3;
        Greeter g;
        QVERIFY(g.show() && g.atClock() && g.complete());
        g.engine.collectGarbage(); // the answer is not among it
        QTRY_COMPARE(g.item("count")->property("text").toString(), u"3"_s);
        QVERIFY(g.item("count")->isVisible() && !g.item("lockGlyph")->isVisible());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QVERIFY(!g.item("core")->isVisible()); // only at rest
        timepiece.count = 250;
        g.key(Qt::Key_Escape);
        QTRY_COMPARE(g.item("count")->property("text").toString(), u"99+"_s);
        timepiece.count = 0;
        g.key(Qt::Key_Shift);
        g.key(Qt::Key_Escape);
        QTRY_VERIFY(!g.item("count")->isVisible() && g.item("lockGlyph")->isVisible());
        // Nothing but that number was asked of anybody.
        QVERIFY(timepiece.calls.size() >= 3);
        for (const QString &call : std::as_const(timepiece.calls))
            // (Presence: tick-tock-themes asks, to keep sounds down under a full-screen app.)
            if (!call.endsWith(u" Get org.ticktock.Timepiece Presence"_s))
                QCOMPARE(call, u"/Timepiece org.freedesktop.DBus.Properties Get org.ticktock.Timepiece RecallCount"_s);
        // (DoNotDisturb: the same, to keep sounds down meanwhile.)
        for (const QString &call : std::as_const(ours.calls))
            QCOMPARE(call, u"/Notifications org.freedesktop.DBus.Properties Get org.ticktock.Notifications DoNotDisturb"_s);
        QCOMPARE(theirs.calls, QStringList());
    }

    void theHandover()
    {
        Service timepiece(u"org.ticktock.Timepiece"_s);
        QVERIFY(timepiece.owned);
        Greeter g;
        QVERIFY(g.show({1920, 1080}, 0) && g.show({1280, 800}, 1));
        QVERIFY(g.complete(0) && g.complete(1));
        g.views[0]->requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(g.views[0].get()));
        g.type("wrong");
        QVERIFY(g.atLogin());
        g.key(Qt::Key_Return);
        QTRY_VERIFY_WITH_TIMEOUT(g.item("password")->isEnabled(), 4000);
        QTest::qWait(200);
        QCOMPARE(timepiece.handovers, QStringList()); // not for a wrong one
        g.type("secret");
        g.key(Qt::Key_Return);
        QVERIFY(g.unlocks >= 1);
        QTRY_VERIFY(!timepiece.handovers.isEmpty());
        QTest::qWait(300);
        QCOMPARE(timepiece.handovers.size(), 1); // one for both screens
        const QJsonObject all = QJsonDocument::fromJson(timepiece.handovers[0].toUtf8()).object();
        QCOMPARE(all.value(u"v"_s).toInt(), 1);
        QCOMPARE(all.value(u"screen"_s).toString(), u"One"_s);
        QCOMPARE(all.value(u"still"_s).toBool(true), false);
        const QJsonObject picture = all.value(u"picture"_s).toObject();
        QCOMPARE(QPointF(picture.value(u"x"_s).toDouble(), picture.value(u"y"_s).toDouble()), g.rect("avatar").center());
        QCOMPARE(picture.value(u"d"_s).toDouble(), 160.0);
        QCOMPARE(picture.value(u"file"_s).toString(u"?"_s), QString());
        for (const char *half : {"left", "right"}) {
            const QJsonObject r = all.value(QLatin1String(half)).toObject();
            QCOMPARE(QRectF(r.value(u"x"_s).toDouble(), r.value(u"y"_s).toDouble(), r.value(u"w"_s).toDouble(), r.value(u"h"_s).toDouble()), g.rect(half));
        }
    }

    // The greeter ends with _exit() in the same moment: the call is out by then.
    void theHandoverIsNotLost()
    {
        Service timepiece(u"org.ticktock.Timepiece"_s);
        QVERIFY(timepiece.owned);
        for (int i = 1; i <= 20; ++i) {
            QProcess greeter;
            greeter.setProcessChannelMode(QProcess::ForwardedChannels);
            greeter.start(QCoreApplication::applicationFilePath(), {u"--last-call"_s});
            QTRY_COMPARE_WITH_TIMEOUT(greeter.state(), QProcess::NotRunning, 10000);
            QCOMPARE(greeter.exitCode(), 0);
            QTRY_COMPARE(timepiece.handovers.size(), i);
        }
        QCOMPARE(timepiece.handovers.constLast(), u"{\"v\":1}"_s);
    }

    // Absent, hanging or there: the lock ends as soon.
    void nobodyWaitsForTheTimepiece_data()
    {
        QTest::addColumn<bool>("there");
        QTest::newRow("absent") << false;
        QTest::newRow("hanging") << true;
    }
    void nobodyWaitsForTheTimepiece()
    {
        QFETCH(bool, there);
        std::unique_ptr<Service> timepiece;
        if (there) {
            timepiece = std::make_unique<Service>(u"org.ticktock.Timepiece"_s);
            timepiece->hangs = true;
        }
        Greeter g;
        QVERIFY(g.show() && g.atClock() && g.complete());
        QVERIFY(g.item("lockGlyph")->isVisible());
        g.type("secret");
        QVERIFY(g.atLogin());
        QElapsedTimer took;
        took.start();
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
        QVERIFY2(took.elapsed() < 200, qPrintable(QString::number(took.elapsed())));
    }

    // The on-screen keyboard's button: one press brings KWin's keyboard up into
    // the password field, whatever pressed (a mouse, a controller's pointer, a
    // key, not only a finger), the next one takes it away. KWin 6.6 is told to
    // run it first where it is off; 6.7 and later have no such switch. The
    // stand-in is the KWin of the Plasma installed here: Plasma's module has
    // `enabled` up to 6.6 only.
    static bool plasmaHasEnabled()
    {
        QQmlEngine probe;
        QQmlComponent plasma(&probe);
        plasma.setData("import QtQml\nimport org.kde.plasma.workspace.keyboardlayout as K\n"
                       "QtObject { property bool hasEnabled: K.KWinVirtualKeyboard.enabled !== undefined }\n", QUrl());
        std::unique_ptr<QObject> asked(plasma.create());
        const bool hasEnabled = asked && asked->property("hasEnabled").toBool();
        qInfo() << "Plasma's keyboard module has enabled:" << hasEnabled;
        return hasEnabled;
    }
    void theKeyboardButton()
    {
        const bool hasEnabled = plasmaHasEnabled();
        KWinKeyboard kwin(hasEnabled);
        QVERIFY(kwin.owned);
        Greeter g;
        QVERIFY(g.show());
        QVERIFY(g.complete());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QTRY_VERIFY(g.item("onScreenKeyboard")->isVisible());
        QQuickItem *password = g.item("password");
        const auto typesThere = [&] {
            QQuickItem *focus = g.views[0]->activeFocusItem();
            return focus && (focus == password || password->isAncestorOf(focus));
        };
        const QStringList up = hasEnabled ? QStringList{u"enabled=true"_s, u"forceActivate"_s} : QStringList{u"forceActivate"_s};
        // A mouse.
        g.click("onScreenKeyboard");
        QTRY_COMPARE(kwin.calls(), up);
        QVERIFY(typesThere());
        QTRY_VERIFY(g.item("ember")->property("uiVisible").toBool());
        // Up: the next press takes it away.
        QTest::qWait(100);
        g.click("onScreenKeyboard");
        QTRY_COMPARE(kwin.calls(), up + QStringList{u"active=false"_s});
        // A key on the button, after Tab to it; KWin 6.6's switch is on by now.
        kwin.forget();
        g.item("onScreenKeyboard")->forceActiveFocus(Qt::TabFocusReason);
        g.key(Qt::Key_Space);
        QTRY_COMPARE(kwin.calls(), QStringList{u"forceActivate"_s});
        QVERIFY(typesThere());
        // Return on it: away again.
        QTest::qWait(100);
        kwin.forget();
        g.item("onScreenKeyboard")->forceActiveFocus(Qt::TabFocusReason);
        g.key(Qt::Key_Return);
        QTRY_COMPARE(kwin.calls(), QStringList{u"active=false"_s});
    }

    // The lock pie's keyboard slice (the maintainer, 2026-12-31): there where
    // the button is, in its place in the order; chosen, it shuts the pie, puts
    // the focus in the field and brings the keyboard up, and the pie going does
    // not take it down again. Chosen while it is up, it hides it. Its icon says
    // which.
    void theKeyboardSlice()
    {
        const bool hasEnabled = plasmaHasEnabled();
        KWinKeyboard kwin(hasEnabled);
        QVERIFY(kwin.owned);
        Greeter g;
        QVERIFY(g.show() && g.complete());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QTRY_VERIFY(g.item("onScreenKeyboard")->isVisible());
        QCOMPARE(g.slices(), QStringList({u"user"_s, u"keyboard"_s, u"sleep"_s}));
        const auto icon = [&] {
            QVariant all;
            QMetaObject::invokeMethod(g.item("ember"), "slices", Q_RETURN_ARG(QVariant, all));
            for (const QVariant &each : Greeter::list(all))
                if (Greeter::map(each).value(u"id"_s) == u"keyboard"_s)
                    return Greeter::map(each).value(u"icon"_s).toString();
            return QString();
        };
        QCOMPARE(icon(), u"tt-virtualkeyboard"_s);
        QQuickItem *password = g.item("password");
        const auto typesThere = [&] {
            QQuickItem *focus = g.views[0]->activeFocusItem();
            return focus && (focus == password || password->isAncestorOf(focus));
        };
        // Three share the circle: the keyboard at 4 o'clock.
        QVERIFY(g.openPie());
        g.pointAt(g.slice(120));
        QTRY_COMPARE(g.aimed(), u"keyboard"_s);
        QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(120));
        const QStringList up = hasEnabled ? QStringList{u"enabled=true"_s, u"forceActivate"_s} : QStringList{u"forceActivate"_s};
        QTRY_COMPARE(kwin.calls(), up);
        QTRY_VERIFY(!g.pieOpen());
        QVERIFY(typesThere());
        QTest::qWait(300); // the pie gone, its focusInput() done
        QCOMPARE(kwin.calls(), up);
        QCOMPARE(icon(), u"tt-virtualkeyboardoff"_s);
        // While it is up: away.
        kwin.forget();
        QVERIFY(g.openPie());
        g.pointAt(g.slice(120));
        QTRY_COMPARE(g.aimed(), u"keyboard"_s);
        QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, g.slice(120));
        QTRY_COMPARE(kwin.calls(), QStringList{u"active=false"_s});
        QTRY_VERIFY(!g.pieOpen());
        QVERIFY(typesThere());
        QCOMPARE(icon(), u"tt-virtualkeyboard"_s);
        // By keys, as a controller's pad sends them: opened with Enter on the
        // picture, aimed with the arrows, chosen with Enter.
        kwin.forget();
        QTest::qWait(300);
        g.item("avatar")->forceActiveFocus(Qt::TabFocusReason);
        g.key(Qt::Key_Return);
        QTRY_VERIFY(g.pieOpen());
        for (int i = 0; i < 6 && g.aimed() != u"keyboard"_s; ++i) {
            g.key(Qt::Key_Right);
            QTest::qWait(50);
        }
        QCOMPARE(g.aimed(), u"keyboard"_s);
        g.key(Qt::Key_Return);
        QTRY_VERIFY(!g.pieOpen());
        QTRY_VERIFY(kwin.calls().endsWith(u"forceActivate"_s));
        QVERIFY(typesThere());
    }

    // A press on the background takes the keyboard away until the field is
    // chosen again (the maintainer, 2026-12-31): by a mouse or a finger; then
    // nothing that moves the focus by itself brings it back, and KWin showing it
    // by itself is undone; letters still go to the password. A press in the
    // field or Tab to it brings it back, as the button does, also where the
    // field had the focus all along. Never up, the background only wakes. A new
    // lock starts fresh.
    void theBackgroundTakesTheKeyboardAway_data()
    {
        QTest::addColumn<bool>("finger");
        QTest::newRow("mouse") << false;
        QTest::newRow("finger") << true;
    }
    void theBackgroundTakesTheKeyboardAway()
    {
        QFETCH(bool, finger);
        const bool hasEnabled = plasmaHasEnabled();
        KWinKeyboard kwin(hasEnabled);
        QVERIFY(kwin.owned);
        Greeter g;
        QVERIFY(g.show() && g.complete());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QTRY_VERIFY(g.item("onScreenKeyboard")->isVisible());
        QQuickItem *ember = g.item("ember");
        static QPointingDevice *touch = QTest::createTouchDevice();
        const auto press = [&](QPoint at) {
            if (finger) {
                QTest::touchEvent(g.views[0].get(), touch).press(0, at);
                QTest::touchEvent(g.views[0].get(), touch).release(0, at);
            } else {
                QTest::mouseClick(g.views[0].get(), Qt::LeftButton, {}, at);
            }
        };
        QQuickItem *password = g.item("password");
        const auto typesThere = [&] {
            QQuickItem *focus = g.views[0]->activeFocusItem();
            return focus && (focus == password || password->isAncestorOf(focus));
        };
        const QPoint background(200, 200);
        const QRectF field = g.rect("password");
        const QPoint inField = QPointF(field.left() + field.height(), field.center().y()).toPoint();
        // Never up: the background does only what it did.
        press(background);
        QTest::qWait(200);
        QCOMPARE(kwin.calls(), QStringList());
        QVERIFY(!ember->property("keyboardDismissed").toBool());
        // Up from the button, then the background.
        g.click("onScreenKeyboard");
        QTRY_VERIFY(kwin.calls().endsWith(u"forceActivate"_s));
        QTest::qWait(100);
        kwin.forget();
        press(background);
        QTRY_COMPARE(kwin.calls(), QStringList{u"active=false"_s});
        QVERIFY(ember->property("keyboardDismissed").toBool());
        // What moves the focus by itself leaves it away; KWin showing it anyway
        // (a field it takes for new) is undone.
        kwin.forget();
        QMetaObject::invokeMethod(ember, "focusInput");
        QMetaObject::invokeMethod(ember, "wake");
        QTest::qWait(200);
        QCOMPARE(kwin.calls(), QStringList());
        QMetaObject::invokeMethod(&kwin, [&kwin] { kwin.set(u"active"_s, true); kwin.set(u"visible"_s, true); }, Qt::BlockingQueuedConnection);
        QTRY_COMPARE(kwin.calls(), QStringList{u"active=false"_s});
        // Letters typed on keys still go to the password.
        g.type("abc");
        QCOMPARE(g.typed(), u"abc"_s);
        // A press in the field, which had the focus all along: back.
        kwin.forget();
        press(inField);
        QTRY_COMPARE(kwin.calls(), QStringList{u"forceActivate"_s});
        QVERIFY(!ember->property("keyboardDismissed").toBool());
        // Away again; Tab to the field brings it back.
        QTest::qWait(100);
        kwin.forget();
        press(background);
        QTRY_COMPARE(kwin.calls(), QStringList{u"active=false"_s});
        kwin.forget();
        g.item("onScreenKeyboard")->forceActiveFocus(Qt::TabFocusReason);
        QTest::qWait(100);
        QCOMPARE(kwin.calls(), QStringList());
        // Shift+Tab from the button, through what lies between, to the field.
        for (int i = 0; i < 6 && !typesThere(); ++i)
            g.key(Qt::Key_Backtab, Qt::ShiftModifier);
        QVERIFY(typesThere());
        QTRY_COMPARE(kwin.calls(), QStringList{u"forceActivate"_s});
        // A new lock starts fresh.
        QTest::qWait(100);
        press(background);
        QTRY_VERIFY(ember->property("keyboardDismissed").toBool());
        g.root()->setProperty("locked", false);
        g.root()->setProperty("locked", true);
        QVERIFY(!ember->property("keyboardDismissed").toBool());
    }

    // One switch for what is behind it all.
    void theBackdrop()
    {
        Greeter g;
        QVERIFY(g.show());
        auto *wallpaper = g.engine.rootContext()->contextProperty(u"wallpaper"_s).value<QQuickItem *>();
        wallpaper->setParentItem(g.root());
        QQuickItem *backdrop = g.item("backdrop");
        // Ember's own until the person has picked a wallpaper: its type, or a picture.
        QCOMPARE(g.item("ember")->property("backdrop").toString(), u"chosen"_s);
        QVERIFY(backdrop->property("own").toBool());
        QVERIFY(!wallpaper->isVisible());
        wallpaper->setProperty("pluginName", u"org.kde.color"_s);
        QVERIFY(!backdrop->property("own").toBool());
        wallpaper->setProperty("pluginName", u"org.kde.image"_s);
        QVERIFY(backdrop->property("own").toBool());
        wallpaper->setProperty("configuration", QVariantMap{{u"Image"_s, u"file:///made/up.png"_s}});
        QVERIFY(!backdrop->property("own").toBool());
        QVERIFY(wallpaper->isVisible());
        const int dim = backdrop->property("color").value<QColor>().alpha();
        QVERIFY(dim > 100 && dim < 255);
    }

    // The same password on both; the login is on the one that is used.
    void twoScreens()
    {
        QCOMPARE(QGuiApplication::screens().size(), 2);
        Greeter g;
        QVERIFY(g.show({1920, 1080}, 0) && g.show({1280, 800}, 1));
        g.type("sec", 1);
        QVERIFY(g.awake(1) && !g.awake(0));
        QCOMPARE(g.typed(0), u"sec"_s);
        QVERIFY(g.atLogin(1));
        QVERIFY(!g.item("login", 0)->isVisible());
        // To the other one: it goes on there.
        g.views[0]->requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(g.views[0].get()));
        g.type("ret", 0);
        QCOMPARE(g.typed(1), u"secret"_s);
        QVERIFY(g.awake(0));
        g.key(Qt::Key_Return, {}, 0);
        QCOMPARE(g.authenticator.responses, QStringList{u"secret"_s});
        QVERIFY(g.unlocks >= 1); // each view quits, as Plasma's
        // A screen goes away.
        Greeter h;
        QVERIFY(h.show({1920, 1080}, 0) && h.show({1280, 800}, 1));
        h.views.pop_back();
        h.views[0]->requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(h.views[0].get()));
        h.type("secret");
        h.key(Qt::Key_Return);
        QCOMPARE(h.unlocks, 1);
    }

    // Any file of Ember's that the login needs, missing or broken: Plasma's own
    // lock screen, and it takes the password.
    void aBrokenFile_data()
    {
        QTest::addColumn<QString>("file");
        QTest::addColumn<QByteArray>("content");
        const QByteArray gone;
        QTest::newRow("no EmberTheme.qml") << u"EmberTheme.qml"_s << gone;
        QTest::newRow("EmberTheme.qml with an error") << u"EmberTheme.qml"_s << QByteArray("import QtQuick\nItem { nonsense }\n");
        QTest::newRow("no EmberLockScreenUi.qml") << u"ember/EmberLockScreenUi.qml"_s << gone;
        QTest::newRow("EmberLockScreenUi.qml with an error") << u"ember/EmberLockScreenUi.qml"_s << QByteArray("import QtQuick\nItem { width: }\n");
        QTest::newRow("EmberLockScreenUi.qml that does not finish") << u"ember/EmberLockScreenUi.qml"_s
            << QByteArray("import QtQuick\nItem { property bool ready: false; Component.onCompleted: { nonsense(); ready = true; } }\n");
        QTest::newRow("nor Plasma's") << QString() << gone;
        for (const char *file : {"LoginField.qml", "Avatar.qml", "LoginPill.qml", "HoldArea.qml", "Fingers.qml", "dial/EmberBackdrop.qml", "dial/EmberRing.qml", "dial/Geometry.js"})
            QTest::newRow(file) << u"ember/"_s + QLatin1String(file) << QByteArray("import QtQuick\nnonsense\n");
    }
    void aBrokenFile()
    {
        QFETCH(QString, file);
        QFETCH(QByteArray, content);
        QTemporaryDir dir;
        QVERIFY(copy(dir.path()));
        // Nothing of Ember's, and this package's copy of Plasma's neither.
        for (const QString &each : file.isEmpty() ? QStringList{u"ember/EmberLockScreenUi.qml"_s, u"LockScreenUi.qml"_s} : QStringList{file})
            QVERIFY(QFile::remove(dir.filePath(each)));
        if (!content.isEmpty()) {
            QFile out(dir.filePath(file));
            QVERIFY(out.open(QIODevice::WriteOnly));
            out.write(content);
        }
        Greeter g(dir.path());
        QVERIFY(g.show());
        QVERIFY(!g.isEmber());
        QVERIFY(g.unlocksWithThePassword());
    }

    // Plasma 6.8 and later: a password typed during PAM's delay waits for its end,
    // and it is asked again and again while somebody is there.
    void aLaterPlasma()
    {
        Greeter g;
        g.authenticator.selected = 0;
        g.authenticator.inPasswordDelay = true;
        QVERIFY(g.show());
        QVERIFY(g.isEmber());
        g.type("secret");
        QVERIFY(g.atLogin());
        const int started = g.authenticator.started;
        QTRY_VERIFY(g.authenticator.started > started);
        g.key(Qt::Key_Return);
        QVERIFY(g.authenticator.responses.isEmpty());
        g.authenticator.inPasswordDelay = false;
        Q_EMIT g.authenticator.inPasswordDelayChanged();
        QCOMPARE(g.authenticator.responses, QStringList{u"secret"_s});
        QCOMPARE(g.unlocks, 1);
        QCOMPARE(g.authenticator.stopped, 0);
        g.key(Qt::Key_Escape);
        QCOMPARE(g.authenticator.stopped, 1);
    }

    // Each part that is only nice to have, missing, broken, or with an error when
    // it is used: the password works, and the pie where it is not that one.
    void withoutWhatItCanMiss_data()
    {
        QTest::addColumn<QString>("file");
        QTest::addColumn<QByteArray>("content");
        for (const char *name : {"EmberBattery.qml", "EmberCount.qml", "EmberHandover.qml", "EmberKeyboard.qml", "EmberLockPie.qml", "EmberMediaControls.qml", "EmberNetwork.qml", "EmberVolume.qml"}) {
            const QString file = QLatin1String(name);
            QTest::newRow(qPrintable(u"no "_s + file)) << file << QByteArray();
            QTest::newRow(qPrintable(file + u" broken"_s)) << file << QByteArray("import QtQuick\nItem { nonsense }\n");
            QTest::newRow(qPrintable(file + u" of another kind"_s)) << file << QByteArray("import QtQuick\nItem { Component.onCompleted: nonsense() }\n");
        }
    }
    void withoutWhatItCanMiss()
    {
        QFETCH(QString, file);
        QFETCH(QByteArray, content);
        QTemporaryDir dir;
        QVERIFY(copy(dir.path()));
        QFile part(dir.filePath(u"ember/"_s + file));
        QVERIFY(part.remove());
        if (!content.isEmpty()) {
            QVERIFY(part.open(QIODevice::WriteOnly));
            part.write(content);
            part.close();
        }
        Greeter g(dir.path());
        QVERIFY(g.show());
        QVERIFY(g.isEmber());
        QVERIFY(g.complete());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        g.click("avatar");
        if (file == u"EmberLockPie.qml"_s) {
            QTest::qWait(500);
            QVERIFY(!g.pieOpen());
        } else {
            QTRY_VERIFY_WITH_TIMEOUT(g.pieOpen(), 10000);
        }
        g.type("secret");
        QCOMPARE(g.typed(), u"secret"_s);
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // tick-tock-input is not there, or is broken in one way or another: the
    // password works, and the picture does nothing, clicked or held.
    void withoutTheInputModule_data()
    {
        QTest::addColumn<QByteArray>("qmldir");
        QTest::newRow("not there") << QByteArray();
        QTest::newRow("a broken qmldir") << QByteArray("nonsense nonsense nonsense nonsense\n");
        QTest::newRow("its plugin is gone") << QByteArray("module org.ticktock.input\nplugin gone\n");
        QTest::newRow("a file with an error") << QByteArray("module org.ticktock.input\nsingleton GestureValues 1.0 Broken.qml\nPieInputArea 1.0 Broken.qml\n");
        QTest::newRow("nothing in it") << QByteArray("module org.ticktock.input\n");
    }
    void withoutTheInputModule()
    {
        QFETCH(QByteArray, qmldir);
        // In a process of its own: one that had the module once keeps it.
        if (!qEnvironmentVariableIsSet("LOCK_SCREEN_TEST_ALONE")) {
            QProcess alone;
            QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
            environment.insert(u"LOCK_SCREEN_TEST_ALONE"_s, u"1"_s);
            alone.setProcessEnvironment(environment);
            alone.setProcessChannelMode(QProcess::ForwardedChannels);
            alone.start(QCoreApplication::applicationFilePath(), {u"withoutTheInputModule:"_s + QString::fromLatin1(QTest::currentDataTag())});
            QTRY_COMPARE_WITH_TIMEOUT(alone.state(), QProcess::NotRunning, 60000);
            QCOMPARE(alone.exitStatus(), QProcess::NormalExit);
            QCOMPARE(alone.exitCode(), 0);
            return;
        }
        QTemporaryDir dir;
        QVERIFY(copy(dir.filePath(u"screen"_s)));
        // Every other module, as links.
        const QString modules = dir.filePath(u"qml"_s);
        const QDir built(QStringLiteral(QML_IMPORT_DIR) + u"/org/ticktock"_s);
        QVERIFY(QDir().mkpath(modules + u"/org/ticktock"_s));
        QVERIFY(built.exists(u"input"_s));
        for (const QString &name : built.entryList(QDir::AllEntries | QDir::NoDotAndDotDot)) {
            if (name != u"input"_s)
                QVERIFY(QFile::link(built.filePath(name), modules + u"/org/ticktock/"_s + name));
        }
        if (!qmldir.isEmpty()) {
            const QString input = modules + u"/org/ticktock/input/"_s;
            QVERIFY(QDir().mkpath(input));
            for (const auto &[name, content] : {std::pair(u"qmldir"_s, qmldir), std::pair(u"Broken.qml"_s, QByteArray("import QtQuick\nItem { nonsense }\n"))}) {
                QFile out(input + name);
                QVERIFY(out.open(QIODevice::WriteOnly));
                out.write(content);
            }
        }
        Greeter g(dir.filePath(u"screen"_s), modules);
        for (const QString &path : g.engine.importPathList()) {
            if (path != modules && QFile::exists(path + u"/org/ticktock/input/qmldir"_s))
                QSKIP("tick-tock-input is installed on this computer as well");
        }
        QVERIFY(g.show());
        QVERIFY(g.isEmber());
        QVERIFY(g.complete());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        g.click("avatar");
        QTest::qWait(500);
        QVERIFY(!g.pieOpen());
        const QPoint picture = g.rect("avatar").center().toPoint();
        static QPointingDevice *touch = QTest::createTouchDevice();
        QTest::touchEvent(g.views[0].get(), touch).press(0, picture);
        QTest::qWait(700);
        QTest::touchEvent(g.views[0].get(), touch).move(0, g.slice(180));
        QTest::touchEvent(g.views[0].get(), touch).release(0, g.slice(180));
        QVERIFY(!g.pieOpen());
        QVERIFY(g.awake());
        g.type("secret");
        QCOMPARE(g.typed(), u"secret"_s);
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }

    // The large time and its AM or PM are in Sora where it is installed, picked
    // by its style name; in Inter where it is not. Either way the digits'
    // middle is where it was with Inter, in the ring's middle.
    void theTimesFace()
    {
        QLocale::setDefault(QLocale(u"en_US"_s)); // with AM or PM
        const auto back = qScopeGuard([] { QLocale::setDefault(QLocale::system()); });
        Greeter g;
        QVERIFY(g.show());
        QVERIFY(g.atClock());
        QQuickItem *ember = g.item("ember"), *time = g.item("time"), *suffix = g.item("suffix");
        QVERIFY(suffix->isVisible());
        const auto font = [](QQuickItem *item) { return item->property("font").value<QFont>(); };
        const auto drawn = [](QQuickItem *item) { return Greeter::map(item->property("fontInfo")); };
        const QStringList families = QFontDatabase::families();
        const auto check = [&](bool sora) {
            if (sora) {
                QCOMPARE(font(time).family(), u"Sora"_s);
                QCOMPARE(font(time).styleName(), u"ExtraLight"_s);
                QCOMPARE(drawn(time).value(u"family"_s).toString(), u"Sora"_s);
                QCOMPARE(drawn(time).value(u"styleName"_s).toString(), u"ExtraLight"_s);
                QCOMPARE(drawn(suffix).value(u"family"_s).toString(), u"Sora"_s);
                QCOMPARE(drawn(suffix).value(u"styleName"_s).toString(), u"Regular"_s);
            } else {
                QCOMPARE(font(time).family(), u"Inter"_s);
                QCOMPARE(font(time).styleName(), QString());
                QCOMPARE(font(time).weight(), QFont::ExtraLight);
                QCOMPARE(font(suffix).family(), u"Inter"_s);
                if (families.contains(u"Inter"_s))
                    QCOMPARE(drawn(time).value(u"family"_s).toString(), u"Inter"_s);
            }
            // The figures' ink, middle on the line the clock had with Inter.
            // Measured on 1 and 7, which stand on the baseline and end at the
            // cap height in both faces, not on the time shown: the round
            // figures reach past those lines, Sora's unevenly (2 by 1.9 % of
            // the size above and not at all below, 3 and 5 only below), so the
            // ink of "2:12" sits 3.5 px higher than that of "1:56" while the
            // baseline, and so the figures' middle, stays where it is.
            const QRectF ink = QFontMetricsF(font(time)).tightBoundingRect(u"17"_s);
            QQuickItem *both = time->parentItem();
            const qreal middle = both->mapToScene(QPointF(0, 0)).y() + ink.center().y() * both->scale();
            const qreal expected = g.item("ring")->y() - 29; // Geometry.lock.ring.time.middle, at 1080
            QVERIFY2(qAbs(middle - expected) < 2, qPrintable(u"%1 for %2"_s.arg(middle).arg(expected)));
            QVERIFY(qAbs(g.rect("time").center().x() - 960) < 1);
        };
        const bool installed = families.contains(u"Sora"_s);
        qInfo("Sora is %s here", installed ? "installed" : "not installed");
        QCOMPARE(ember->property("sora").toBool(), installed);
        check(installed);
        if (QTest::currentTestFailed())
            return;
        // Without Sora: Inter.
        ember->setProperty("fontFamilies", QStringList{u"Inter"_s, u"Noto Sans"_s});
        QVERIFY(!ember->property("sora").toBool());
        check(false);
    }

    // Long dates without the year, as people write them.
    void theDate_data()
    {
        QTest::addColumn<QString>("expected");
        QTest::newRow("en_US") << u"dddd, MMMM d"_s;
        QTest::newRow("en_GB") << u"dddd, d MMMM"_s;
        QTest::newRow("de_DE") << u"dddd, d. MMMM"_s;
        QTest::newRow("es_ES") << u"dddd, d 'de' MMMM"_s;
        QTest::newRow("fr_FR") << u"dddd d MMMM"_s;
        QTest::newRow("ja_JP") << u"M月d日dddd"_s;
        QTest::newRow("hu_HU") << u"MMMM d., dddd"_s;
    }
    void theDate()
    {
        QFETCH(QString, expected);
        Greeter g;
        QVERIFY(g.show());
        QVariant out;
        const QString format = QLocale(QString::fromLatin1(QTest::currentDataTag())).dateFormat(QLocale::LongFormat);
        QMetaObject::invokeMethod(g.item("ember"), "withoutYear", Q_RETURN_ARG(QVariant, out), Q_ARG(QVariant, format));
        QVERIFY2(!out.toString().contains(u'y'), qPrintable(format + u" -> "_s + out.toString()));
        QCOMPARE(out.toString(), expected);
    }
};

// What the greeter does in its last moment, for theHandoverIsNotLost().
static int lastCall(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QQmlEngine engine;
    engine.addImportPath(QStringLiteral(QML_IMPORT_DIR));
    QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral(LOCK_SCREEN "/ember/EmberHandover.qml")));
    QObject *handover = component.create();
    if (!handover || !QMetaObject::invokeMethod(handover, "send", Q_ARG(QVariant, QVariantMap({{u"v"_s, 1}}))))
        _exit(1);
    _exit(0);
}

int main(int argc, char **argv)
{
    if (argc == 2 && qstrcmp(argv[1], "--last-call") == 0)
        return lastCall(argc, argv);
    // Two screens, where the platform is the offscreen one.
    QTemporaryFile screens;
    if (qgetenv("QT_QPA_PLATFORM") == "offscreen" && screens.open()) {
        screens.write(R"({"synchronousWindowSystemEvents": false, "windowFrameMargins": false, "screens": [
            {"name": "One", "x": 0, "y": 0, "width": 4000, "height": 2400, "logicalDpi": 96, "logicalBaseDpi": 96, "dpr": 1},
            {"name": "Two", "x": 4000, "y": 0, "width": 4000, "height": 2400, "logicalDpi": 96, "logicalBaseDpi": 96, "dpr": 1}]})");
        screens.flush();
        qputenv("QT_QPA_PLATFORM", QByteArray("offscreen:configfile=" + screens.fileName().toUtf8()));
    }
    // Nothing here may reach a real logind, UPower or NetworkManager.
    qputenv("DBUS_SYSTEM_BUS_ADDRESS", "unix:path=/nonexistent/tick-tock-test");
    QStandardPaths::setTestModeEnabled(true);
    QGuiApplication app(argc, argv);
    LockScreenTest test;
    return QTest::qExec(&test, argc, argv);
}

#include "lock_screen_test.moc"
