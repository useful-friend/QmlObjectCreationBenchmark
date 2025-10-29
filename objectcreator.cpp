#include "objectcreator.h"
#include <QQmlContext>
#include <QDebug>

ObjectCreator::ObjectCreator(QObject *parent)
    : QObject(parent)
    , m_engine(nullptr)
    , m_component(nullptr)
{
}

ObjectCreator::~ObjectCreator()
{
    cleanup();
    if (m_component) {
        delete m_component;
    }
}

qint64 ObjectCreator::createObjectsFromCpp(int count, QQuickItem *parentItem)
{
    if (!parentItem) {
        qWarning() << "Parent item is null!";
        return -1;
    }

    m_engine = qmlEngine(parentItem);
    if (!m_engine) {
        qWarning() << "Could not get QML engine!";
        return -1;
    }

    cleanup();

    if (!m_component) {
        m_component = new QQmlComponent(
            m_engine,
            QUrl(QStringLiteral("qrc:/qt/qml/ObjectCreationBenchmark/TestComponent.qml")),
            QQmlComponent::PreferSynchronous,
            this
            );

        if (m_component->isError()) {
            qWarning() << "Component errors:" << m_component->errors();
            return -1;
        }
    }

    QElapsedTimer timer;
    timer.start();

    for (int i = 0; i < count; ++i) {
        QObject *obj = m_component->create();

        if (obj) {
            QQuickItem *item = qobject_cast<QQuickItem*>(obj);
            if (item) {
                item->setParentItem(parentItem);
                item->setProperty("xPos", (i % 10) * 80);
                item->setProperty("yPos", (i / 10) * 80);
                m_createdObjects.append(obj);
            } else {
                delete obj;
            }
        }

        if (i % 100 == 0) {
            emit progressUpdate(i, count);
        }
    }

    emit progressUpdate(count, count);

    qint64 elapsed = timer.elapsed();
    qDebug() << "C++ created" << count << "objects in" << elapsed << "ms";

    return elapsed;
}

void ObjectCreator::cleanup()
{
    for (QObject *obj : m_createdObjects) {
        obj->deleteLater();
    }
    m_createdObjects.clear();
}
