import QtQuick
import qs.Commons
import qs.Ui

BarWidget {
  id: root

  readonly property string pluginId: "oma.jul"
  moduleName: pluginId

  readonly property var jul: bar && bar.shell ? bar.shell.serviceFor(pluginId) : null
  readonly property bool playing: jul ? jul.playing : false
  readonly property string tooltip: !playing ? "Julkanalen"
    : (jul.nowPlaying !== "" ? jul.nowPlaying : "Julkanalen – hämtar låt…")

  visible: jul !== null
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    slotSize: Style.bar.iconSlot
    tooltipText: root.tooltip
    // Baren läser texten när pekaren kommer in; visa ny låt direkt om den byts
    // medan man hovrar.
    onTooltipTextChanged: if (tooltipHovered && root.bar) root.bar.showTooltip(button, tooltipText)
    onTooltipHoveredChanged: if (root.jul) root.jul.hovered = tooltipHovered
    iconComponent: Component {
      Image {
        source: Qt.resolvedUrl(root.playing ? "icon-red.png" : "icon-white.png")
        width: Style.bar.iconCanvas
        height: Style.bar.iconCanvas
        sourceSize.width: Style.bar.iconCanvas * 3
        sourceSize.height: Style.bar.iconCanvas * 3
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
      }
    }
    onPressed: function(b) {
      if (b === Qt.LeftButton && root.jul) root.jul.toggle()
    }
  }
}
