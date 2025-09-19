#pragma once

#include "QGCToolFactory.h"

class MytestFViewFactory : public QGCToolFactory
{
    Q_OBJECT
public:
    MytestViewFactory(QGCApplication* app, QGCToolbox* toolbox);

    // QGCToolFactory 虚函数重载
    QString         name            () const override;
    QString         objectName      () const override;
    QString         iconResource    () const override;
    QQmlComponent* createComponent () const override;
};
