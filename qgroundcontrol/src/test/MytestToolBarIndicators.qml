// 文件: src/qml/MyCustomToolBarIndicators.qml
import QtQuick 2.12
import QtQuick.Layouts 1.11
import QGroundControl.Controls 1.0

RowLayout {
    QGCToolButton {
        text: qsTr("Fly")
        onClicked: mainWindow.showFlyView()
    }
    QGCToolButton {
        text: qsTr("Plan")
        onClicked: mainWindow.showPlanView()
    }
}
