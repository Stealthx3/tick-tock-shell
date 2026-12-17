// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// A sound backend that writes down what the program asks for and hands it on
// to the real one, so the sound takes the way it always takes. A program loads
// it by TICKTOCK_SOUND_PLUGIN=ttsoundprobe.so; TTSOUND_REAL names the real
// plugin, TTSOUND_OUT the file. One line each, times in microseconds of the
// monotonic clock:
//   load <at> <took> <sound> <file>
//   play <at> <took> <sound> <volume> <1 if taken>
//   loop <at> <took> <sound> <loop, -1 if refused>
//   loopvolume <at> <took> <loop> <volume>
//   loopstop <at> <loop>
//   input <at> <when KWin had it, ms> <kind>
//   frame <at>          a window's new frame is on its way to the screen

#include "soundbackend.h"

#include <QCoreApplication>
#include <QInputEvent>
#include <QMutex>
#include <QObject>
#include <QPluginLoader>
#include <QQuickWindow>
#include <QSet>

#include <cstdarg>
#include <cstdio>
#include <ctime>
#include <fcntl.h>
#include <unistd.h>

using ticktock::themes::SoundBackend;
using ticktock::themes::SoundLoops;

namespace
{
long long nowUs()
{
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1000000LL + ts.tv_nsec / 1000;
}

int out()
{
    static const int fd = open(qgetenv("TTSOUND_OUT").constData(), O_WRONLY | O_CREAT | O_APPEND | O_CLOEXEC, 0644);
    return fd;
}

__attribute__((format(printf, 1, 2))) void line(const char *format, ...)
{
    char text[1024];
    va_list args;
    va_start(args, format);
    const int n = vsnprintf(text, sizeof text, format, args);
    va_end(args);
    if (n > 0 && out() >= 0)
        [[maybe_unused]] const ssize_t written = write(out(), text, size_t(std::min<int>(n, sizeof text - 1)));
}
} // namespace

// Loops too (the Table's ambiance), when the real backend has them.
class SoundProbe : public QObject, public SoundBackend, public SoundLoops
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID TickTockSoundBackend_iid)
    Q_INTERFACES(ticktock::themes::SoundBackend ticktock::themes::SoundLoops)

public:
    SoundProbe()
    {
        QPluginLoader loader(qEnvironmentVariable("TTSOUND_REAL"));
        m_real = qobject_cast<SoundBackend *>(loader.instance());
        m_loops = qobject_cast<SoundLoops *>(loader.instance());
        if (!m_real)
            line("error no real backend: %s\n", qPrintable(loader.errorString()));
        if (qApp)
            qApp->installEventFilter(this);
    }
    QString name() const override { return m_real ? m_real->name() : QStringLiteral("none"); }
    bool isAvailable() override
    {
        const long long at = nowUs();
        const bool there = m_real && m_real->isAvailable();
        line("connect %lld %lld %d\n", at, nowUs() - at, there);
        return there;
    }
    int load(const QString &file, QString *error) override
    {
        const long long at = nowUs();
        const int sound = m_real->load(file, error);
        line("load %lld %lld %d %s\n", at, nowUs() - at, sound, qPrintable(file));
        return sound;
    }
    bool play(int sound, float volume) override
    {
        const long long at = nowUs();
        const bool taken = m_real->play(sound, volume);
        line("play %lld %lld %d %.6f %d\n", at, nowUs() - at, sound, double(volume), taken);
        return taken;
    }
    void stopAll() override { m_real->stopAll(); }
    int startLoop(int sound) override
    {
        const long long at = nowUs();
        const int loop = m_loops ? m_loops->startLoop(sound) : -1;
        line("loop %lld %lld %d %d\n", at, nowUs() - at, sound, loop);
        return loop;
    }
    bool setLoopVolume(int loop, float volume) override
    {
        const long long at = nowUs();
        const bool taken = m_loops && m_loops->setLoopVolume(loop, volume);
        line("loopvolume %lld %lld %d %.6f\n", at, nowUs() - at, loop, double(volume));
        return taken;
    }
    void stopLoop(int loop) override
    {
        line("loopstop %lld %d\n", nowUs(), loop);
        if (m_loops)
            m_loops->stopLoop(loop);
    }

    bool eventFilter(QObject *object, QEvent *event) override
    {
        const char *kind = nullptr;
        switch (event->type()) {
        case QEvent::MouseButtonPress: kind = "press"; break;
        case QEvent::MouseButtonRelease: kind = "release"; break;
        case QEvent::MouseMove: kind = "move"; break;
        case QEvent::Wheel: kind = "wheel"; break;
        case QEvent::KeyPress: kind = "key"; break;
        case QEvent::Expose:
            if (auto *window = qobject_cast<QQuickWindow *>(object); window && !m_windows.contains(window)) {
                m_windows.insert(window);
                connect(window, &QObject::destroyed, this, [this, window] { m_windows.remove(window); });
                connect(window, &QQuickWindow::frameSwapped, window, [] { line("frame %lld\n", nowUs()); }, Qt::DirectConnection);
            }
            break;
        default: break;
        }
        // Once per event: the window gets it first, its items after.
        if (kind && object->isWindowType())
            line("input %lld %llu %s\n", nowUs(), static_cast<unsigned long long>(static_cast<QInputEvent *>(event)->timestamp()), kind);
        return false;
    }

private:
    SoundBackend *m_real = nullptr;
    SoundLoops *m_loops = nullptr;
    QSet<QObject *> m_windows;
};

#include "probe.moc"
