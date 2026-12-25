import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_iconSize: iconSpin.value
    property alias cfg_favIconSize: favSpin.value

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: iconSpin
            Kirigami.FormData.label: i18n("App icon size (128 = Enormous):")
            from: 48; to: 256; stepSize: 8
        }
        QQC2.SpinBox {
            id: favSpin
            Kirigami.FormData.label: i18n("Favourites icon size (64 = Huge):")
            from: 32; to: 192; stepSize: 8
        }
    }
}
