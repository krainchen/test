import QtQuick 2.12
import QtQuick.Controls 2.4
import QGroundControl.Controls 1.0

Item {
    // 必须有一个 objectName，它将用于在 C++ 中标识此视图
    objectName: "test"

    Rectangle {
        anchors.fill: parent
        color: "steelblue" // 使用醒目的颜色以便测试

        QGCLabel {
            anchors.centerIn: parent
            text: qsTr("This is My test")
            font.pointSize: 24
            color: "white"
        }
    }
}
