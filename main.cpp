#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include "objectcreator.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    qmlRegisterType<ObjectCreator>("ObjectCreationBenchmark", 1, 0, "ObjectCreator");

    QQmlApplicationEngine engine;

    const QUrl url(QStringLiteral("qrc:/qt/qml/ObjectCreationBenchmark/Main.qml"));

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection
        );

    engine.load(url);

    return app.exec();
}
