#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include "filecontroller.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

       qmlRegisterType<FileController>("FileManager", 1, 0, "FileController");

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("FileManager", "Main");

    return app.exec();
}
