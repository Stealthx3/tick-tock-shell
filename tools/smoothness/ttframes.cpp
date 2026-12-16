// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// ttframes: preloaded into a real Qt Quick program (LD_PRELOAD), it writes
// down what each thread did for each frame, for report.py. It changes nothing
// in the program. Every time is CLOCK_MONOTONIC in microseconds, the clock
// the driver's marks use too.
//
// TTFRAMES_OUT=<file>   where to write (without it, nothing is recorded)
// TTFRAMES_NODES=1      after each sync, also count the scene graph's shapes
//                       and texts whose geometry is not what it was the frame
//                       before. Costs render-thread time: not together with
//                       timings.
//
// Lines:
//   G <start> <end> <cpu>          the GUI thread was busy (not waiting for events)
//   S <window> <start> <end> <cpu> sync: the GUI thread stands still
//   R <window> <start> <end> <cpu> render, on the render thread
//   F <window> <time>              the frame was handed to the compositor
//   I <time> <kind>                input reached the program
//   N <window> <time> <nodes> <changed> <added> <removed> <vertices changed>

#include <QAbstractEventDispatcher>
#include <QCoreApplication>
#include <QEvent>
#include <QGuiApplication>
#include <QHash>
#include <QMutex>
#include <QPointer>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSGGeometryNode>
#include <QTimer>

#include <private/qquickitem_p.h>

#include <atomic>
#include <cstdio>
#include <dlfcn.h>
#include <poll.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

namespace
{
qint64 usOf(clockid_t id)
{
    timespec ts;
    clock_gettime(id, &ts);
    return qint64(ts.tv_sec) * 1000000 + ts.tv_nsec / 1000;
}
qint64 now()
{
    return usOf(CLOCK_MONOTONIC);
}
qint64 cpu()
{
    return usOf(CLOCK_THREAD_CPUTIME_ID);
}

FILE *out = nullptr;
QMutex outLock;
std::atomic<qint64> lastFrame{0};

// The GUI thread is idle only in the poll its event dispatcher announced
// (aboutToBlock): a poll of its own (a blocking D-Bus call) is a wait that
// holds everything up, and counts as busy.
bool aboutToWait = false;
qint64 busySince = 0;
qint64 busyCpu = 0;

bool onMainThread()
{
    return syscall(SYS_gettid) == getpid();
}

void idleStarts()
{
    const qint64 t = now();
    if (busySince && t - busySince >= 100) {
        QMutexLocker lock(&outLock);
        fprintf(out, "G %lld %lld %lld\n", (long long)busySince, (long long)t, (long long)(cpu() - busyCpu));
    }
}
void idleEnds()
{
    busySince = now();
    busyCpu = cpu();
}

template<typename Call>
int polled(Call call)
{
    if (!out || !aboutToWait || !onMainThread()) {
        return call();
    }
    aboutToWait = false;
    idleStarts();
    const int result = call();
    const int error = errno;
    idleEnds();
    errno = error;
    return result;
}

/// What a geometry node drew, to see whether it was built again.
quint64 hashOf(const QSGGeometry *g)
{
    if (!g) {
        return 0;
    }
    const size_t a = qHashBits(g->vertexData(), size_t(g->vertexCount()) * g->sizeOfVertex(), 17);
    const size_t b = g->indexCount() ? qHashBits(g->indexData(), size_t(g->indexCount()) * g->sizeOfIndex(), 31) : 0;
    return a ^ (b << 1);
}

class Watch : public QObject
{
public:
    Watch(QQuickWindow *window, int number, bool nodes)
        : QObject(window)
        , m_window(window)
        , m_number(number)
        , m_nodes(nodes)
    {
        // All on the thread that emits them: the render thread.
        connect(window, &QQuickWindow::beforeSynchronizing, this, [this] { start(m_sync); }, Qt::DirectConnection);
        connect(window, &QQuickWindow::afterSynchronizing, this, [this] {
            stop('S', m_sync);
            if (m_nodes) {
                countNodes();
            }
        }, Qt::DirectConnection);
        connect(window, &QQuickWindow::beforeRendering, this, [this] { start(m_render); }, Qt::DirectConnection);
        connect(window, &QQuickWindow::afterRendering, this, [this] { stop('R', m_render); }, Qt::DirectConnection);
        connect(window, &QQuickWindow::frameSwapped, this, [this] {
            const qint64 t = now();
            lastFrame = t;
            QMutexLocker lock(&outLock);
            fprintf(out, "F %d %lld\n", m_number, (long long)t);
        }, Qt::DirectConnection);
    }

private:
    struct Span {
        qint64 wall = 0;
        qint64 cpu = 0;
    };
    void start(Span &span)
    {
        span = {now(), cpu()};
    }
    void stop(char kind, const Span &span)
    {
        const qint64 t = now();
        const qint64 c = cpu();
        QMutexLocker lock(&outLock);
        fprintf(out, "%c %d %lld %lld %lld\n", kind, m_number, (long long)span.wall, (long long)t, (long long)(c - span.cpu));
    }
    void walk(QSGNode *node, QHash<const QSGNode *, quint64> &seen, int &changed, int &added, qint64 &vertices)
    {
        if (node->type() == QSGNode::GeometryNodeType) {
            const QSGGeometry *g = static_cast<QSGGeometryNode *>(node)->geometry();
            const quint64 hash = hashOf(g);
            seen.insert(node, hash);
            const auto before = m_before.constFind(node);
            if (before == m_before.constEnd()) {
                ++added;
                vertices += g ? g->vertexCount() : 0;
            } else if (*before != hash) {
                ++changed;
                vertices += g ? g->vertexCount() : 0;
            }
        }
        for (QSGNode *child = node->firstChild(); child; child = child->nextSibling()) {
            walk(child, seen, changed, added, vertices);
        }
    }
    void countNodes()
    {
        // The GUI thread is held here, so the item and its node stay put.
        QSGNode *root = QQuickItemPrivate::get(m_window->contentItem())->itemNodeInstance;
        if (!root) {
            return;
        }
        QHash<const QSGNode *, quint64> seen;
        int changed = 0;
        int added = 0;
        qint64 vertices = 0;
        walk(root, seen, changed, added, vertices);
        int removed = 0;
        for (auto it = m_before.keyBegin(); it != m_before.keyEnd(); ++it) {
            removed += seen.contains(*it) ? 0 : 1;
        }
        const qint64 total = seen.size();
        m_before = std::move(seen);
        QMutexLocker lock(&outLock);
        fprintf(out, "N %d %lld %lld %d %d %d %lld\n", m_number, (long long)now(), (long long)total, changed, added, removed, (long long)vertices);
    }

    QQuickWindow *m_window;
    int m_number;
    bool m_nodes;
    Span m_sync;
    Span m_render;
    QHash<const QSGNode *, quint64> m_before;
};

class Finder : public QObject
{
public:
    using QObject::QObject;
    bool eventFilter(QObject *object, QEvent *event) override
    {
        switch (event->type()) {
        case QEvent::PlatformSurface:
        case QEvent::Show:
        case QEvent::Expose:
            if (auto *window = qobject_cast<QQuickWindow *>(object); window && !m_known.contains(window)) {
                m_known.insert(window, ++m_count);
                connect(window, &QObject::destroyed, this, [this, window] { m_known.remove(window); });
                new Watch(window, m_count, qEnvironmentVariableIntValue("TTFRAMES_NODES") == 1);
                QMutexLocker lock(&outLock);
                fprintf(out, "W %d %s %s\n", m_count, window->metaObject()->className(), qPrintable(window->title().simplified().replace(QLatin1Char(' '), QLatin1Char('_'))));
            }
            break;
        case QEvent::MouseButtonPress:
        case QEvent::MouseButtonRelease:
        case QEvent::Wheel:
        case QEvent::KeyPress:
        case QEvent::TouchBegin:
        case QEvent::TouchEnd:
            if (object->isWindowType()) {
                QMutexLocker lock(&outLock);
                fprintf(out, "I %lld %d\n", (long long)now(), int(event->type()));
            }
            break;
        default:
            break;
        }
        return false;
    }

private:
    QHash<QObject *, int> m_known;
    int m_count = 0;
};

void begin()
{
    const QByteArray path = qgetenv("TTFRAMES_OUT");
    if (path.isEmpty() || out || !qobject_cast<QGuiApplication *>(QCoreApplication::instance())) {
        return;
    }
    out = fopen(path.constData(), "w");
    if (!out) {
        return;
    }
    setvbuf(out, nullptr, _IOFBF, 1 << 20);
    qunsetenv("TTFRAMES_OUT"); // not for the programs this one starts
    auto *app = QCoreApplication::instance();
    app->installEventFilter(new Finder(app));
    QObject::connect(QAbstractEventDispatcher::instance(), &QAbstractEventDispatcher::aboutToBlock, app, [] { aboutToWait = true; }, Qt::DirectConnection);
    idleEnds();
    // Written out between animations, not during one.
    auto *flush = new QTimer(app);
    QObject::connect(flush, &QTimer::timeout, app, [] {
        if (now() - lastFrame > 250000) {
            QMutexLocker lock(&outLock);
            fflush(out);
        }
    });
    flush->start(200);
}
} // namespace

Q_COREAPP_STARTUP_FUNCTION(begin)

extern "C" {
int poll(pollfd *fds, nfds_t count, int timeout)
{
    static const auto real = reinterpret_cast<int (*)(pollfd *, nfds_t, int)>(dlsym(RTLD_NEXT, "poll"));
    return polled([&] { return real(fds, count, timeout); });
}
int ppoll(pollfd *fds, nfds_t count, const timespec *timeout, const sigset_t *mask)
{
    static const auto real = reinterpret_cast<int (*)(pollfd *, nfds_t, const timespec *, const sigset_t *)>(dlsym(RTLD_NEXT, "ppoll"));
    return polled([&] { return real(fds, count, timeout, mask); });
}
int __poll_chk(pollfd *fds, nfds_t count, int timeout, size_t)
{
    return poll(fds, count, timeout);
}
int __ppoll_chk(pollfd *fds, nfds_t count, const timespec *timeout, const sigset_t *mask, size_t)
{
    return ppoll(fds, count, timeout, mask);
}
}
