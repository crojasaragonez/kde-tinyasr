import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    property string cfg_language
    property alias cfg_pasteText: paste.checked

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Language you speak:")
            textRole: "text"
            valueRole: "value"
            model: [
                { value: "", text: i18n("Same as the system") },
                { value: "en", text: "English" },
                { value: "es", text: "Español" },
                { value: "it", text: "Italiano" },
                { value: "pt", text: "Português" }
            ]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_language))
            onActivated: cfg_language = currentValue
        }
        QQC2.CheckBox {
            id: paste
            Kirigami.FormData.label: i18n("When finished:")
            text: i18n("Paste the text in the active window")
        }
        QQC2.Label {
            text: i18n("The text is always copied to the clipboard.")
            font: Kirigami.Theme.smallFont
        }
    }
}
