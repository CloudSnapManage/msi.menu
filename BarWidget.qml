import QtQuick
import Quickshell
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.menu"

  readonly property string configPath: "/home/" + (Quickshell.env("USER") || "shrijan") + "/.config/omarchy/msi-menu.json"
  readonly property string configUrl: "file://" + configPath

  property string mode: "both"
  property string iconFile: "dragon-shield.svg"
  property string label: "MSI"
  property string color: "#ffffff"
  property int iconSize: 15
  property int fontSize: 11
  property int spacing: 5
  property bool bold: true
  property bool italic: true
  property string leftClick: "menu"

  property bool menuOpen: false
  property string activePage: "main" // "main" | "settings" | "power"
  property bool hovered: false
  property bool _loading: true

  function applyConfig(obj) {
    _loading = true
    if (!obj || typeof obj !== "object") { _loading = false; return }
    if (obj.mode === "both" || obj.mode === "shield" || obj.mode === "wordmark") mode = obj.mode
    if (typeof obj.iconFile === "string" && obj.iconFile.length > 0) iconFile = obj.iconFile
    if (typeof obj.label === "string") label = obj.label
    if (typeof obj.color === "string" && obj.color.length > 0) color = obj.color
    if (typeof obj.iconSize === "number") iconSize = Math.max(10, Math.min(26, Math.round(obj.iconSize)))
    if (typeof obj.fontSize === "number") fontSize = Math.max(8, Math.min(18, Math.round(obj.fontSize)))
    if (typeof obj.spacing === "number") spacing = Math.max(0, Math.min(16, Math.round(obj.spacing)))
    if (typeof obj.bold === "boolean") bold = obj.bold
    if (typeof obj.italic === "boolean") italic = obj.italic
    if (obj.leftClick === "menu" || obj.leftClick === "terminal") leftClick = obj.leftClick
    _loading = false
  }

  function loadConfig() {
    var xhr = new XMLHttpRequest()
    xhr.open("GET", root.configUrl + "?v=" + Date.now(), false)
    try {
      xhr.send()
      if ((xhr.status === 200 || xhr.status === 0) && xhr.responseText && xhr.responseText.trim().length > 0) {
        applyConfig(JSON.parse(xhr.responseText))
      } else {
        _loading = false
      }
    } catch (e) {
      _loading = false
    }
  }

  function saveConfig() {
    if (_loading || !root.bar) return
    var data = {
      mode: root.mode,
      iconFile: root.iconFile,
      label: root.label,
      color: root.color,
      iconSize: root.iconSize,
      fontSize: root.fontSize,
      spacing: root.spacing,
      bold: root.bold,
      italic: root.italic,
      leftClick: root.leftClick
    }
    var b64 = Qt.btoa(JSON.stringify(data, null, 2))
    var target = root.configPath.replace(/'/g, "'\\''")
    var cmd = "python3 -c \"import base64,os; p='" + target + "'; tmp=p+'.tmp'; open(tmp,'wb').write(base64.b64decode('" + b64 + "')); os.replace(tmp,p)\""
    root.bar.run(cmd)
  }

  function runCmd(cmd) {
    if (!root.bar) return
    root.menuOpen = false
    root.activePage = "main"
    root.bar.run(cmd)
  }

  function resetDefaults() {
    applyConfig({
      mode: "both",
      iconFile: "dragon-shield.svg",
      label: "MSI",
      color: "#ffffff",
      iconSize: 15,
      fontSize: 11,
      spacing: 5,
      bold: true,
      italic: true,
      leftClick: "menu"
    })
    saveConfig()
  }

  onModeChanged: saveConfig()
  onLabelChanged: saveConfig()
  onColorChanged: saveConfig()
  onIconSizeChanged: saveConfig()
  onFontSizeChanged: saveConfig()
  onSpacingChanged: saveConfig()
  onBoldChanged: saveConfig()
  onItalicChanged: saveConfig()
  onLeftClickChanged: saveConfig()

  Component.onCompleted: loadConfig()

  implicitWidth: row.implicitWidth + 12
  implicitHeight: root.bar ? root.bar.height : 28

  Rectangle {
    anchors.fill: parent
    anchors.margins: 2
    radius: 5
    color: root.menuOpen ? "#27272a" : (root.hovered ? "#1f1f23" : "transparent")
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: root.spacing

    Image {
      visible: root.mode === "shield" || root.mode === "both"
      anchors.verticalCenter: parent.verticalCenter
      source: Qt.resolvedUrl(root.iconFile)
      width: root.iconSize
      height: root.iconSize
      sourceSize.width: root.iconSize * 2
      sourceSize.height: root.iconSize * 2
      fillMode: Image.PreserveAspectFit
      smooth: true
    }

    Text {
      visible: root.mode === "wordmark" || root.mode === "both"
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: root.color
      font.pixelSize: root.fontSize
      font.bold: root.bold
      font.italic: root.italic
      font.letterSpacing: 1
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onEntered: root.hovered = true
    onExited: root.hovered = false
    onPressed: function(mouse) {
      if (!root.bar) return
      if (mouse.button === Qt.RightButton) {
        root.activePage = "main"
        root.menuOpen = !root.menuOpen
      } else {
        if (root.leftClick === "terminal") {
          root.bar.run("xdg-terminal-exec")
        } else {
          if (!root.bar.shell || typeof root.bar.shell.toggle !== "function" || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" })))
            root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
        }
      }
    }
  }

  PopupWindow {
    id: popup
    visible: root.menuOpen
    anchor.item: root
    anchor.edges: Edges.Bottom | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    implicitWidth: 268
    implicitHeight: (root.activePage === "main" ? mainPage.implicitHeight : (root.activePage === "power" ? powerPage.implicitHeight : settingsPage.implicitHeight)) + 24
    color: "transparent"

    Rectangle {
      anchors.fill: parent
      radius: 10
      color: "#18181b"
      border.color: "#3f3f46"
      border.width: 1

      // ─────────── MAIN MENU PAGE ───────────
      Column {
        id: mainPage
        visible: root.activePage === "main"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 4

        Row {
          width: parent.width
          bottomPadding: 6
          Text {
            text: "MSI Quick Menu"
            color: "#ffffff"
            font.bold: true
            font.pixelSize: 13
            width: parent.width - 22
          }
          Text {
            text: "✕"
            color: "#a1a1aa"
            font.pixelSize: 13
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.menuOpen = false }
          }
        }

        // Quick actions
        Repeater {
          model: [
            { title: "Open Terminal", icon: "❯_", cmd: "xdg-terminal-exec" },
            { title: "Open Omarchy Config", icon: "📁", cmd: "xdg-open ~/.config/omarchy" },
            { title: "Restart Shell", icon: "↻", cmd: "omarchy restart shell" },
            { title: "Reload Hyprland", icon: "⟳", cmd: "hyprctl reload" }
          ]
          delegate: Rectangle {
            width: mainPage.width; height: 28; radius: 6
            color: itemMa.containsMouse ? "#27272a" : "transparent"
            Row {
              anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
              Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.icon; color: "#a1a1aa"; font.pixelSize: 12; width: 18 }
              Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.title; color: "#f4f4f5"; font.pixelSize: 12 }
            }
            MouseArea {
              id: itemMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
              onClicked: root.runCmd(modelData.cmd)
            }
          }
        }

        Rectangle { width: parent.width; height: 1; color: "#27272a" }

        // Submenu: Settings
        Rectangle {
          width: mainPage.width; height: 28; radius: 6
          color: setMa.containsMouse ? "#27272a" : "transparent"
          Row {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
            Text { anchors.verticalCenter: parent.verticalCenter; text: "⚙"; color: "#e60012"; font.pixelSize: 13; width: 18 }
            Text { anchors.verticalCenter: parent.verticalCenter; text: "Settings (MSI Logo)"; color: "#f4f4f5"; font.pixelSize: 12; width: mainPage.width - 56 }
            Text { anchors.verticalCenter: parent.verticalCenter; text: "›"; color: "#a1a1aa"; font.pixelSize: 14 }
          }
          MouseArea {
            id: setMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: root.activePage = "settings"
          }
        }

        // Submenu: Power
        Rectangle {
          width: mainPage.width; height: 28; radius: 6
          color: pwrMa.containsMouse ? "#27272a" : "transparent"
          Row {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
            Text { anchors.verticalCenter: parent.verticalCenter; text: "⏻"; color: "#e60012"; font.pixelSize: 13; width: 18 }
            Text { anchors.verticalCenter: parent.verticalCenter; text: "Power"; color: "#f4f4f5"; font.pixelSize: 12; width: mainPage.width - 56 }
            Text { anchors.verticalCenter: parent.verticalCenter; text: "›"; color: "#a1a1aa"; font.pixelSize: 14 }
          }
          MouseArea {
            id: pwrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: root.activePage = "power"
          }
        }
      }

      // ─────────── POWER SUBMENU PAGE ───────────
      Column {
        id: powerPage
        visible: root.activePage === "power"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 4

        Row {
          width: parent.width
          bottomPadding: 6
          spacing: 6
          Text {
            text: "‹ Back"
            color: "#e60012"
            font.pixelSize: 12
            font.bold: true
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.activePage = "main" }
          }
          Text { text: "Power"; color: "#ffffff"; font.bold: true; font.pixelSize: 13 }
        }

        Repeater {
          model: [
            { title: "Lock Screen", icon: "🔒", cmd: "omarchy-system-lock || loginctl lock-session" },
            { title: "Suspend / Sleep", icon: "🌙", cmd: "systemctl suspend" },
            { title: "Log Out", icon: "↪", cmd: "hyprctl dispatch exit" },
            { title: "Reboot", icon: "↻", cmd: "systemctl reboot" },
            { title: "Shut Down", icon: "⏻", cmd: "systemctl poweroff" }
          ]
          delegate: Rectangle {
            width: powerPage.width; height: 28; radius: 6
            color: pMa.containsMouse ? "#27272a" : "transparent"
            Row {
              anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
              Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.icon; color: "#a1a1aa"; font.pixelSize: 12; width: 18 }
              Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.title; color: modelData.title === "Shut Down" ? "#f87171" : "#f4f4f5"; font.pixelSize: 12 }
            }
            MouseArea {
              id: pMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
              onClicked: root.runCmd(modelData.cmd)
            }
          }
        }
      }

      // ─────────── SETTINGS SUBMENU PAGE ───────────
      Column {
        id: settingsPage
        visible: root.activePage === "settings"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 9

        Row {
          width: parent.width
          spacing: 6
          Text {
            text: "‹ Back"
            color: "#e60012"
            font.pixelSize: 12
            font.bold: true
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.activePage = "main" }
          }
          Text { text: "MSI Logo Settings"; color: "#ffffff"; font.bold: true; font.pixelSize: 13 }
        }

        Text { text: "Display Mode"; color: "#a1a1aa"; font.pixelSize: 11 }
        Row {
          spacing: 6
          Repeater {
            model: ["both", "shield", "wordmark"]
            delegate: Rectangle {
              width: 76; height: 24; radius: 5
              color: root.mode === modelData ? "#e60012" : "#27272a"
              Text { anchors.centerIn: parent; text: modelData; color: "#ffffff"; font.pixelSize: 11 }
              MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.mode = modelData }
            }
          }
        }

        Text { text: "Label Text"; color: "#a1a1aa"; font.pixelSize: 11 }
        Rectangle {
          width: parent.width; height: 26; radius: 5
          color: "#27272a"; border.color: "#3f3f46"; border.width: 1
          TextInput {
            anchors.fill: parent; anchors.margins: 5
            text: root.label; color: "#ffffff"; font.pixelSize: 11
            onTextEdited: root.label = text
          }
        }

        Row {
          spacing: 8
          Rectangle {
            width: 68; height: 22; radius: 5
            color: root.bold ? "#e60012" : "#27272a"
            Text { anchors.centerIn: parent; text: "Bold"; color: "#fff"; font.pixelSize: 11; font.bold: true }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.bold = !root.bold }
          }
          Rectangle {
            width: 68; height: 22; radius: 5
            color: root.italic ? "#e60012" : "#27272a"
            Text { anchors.centerIn: parent; text: "Italic"; color: "#fff"; font.pixelSize: 11; font.italic: true }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.italic = !root.italic }
          }
        }

        Row {
          width: parent.width; spacing: 12
          Column {
            spacing: 4
            Text { text: "Icon: " + root.iconSize; color: "#a1a1aa"; font.pixelSize: 11 }
            Row {
              spacing: 4
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "-"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.iconSize = Math.max(10, root.iconSize - 1) } }
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "+"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.iconSize = Math.min(26, root.iconSize + 1) } }
            }
          }
          Column {
            spacing: 4
            Text { text: "Font: " + root.fontSize; color: "#a1a1aa"; font.pixelSize: 11 }
            Row {
              spacing: 4
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "-"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.fontSize = Math.max(8, root.fontSize - 1) } }
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "+"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.fontSize = Math.min(18, root.fontSize + 1) } }
            }
          }
          Column {
            spacing: 4
            Text { text: "Gap: " + root.spacing; color: "#a1a1aa"; font.pixelSize: 11 }
            Row {
              spacing: 4
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "-"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.spacing = Math.max(0, root.spacing - 1) } }
              Rectangle { width: 26; height: 22; radius: 4; color: "#27272a"; Text { anchors.centerIn: parent; text: "+"; color: "#fff" } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.spacing = Math.min(16, root.spacing + 1) } }
            }
          }
        }

        Text { text: "Label Color"; color: "#a1a1aa"; font.pixelSize: 11 }
        Row {
          spacing: 8
          Repeater {
            model: ["#ffffff", "#e60012", "#38bdf8", "#4ade80", "#facc15"]
            delegate: Rectangle {
              width: 22; height: 22; radius: 11; color: modelData
              border.width: root.color === modelData ? 2 : 0; border.color: "#ffffff"
              MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.color = modelData }
            }
          }
        }

        Text { text: "Left-Click Action"; color: "#a1a1aa"; font.pixelSize: 11 }
        Row {
          spacing: 6
          Repeater {
            model: ["menu", "terminal"]
            delegate: Rectangle {
              width: 80; height: 24; radius: 5
              color: root.leftClick === modelData ? "#e60012" : "#27272a"
              Text { anchors.centerIn: parent; text: modelData; color: "#ffffff"; font.pixelSize: 11 }
              MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.leftClick = modelData }
            }
          }
        }

        Rectangle {
          width: parent.width; height: 24; radius: 5; color: "#27272a"
          Text { anchors.centerIn: parent; text: "Reset Defaults"; color: "#a1a1aa"; font.pixelSize: 11 }
          MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetDefaults() }
        }
      }
    }
  }
}
