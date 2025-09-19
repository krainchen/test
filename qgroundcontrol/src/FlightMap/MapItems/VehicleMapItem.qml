/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick              2.3
import QtLocation           5.3
import QtPositioning        5.3
import QtGraphicalEffects   1.0

import QGroundControl               1.0
import QGroundControl.ScreenTools   1.0
import QGroundControl.Vehicle       1.0
import QGroundControl.Controls      1.0

/// Marker for displaying a vehicle location on the map
MapQuickItem {
    property var    vehicle                                                         /// Vehicle object, undefined for ADSB vehicle
    property var    map
    property double altitude:       Number.NaN                                      ///< NAN to not show
    property string callsign:       ""                                              ///< Vehicle callsign
    property double heading:        vehicle ? vehicle.heading.value : Number.NaN    ///< Vehicle heading, NAN for none
    property real   size:           _adsbVehicle ? _adsbSize : _uavSize             /// Size for icon
    property bool   alert:          false                                           /// Collision alert

    anchorPoint.x:  vehicleItem.width  / 2
    anchorPoint.y:  vehicleItem.height / 2
    visible:        coordinate.isValid

    property var    _activeVehicle: QGroundControl.multiVehicleManager.activeVehicle
    property bool   _adsbVehicle:   vehicle ? false : true
    property real   _uavSize:       ScreenTools.defaultFontPixelHeight * 5
    property real   _adsbSize:      ScreenTools.defaultFontPixelHeight * 2.5
    property var    _map:           map
    property bool   _multiVehicle:  QGroundControl.multiVehicleManager.vehicles.count > 1
    //修改位置
    property string flightMode:           vehicle.flightMode;
    property real   roll:                 vehicle.roll.rawValue;
    property real   groundSpeed:          vehicle.groundSpeed.rawValue;
    property real   airSpeed:             vehicle.airSpeed.rawValue;
    property real   climbRate:            vehicle.climbRate.rawValue;
    property real   altitudeRelative:     vehicle.altitudeRelative.rawValue;
    property real   flightDistance:       vehicle.flightDistance.rawValue;
    property real   distanceToHome:       object.distanceToHome.rawValue;

    property var    _batteryGroup:      vehicle && vehicle.batteries.count ? vehicle.batteries.get(0) : undefined
    property var   batteryPercentRemain: _batteryGroup ? _batteryGroup.percentRemaining.valueString  : 0
    property var   batteryVoltage:       _batteryGroup ? _batteryGroup.voltage.valueString  : 0
   //
    sourceItem: Item {
        id:         vehicleItem
        width:      vehicleIcon.width
        height:     vehicleIcon.height
        opacity:    _adsbVehicle || vehicle === _activeVehicle ? 1.0 : 0.5

        Rectangle {
            id:                 vehicleShadow
            anchors.fill:       vehicleIcon
            color:              Qt.rgba(1,1,1,1)
            radius:             width * 0.5
            visible:            false
        }
        DropShadow {
            anchors.fill:       vehicleShadow
            visible:            vehicleIcon.visible && _adsbVehicle
            horizontalOffset:   4
            verticalOffset:     4
            radius:             32.0
            samples:            65
            color:              Qt.rgba(0.94,0.91,0,0.5)
            source:             vehicleShadow
        }
        Image {
            id:                 vehicleIcon
            source:             _adsbVehicle ? (alert ? "/qmlimages/AlertAircraft.svg" : "/qmlimages/AwarenessAircraft.svg") : vehicle.vehicleImageOpaque
            mipmap:             true
            width:              size
            sourceSize.width:   size
            fillMode:           Image.PreserveAspectFit
            transform: Rotation {
                origin.x:       vehicleIcon.width  / 2
                origin.y:       vehicleIcon.height / 2
                angle:          isNaN(heading) ? 0 : heading
            }
        }
        //
        Rectangle {
            id:                         cchVehicleStatusView;
            anchors.bottom:             vehicleIcon.top;
            anchors.bottomMargin:  4
            anchors.horizontalCenter:   vehicleIcon.horizontalCenter;
            color:                      "#DDDDFF"
            radius:                     10
            width:                      buttonColumn.implicitWidth * 1.1
            height:                     buttonColumn.implicitHeight * 1.1
            opacity :                   0.8;
            border.color:               "black"
            border.width:               2

            Column {
                id:                 buttonColumn
                width:              statusNameRepeater.implicitWidth
                height:             statusNameRepeater.implicitHeight
                anchors.top:        parent.top
                anchors.topMargin:  6
                anchors.left:       parent.left
                anchors.leftMargin: 6
                spacing:            ScreenTools.defaultFontPixelHeight / 2

                Repeater {
                    id:     statusNameRepeater
                    model:  9
                    property var statusNames:  [ "电池剩余百分比: ", "电池电压: ", qsTr("飞行模式："), qsTr("地速: "), qsTr("空速: "), qsTr("爬升速度: "), qsTr("相对高度: "), qsTr("飞行距离: "),"到home点距离: "]
                    property var statusValues: [batteryPercentRemain, batteryVoltage, flightMode, groundSpeed.toFixed(2), airSpeed.toFixed(2), climbRate.toFixed(2), altitudeRelative.toFixed(2), flightDistance.toFixed(2), distanceToHome.toFixed(2)]
                    property var statusUnits: ["%", "v", "", "(m/s)", "(m/s)", "(m/s)", "(m)", "(m)", "(m)"]

                    Row{
                        id: _row
                        QGCLabel {
                            color:                            "#424200"
                            horizontalAlignment:              Text.AlignHCenter
                            font.pointSize:                   ScreenTools.mediumFontPointSize * 1.0
                            text:                             statusNameRepeater.statusNames[index]
                            font.bold:                        true
                        }
                        QGCLabel {
                            color:                            "#336666"
                            horizontalAlignment:              Text.AlignHCenter
                            font.pointSize:                   ScreenTools.mediumFontPointSize *1.0
                            text:                             statusNameRepeater.statusValues[index] + statusNameRepeater.statusUnits[index]
                            font.bold:                        true
                        }
                    }
                }
            }
        }
//
        QGCMapLabel {
            id:                         vehicleLabel
            anchors.top:                parent.bottom
            anchors.horizontalCenter:   parent.horizontalCenter
            map:                        _map
            text:                       vehicleLabelText
            font.pointSize:             _adsbVehicle ? ScreenTools.defaultFontPointSize : ScreenTools.smallFontPointSize
            visible:                    _adsbVehicle ? !isNaN(altitude) : _multiVehicle
            property string vehicleLabelText: visible ?
                                                  (_adsbVehicle ?
                                                       QGroundControl.unitsConversion.metersToAppSettingsHorizontalDistanceUnits(altitude).toFixed(0) + " " + QGroundControl.unitsConversion.appSettingsHorizontalDistanceUnitsString + "\n" + callsign :
                                                       (_multiVehicle ? qsTr("Vehicle %1").arg(vehicle.id) : "")) :
                                                  ""

        }
    }
}
