// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Steady motion: an animation moves, turns, scales or fades what is drawn; it
// does not build a shape or lay out a text again in every frame, which is what
// made the zoom and the pull lag (2026-12-13). Plays the pies' and controls'
// animations with every component as pinned and counts (rebuildwatch.h).
//
// Usage: ticktock_steady_motion_test <import dir> <SteadyMotion.qml>

#include "rebuildwatch.h"

#include <QElapsedTimer>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QSGRendererInterface>

#include <cstdio>

namespace
{
struct Step {
    const char *name;
    QVariant argument;
    int frames; ///< How many frames to let pass after it.
};
struct Motion {
    const char *name;
    QList<Step> before; ///< Gets there, not counted.
    QList<Step> counted;
    /// The share of frames that may build something. What appears has to be
    /// made once, in a first frame or two: the small shares leave room for
    /// that and no more. The larger ones are what the components do today
    /// (2026-12-16); lower them as they improve, never raise one to pass.
    double limit;
};

QList<Step> times(int n, const Step &step)
{
    return QList<Step>(n, step);
}

void pass(QQuickWindow *window, RebuildWatch &watch, int frames)
{
    // Frames, not time: a slow machine gets as many. A picture at rest draws
    // none by itself, so ask for each.
    const qsizetype until = watch.frames().size() + frames;
    QElapsedTimer waited;
    waited.start();
    while (watch.frames().size() < until && waited.elapsed() < 10000) {
        window->update();
        QCoreApplication::processEvents(QEventLoop::WaitForMoreEvents, 20);
    }
}

/// Plays the steps; false when they changed nothing, so that a motion that no
/// longer runs cannot pass for a steady one.
bool play(QQuickWindow *window, RebuildWatch &watch, const QList<Step> &steps)
{
    const QVariant before = window->property("state");
    bool moved = false;
    for (const Step &step : steps) {
        QVariant result;
        if (!QMetaObject::invokeMethod(window, "act", Q_RETURN_ARG(QVariant, result), Q_ARG(QVariant, QString::fromLatin1(step.name)), Q_ARG(QVariant, step.argument))) {
            return false;
        }
        pass(window, watch, step.frames);
        moved = moved || window->property("state") != before;
    }
    return moved;
}
} // namespace

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    if (argc < 3) {
        return 2;
    }
    QQmlApplicationEngine engine;
    engine.addImportPath(app.arguments().at(1));
    engine.load(QUrl::fromLocalFile(app.arguments().at(2)));
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
    if (!window) {
        std::fprintf(stderr, "the scene did not load\n");
        return 2;
    }
    RebuildWatch watch(window);
    window->show();
    pass(window, watch, 5);
    if (window->rendererInterface()->graphicsApi() != QSGRendererInterface::Null) {
        std::fprintf(stderr, "run with QT_QUICK_BACKEND=rhi QSG_RHI_BACKEND=null: the software renderer builds another scene graph\n");
        return 2;
    }

    const QList<Step> home{{"summon", {}, 60}};
    const QList<Step> reel{{"summon", {}, 60}, {"choose", 0, 120}};
    const QList<Step> dial{{"summon", {}, 60}, {"choose", 2, 120}};
    const QList<Motion> motions{
        {"pie opens", {}, home, 0.15},
        {"aim goes round", home, {{"aim", 0, 6}, {"aim", 45, 6}, {"aim", 90, 6}, {"aim", 135, 6}, {"aim", 180, 6}, {"aim", 225, 6}, {"aim", 270, 6}, {"aim", 315, 6}}, 0.65}, // the hub's name, and the rim flash
        {"pie zooms", home, times(6, {"zoom", 1, 4}), 0.1},
        {"pull turns the ring", home, {{"pull", 230, 2}, {"pull", 240, 2}, {"pull", 250, 2}, {"pull", 260, 2}, {"pull", 270, 2}, {"pull", 280, 2}, {"endPull", {}, 30}}, 0.1},
        {"submenu opens", home, {{"choose", 1, 60}}, 0.5}, // the link between the two pies, drawn on
        {"reel opens", home, {{"choose", 0, 60}}, 0.2},
        {"reel zooms", reel, times(6, {"zoom", 1, 4}), 0.55}, // the tick ring (tick-tock-themes), and the reel's hub text, band edges and Back's orbit
        {"reel spins", reel, {{"turn", -4, 60}}, 1}, // not steady: the names, cut to the room they have at every angle
        {"back from the reel", reel, {{"back", {}, 60}}, 0.15},
        {"dial opens", home, {{"choose", 2, 60}}, 0.15},
        {"dial turns", dial, times(6, {"step", 1, 4}), 0.65}, // the value
        {"dial zooms", dial, times(6, {"zoom", 1, 4}), 0.65}, // all of it: the dial has no zoom by a transform yet
        {"colour wheel opens", home, {{"choose", 3, 60}}, 0.15},
        {"pad opens", home, {{"choose", 4, 60}}, 0.15},
        {"pie closes", home, {{"dismiss", {}, 40}}, 0.1},
    };
    int failures = 0;
    for (const Motion &motion : motions) {
        play(window, watch, motion.before);
        pass(window, watch, 60); // at rest
        watch.start();
        if (!play(window, watch, motion.counted)) {
            std::printf("FAIL %s: nothing moved\n", motion.name);
            ++failures;
            continue;
        }
        QList<int> most = watch.frames();
        const qsizetype frames = most.size();
        std::sort(most.begin(), most.end());
        const bool kept = watch.share() <= motion.limit;
        failures += kept ? 0 : 1;
        std::printf("%s %-20s something built in %3.0f %% of %3lld frames (limit %3.0f %%), median %d, most %d; now %s\n", kept ? "ok  " : "FAIL", motion.name, watch.share() * 100,
                    static_cast<long long>(frames), motion.limit * 100, most.value(frames / 2), most.value(frames - 1), qPrintable(window->property("state").toString()));
        play(window, watch, {{"dismiss", {}, 60}});
    }
    return failures == 0 ? 0 : 1;
}
