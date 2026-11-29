// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Loads every component's renderer QML module from the build tree and reads its
// placeholder ModuleInfo singleton. Usage: ticktock_qml_modules_test <import dir> <uri>...

#include <QCoreApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QScopedPointer>
#include <cstdio>

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    const QStringList args = app.arguments();
    if (args.size() < 3) {
        std::fprintf(stderr, "usage: %s <import dir> <uri>...\n", argv[0]);
        return 2;
    }
    QQmlEngine engine;
    engine.addImportPath(args.at(1));
    int failures = 0;
    for (const QString &uri : args.mid(2)) {
        const QByteArray qml = "import QtQml\nimport " + uri.toUtf8()
            + "\nQtObject { property string v: ModuleInfo.coreVersion }\n";
        QQmlComponent component(&engine);
        component.setData(qml, QUrl());
        QScopedPointer<QObject> object(component.create());
        if (!object) {
            std::fprintf(stderr, "%s: %s\n", qPrintable(uri), qPrintable(component.errorString()));
            ++failures;
            continue;
        }
        const QString v = object->property("v").toString();
        std::printf("%-28s %s\n", qPrintable(uri), qPrintable(v));
        if (v.isEmpty()) {
            ++failures;
        }
    }
    return failures == 0 ? 0 : 1;
}
