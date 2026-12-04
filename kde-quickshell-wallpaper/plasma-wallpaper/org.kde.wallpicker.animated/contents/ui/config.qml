import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root

    property alias cfg_WallpaperSource: sourceField.text
    property alias cfg_TransitionType: transitionCombo.currentValue
    property alias cfg_TransitionDuration: durationSpin.value
    property alias cfg_MuteVideo: muteCheck.checked
    property int cfg_FillMode: 2
    property color cfg_Color: "#0c0d10"
    property string cfg_ApplyNonce: ""

    QQC2.TextField {
        id: sourceField
        Kirigami.FormData.label: "Source:"
        Layout.fillWidth: true
    }

    QQC2.ComboBox {
        id: transitionCombo
        Kirigami.FormData.label: "Transition:"
        textRole: "label"
        valueRole: "value"
        model: [
            { label: "Fade", value: "fade" },
            { label: "Wipe", value: "wipe" },
            { label: "Center Curtain", value: "curtain" },
            { label: "Slide Left", value: "slideLeft" },
            { label: "Slide Up", value: "slideUp" },
            { label: "Zoom", value: "zoom" },
            { label: "None", value: "none" }
        ]
    }

    QQC2.SpinBox {
        id: durationSpin
        Kirigami.FormData.label: "Duration (ms):"
        from: 100
        to: 3000
        stepSize: 100
    }

    QQC2.CheckBox {
        id: muteCheck
        Kirigami.FormData.label: "Audio:"
        text: "Mute video wallpapers"
    }
}
