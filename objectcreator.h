#ifndef OBJECTCREATOR_H
#define OBJECTCREATOR_H

#include <QObject>
#include <QQmlEngine>
#include <QQmlComponent>
#include <QQuickItem>
#include <QElapsedTimer>
#include <QVector>

class ObjectCreator : public QObject
{
    Q_OBJECT

public:
    explicit ObjectCreator(QObject *parent = nullptr);
    ~ObjectCreator();

    Q_INVOKABLE qint64 createObjectsFromCpp(int count, QQuickItem *parentItem);
    Q_INVOKABLE void cleanup();

signals:
    void progressUpdate(int current, int total);

private:
    QQmlEngine *m_engine;
    QQmlComponent *m_component;
    QVector<QObject*> m_createdObjects;
};

#endif // OBJECTCREATOR_H
