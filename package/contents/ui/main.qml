import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notification
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    // checking, missing, installing, ready, recording or transcribing
    property string phase: "checking"
    property string lastText: ""
    property string problem: ""

    readonly property string language: {
        const wanted = Plasmoid.configuration.language || Qt.locale().name.slice(0, 2)
        return ["es", "en", "it", "pt"].includes(wanted) ? wanted : "en"
    }
    readonly property string statusText: ({
        checking: i18n("Starting…"),
        missing: i18n("TinyASR is not installed yet"),
        installing: i18n("Installing TinyASR…"),
        ready: i18n("Click to dictate"),
        recording: i18n("Recording. Click to finish"),
        transcribing: i18n("Transcribing…")
    })[phase]

    Plasmoid.icon: "audio-input-microphone"
    Plasmoid.status: phase === "recording" || phase === "transcribing"
        ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Show Last Dictation")
            icon.name: "view-history"
            onTriggered: root.expanded = true
        }
    ]
    toolTipMainText: Plasmoid.title
    toolTipSubText: statusText

    // The global shortcut dictates; it does not open the popup.
    activationTogglesExpanded: false
    Plasmoid.onActivated: toggle()

    Component.onCompleted: run("dictate.sh", ["status"], code => {
        phase = code === 0 ? "ready" : "missing"
    })

    function quote(text) {
        return "'" + String(text).replace(/'/g, "'\\''") + "'"
    }

    function run(script, args, done) {
        const path = decodeURIComponent(Qt.resolvedUrl("../code/" + script).toString().replace(/^file:\/\//, ""))
        shell.start(["bash", path, ...args].map(quote).join(" "), done)
    }

    function osd(icon, text) {
        shell.start("busctl --user call org.kde.plasmashell /org/kde/osdService org.kde.osdService showText ss "
            + quote(icon) + " " + quote(text), () => {})
    }

    function fail(text) {
        problem = text
        notification.text = text
        notification.sendEvent()
    }

    function toggle() {
        if (phase === "ready") record()
        else if (phase === "recording") stop()
        else if (phase === "missing") expanded = true
    }

    function record() {
        phase = "recording"
        problem = ""
        osd("audio-input-microphone", i18n("Recording…"))
        run("dictate.sh", ["record", language, Plasmoid.configuration.pasteText ? "paste" : "copy"], (code, out, err) => {
            phase = code === 3 ? "missing" : "ready"
            if (out.trim() !== "") lastText = out.trim()
            if (code === 0) {
                if (!Plasmoid.configuration.pasteText) osd("edit-copy", i18n("Text copied"))
            } else if (code === 3) expanded = true
            else if (code === 4) osd("audio-input-microphone-muted", i18n("No speech heard"))
            else if (code === 5) fail(i18n("Another recording is already under way."))
            else if (code === 7) fail(i18n("The text was copied but could not be pasted. Press Ctrl+V."))
            else fail(i18n("Dictation failed: %1", err.trim().slice(-300)))
        })
    }

    function stop() {
        phase = "transcribing"
        run("dictate.sh", ["stop"], () => {})
    }

    function install() {
        phase = "installing"
        problem = ""
        run("setup.sh", [], (code, out, err) => {
            phase = code === 0 ? "ready" : "missing"
            if (code !== 0) problem = err.trim().slice(-600)
        })
    }

    P5Support.DataSource {
        id: shell
        property var waiting: ({})
        property int count: 0

        engine: "executable"
        onNewData: (source, data) => {
            const done = waiting[source]
            delete waiting[source]
            disconnectSource(source)
            if (done) done(data["exit code"], data["stdout"], data["stderr"])
        }

        function start(command, done) {
            // The number makes each source unique: equal ones would run once.
            const source = command + " # " + (++count)
            waiting[source] = done
            connectSource(source)
        }
    }

    Notification {
        id: notification
        componentName: "plasma_workspace"
        eventId: "warning"
        title: Plasmoid.title
        iconName: "audio-input-microphone"
    }

    compactRepresentation: MouseArea {
        id: compact

        hoverEnabled: true
        activeFocusOnTab: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        Accessible.role: Accessible.Button
        Accessible.name: root.toolTipMainText
        Accessible.description: root.statusText
        Accessible.onPressAction: root.toggle()
        Keys.onReturnPressed: root.toggle()
        Keys.onSpacePressed: root.toggle()
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) root.expanded = !root.expanded
            else root.toggle()
        }

        Kirigami.Icon {
            anchors.fill: parent
            visible: !busy.visible
            source: "audio-input-microphone-symbolic"
            active: compact.containsMouse
            isMask: true
            color: root.phase === "recording" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            opacity: root.phase === "missing" ? 0.5 : 1
        }
        PlasmaComponents.BusyIndicator {
            id: busy
            anchors.fill: parent
            visible: root.phase === "transcribing" || root.phase === "installing"
            running: visible
        }
    }

    fullRepresentation: PlasmaExtras.Representation {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.minimumHeight: Kirigami.Units.gridUnit * 14
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 18

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                PlasmaComponents.RoundButton {
                    implicitWidth: Kirigami.Units.gridUnit * 3
                    implicitHeight: implicitWidth
                    visible: root.phase === "ready" || root.phase === "recording"
                    icon.name: root.phase === "recording" ? "media-playback-stop" : "audio-input-microphone"
                    Accessible.name: root.statusText
                    onClicked: root.toggle()
                }
                PlasmaComponents.BusyIndicator {
                    visible: ["checking", "installing", "transcribing"].includes(root.phase)
                    running: visible
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Kirigami.Heading {
                        Layout.fillWidth: true
                        level: 3
                        text: root.statusText
                        wrapMode: Text.Wrap
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        visible: root.phase === "missing" || root.phase === "installing"
                        text: i18n("The model and its packages are downloaded once, about 100 MB. After that, your voice never leaves this computer.")
                        wrapMode: Text.Wrap
                        opacity: 0.75
                    }
                }
            }

            PlasmaComponents.Button {
                visible: root.phase === "missing"
                icon.name: "download"
                text: i18n("Install TinyASR")
                onClicked: root.install()
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.problem
                textFormat: Text.PlainText
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.Wrap
            }

            PlasmaComponents.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.lastText !== ""

                PlasmaComponents.TextArea {
                    text: root.lastText
                    textFormat: TextEdit.PlainText
                    readOnly: true
                    wrapMode: TextEdit.Wrap
                    Accessible.name: i18n("Last dictation")
                }
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.lastText === "" && root.phase === "ready"
                text: i18n("To dictate in any application, set a shortcut in this widget's settings, under Keyboard Shortcuts. Press it, speak, and press it again.")
                wrapMode: Text.Wrap
                opacity: 0.75
            }
            Item {
                Layout.fillHeight: true
                visible: root.lastText === "" && root.phase !== "ready"
            }
        }
    }
}
