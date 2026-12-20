// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later

// The lock screen of the shell package, as the build stages it, with stand-ins
// for what kscreenlocker's greeter gives it. The person here is made up. The
// greeter itself is not run here (docs/lock-screen.md says how to).

#include <KLocalizedQmlContext>

#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlPropertyMap>
#include <QQuickItem>
#include <QQuickView>
#include <QScreen>
#include <QSignalSpy>
#include <QStandardPaths>
#include <QTemporaryDir>
#include <QTemporaryFile>
#include <QTest>

#include <memory>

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
    QQmlPropertyMap config;
    QObject owner; // of the engine, so that the views go first
    QQmlEngine &engine = *newEngine(&owner);
    int unlocks = 0; // as the greeter: quitting counts only when unlocked
    QUrl source;
    std::vector<std::unique_ptr<QQuickView>> views;

    explicit Greeter(const QString &folder = QStringLiteral(LOCK_SCREEN))
        : source(QUrl::fromLocalFile(folder + u"/LockScreen.qml"_s))
    {
        engine.addImportPath(QStringLiteral(QML_IMPORT_DIR));
        config.insert(u"alwaysShowClock"_s, true);
        config.insert(u"hideClockWhenIdle"_s, false);
        config.insert(u"showMediaControls"_s, true);
        engine.rootContext()->setContextObject(new KLocalizedQmlContext(&engine));
        engine.rootContext()->setContextProperty(u"authenticator"_s, &authenticator);
        engine.rootContext()->setContextProperty(u"config"_s, &config);
        engine.rootContext()->setContextProperty(u"kscreenlocker_userName"_s, u"Alex"_s);
        engine.rootContext()->setContextProperty(u"kscreenlocker_userImage"_s, QString());
        QObject::connect(&engine, &QQmlEngine::quit, &authenticator, [this] { unlocks += authenticator.unlocked; });
        auto *wallpaper = new QQuickItem;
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
        return QTest::qWaitFor([=, this] { return item("login", view)->opacity() == 1 && item("ember", view)->property("home").toReal() == 0 && item("face", view)->opacity() == 1; }, 3000);
    }
    bool atClock(int view = 0) const
    {
        return QTest::qWaitFor([=, this] { return item("login", view)->opacity() == 0 && item("ember", view)->property("home").toReal() == 1 && item("face", view)->opacity() == 1; }, 3000);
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
            if (type >= QtWarningMsg && text.contains("/lockscreen/ember/"_L1))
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
            QCOMPARE(g.item("dial")->property("still").toBool(), still);
            return;
        }
        QVERIFY(g.unlocksWithThePassword());
    }

    // Nobody is there: the clock, and nothing is drawn. The first key is typed.
    void theFirstKeyIsKept()
    {
        Greeter g;
        QVERIFY(g.show() && g.atClock());
        const QTime now = QTime::currentTime();
        QVERIFY(qAbs(g.item("dial")->property("time").toInt() - (now.hour() * 60 + now.minute())) % 1439 <= 1);
        QVERIFY(!g.item("time")->property("text").toString().isEmpty());
        QVERIFY(!g.item("login")->isVisible());
        QTRY_VERIFY(!g.item("cover")->isVisible());
        QTest::qWait(1500); // a tick's glow
        QSignalSpy frames(g.views[0].get(), &QQuickWindow::frameSwapped);
        QTest::qWait(1000);
        QVERIFY2(frames.count() <= 1, qPrintable(QString::number(frames.count()))); // a minute may pass
        const int started = g.authenticator.started;
        g.type("s");
        QVERIFY(g.awake());
        QVERIFY(g.authenticator.started > started);
        g.type("ecret"); // while the dial moves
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
        g.item("ember")->setProperty("capsLock", true);
        QCOMPARE(g.status(), u"Caps Lock is on"_s);
        g.key(Qt::Key_Return);
        QCOMPARE(g.authenticator.responses, QStringList{u"SECRET"_s});
        QCOMPARE(g.status(), u"Caps Lock is on • Unlocking failed"_s);
        QCOMPARE(g.unlocks, 0);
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
        QTRY_COMPARE(g.status(), u"Caps Lock is on"_s);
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

    // At the login the dial and the rest are where the login screen has them.
    void asTheLoginScreen()
    {
        Greeter g;
        QVERIFY(g.show());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QQuickItem *dial = g.item("dial");
        QCOMPARE(dial->position(), QPointF(960, 210));
        QCOMPARE(dial->property("radius").toReal(), 70.0);
        QCOMPARE(dial->property("fill").toReal(), 0.0);
        QCOMPARE(g.rect("avatar"), QRectF(880, 400, 160, 160));
        QCOMPARE(g.rect("password"), QRectF(740, 660, 440, 68));
    }

    void nothingOverlaps_data()
    {
        QTest::addColumn<QSize>("size");
        for (const QSize size : {QSize(800, 600), QSize(1024, 768), QSize(1280, 720), QSize(1366, 768), QSize(1920, 1080), QSize(2560, 1440), QSize(3440, 1440), QSize(3840, 2160), QSize(1080, 1920)})
            QTest::newRow(qPrintable(u"%1x%2"_s.arg(size.width()).arg(size.height()))) << size;
    }
    void nothingOverlaps()
    {
        QFETCH(QSize, size);
        Greeter g;
        g.authenticator.types = Authenticator::Fingerprint | Authenticator::Smartcard;
        QVERIFY(g.show(size));
        g.root()->setProperty("suspendToRamSupported", true);
        g.root()->setProperty("suspendToDiskSupported", true);
        const QRectF screen(QPointF(), size);
        const auto check = [&](QList<QRectF> parts) {
            parts.removeIf([](const QRectF &part) { return part.isEmpty(); }); // not on this machine
            for (int i = 0; i < parts.size(); ++i) {
                if (!screen.contains(parts[i]))
                    return u"part %1 is outside"_s.arg(i);
                for (int j = 0; j < i; ++j)
                    if (parts[i].intersects(parts[j]))
                        return u"parts %1 and %2"_s.arg(j).arg(i);
            }
            return QString();
        };
        const auto dial = [&] {
            const qreal r = g.item("dial")->property("radius").toReal();
            return QRectF(g.item("dial")->x() - r, g.item("dial")->y() - r, 2 * r, 2 * r);
        };
        QVERIFY(g.atClock());
        QCOMPARE(check({dial(), g.rect("time"), g.rect("date")}), QString());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QSignalSpy frames(g.views[0].get(), &QQuickWindow::frameSwapped); // the rows are laid out for one
        g.views[0]->update();
        QVERIFY(frames.wait());
        QCOMPARE(check({dial(), g.rect("avatar"), g.rect("password"), g.rect("status"), g.rect("fingerprint"), g.rect("smartcard"), g.rect("left"), g.rect("sleep"), g.rect("hibernate")}), QString());
    }

    // Ember's dial moves there and back. Ember Still, and Ember with Tick-Tock's
    // animations off, fade: the dial is at one place or the other.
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
        QQuickItem *dial = g.item("dial");
        QSet<int> places, shades;
        connect(dial, &QQuickItem::yChanged, dial, [&] { places << qRound(dial->y()); });
        connect(g.item("login"), &QQuickItem::opacityChanged, dial, [&] { shades << qRound(g.item("login")->opacity() * 100); });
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
        QCOMPARE(prompt.item("dial")->opacity(), 0.0);
        QVERIFY(!prompt.item("time")->isVisible());
        prompt.key(Qt::Key_Shift);
        QVERIFY(prompt.atLogin());
        QCOMPARE(prompt.item("dial")->opacity(), 1.0);
        QCOMPARE(prompt.item("dial")->y(), 210.0);
    }

    void theBottomRow()
    {
        Greeter g;
        QVERIFY(g.show());
        g.key(Qt::Key_Shift);
        QVERIFY(g.atLogin());
        QSignalSpy sleep(g.root(), SIGNAL(suspendToRam())), hibernate(g.root(), SIGNAL(suspendToDisk()));
        g.root()->setProperty("suspendToRamSupported", true);
        g.root()->setProperty("suspendToDiskSupported", true);
        QVERIFY(g.item("sleep")->isVisible() && g.item("hibernate")->isVisible());
        QCOMPARE(g.item("sleep")->property("text").toString(), u"Sleep"_s); // without the "&"
        QSignalSpy frames(g.views[0].get(), &QQuickWindow::frameSwapped);
        g.views[0]->update();
        QVERIFY(frames.wait());
        g.click("sleep");
        g.click("hibernate");
        QCOMPARE(sleep.count(), 1);
        QCOMPARE(hibernate.count(), 1);
        // What is typed while a button has the focus goes to the password again.
        g.item("sleep")->forceActiveFocus();
        g.type("xsecret");
        QCOMPARE(g.typed(), u"secret"_s);
        // Going to sleep clears it.
        QMetaObject::invokeMethod(g.root(), "clearPassword");
        QCOMPARE(g.typed(), QString());
    }

    // One switch for what is behind the dial.
    void theBackdrop()
    {
        Greeter g;
        QVERIFY(g.show());
        auto *wallpaper = g.engine.rootContext()->contextProperty(u"wallpaper"_s).value<QQuickItem *>();
        wallpaper->setParentItem(g.root());
        QQuickItem *backdrop = g.item("backdrop");
        QVERIFY(backdrop->property("own").toBool());
        QVERIFY(!wallpaper->isVisible());
        g.item("ember")->setProperty("backdrop", u"wallpaper"_s);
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
        for (const char *file : {"LoginField.qml", "Avatar.qml", "LoginPill.qml", "dial/EmberDial.qml", "dial/EmberBackdrop.qml", "dial/Geometry.js"})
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

    // Without the battery, the player or the on-screen keyboard it is Ember's still.
    void withoutWhatItCanMiss()
    {
        QTemporaryDir dir;
        QVERIFY(copy(dir.path()));
        for (const char *name : {"EmberBattery.qml", "EmberMediaControls.qml", "EmberKeyboard.qml"})
            QVERIFY(QFile::remove(dir.filePath(u"ember/"_s + QLatin1String(name))));
        Greeter g(dir.path());
        QVERIFY(g.show());
        QVERIFY(g.isEmber());
        g.type("secret");
        QVERIFY(g.atLogin());
        g.key(Qt::Key_Return);
        QCOMPARE(g.unlocks, 1);
    }
};

int main(int argc, char **argv)
{
    // Two screens, where the platform is the offscreen one.
    QTemporaryFile screens;
    if (qgetenv("QT_QPA_PLATFORM") == "offscreen" && screens.open()) {
        screens.write(R"({"synchronousWindowSystemEvents": false, "windowFrameMargins": false, "screens": [
            {"name": "One", "x": 0, "y": 0, "width": 4000, "height": 2400, "logicalDpi": 96, "logicalBaseDpi": 96, "dpr": 1},
            {"name": "Two", "x": 4000, "y": 0, "width": 4000, "height": 2400, "logicalDpi": 96, "logicalBaseDpi": 96, "dpr": 1}]})");
        screens.flush();
        qputenv("QT_QPA_PLATFORM", QByteArray("offscreen:configfile=" + screens.fileName().toUtf8()));
    }
    QStandardPaths::setTestModeEnabled(true);
    QGuiApplication app(argc, argv);
    LockScreenTest test;
    return QTest::qExec(&test, argc, argv);
}

#include "lock_screen_test.moc"
