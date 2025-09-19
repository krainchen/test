#pragma once

#include "QGCToolFactory.h"

class MytestViewFactory : public QGCToolFactory
{
    Q_OBJECT
public:
    MytestViewFactory(QGCApplication* app, QGCToolbox* toolbox);

    // QGCToolFactory overrides
    QString             iconResource    () const override;
    QString             name            () const override;
    QString             objectName      () const override;
    QQmlComponent* createComponent () const override;
};
