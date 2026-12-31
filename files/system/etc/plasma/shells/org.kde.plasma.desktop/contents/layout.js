// KDE Plasma default desktop layout for Polariz-Lite (Polariz Glass v12.1 Shoreline)
// Mirrors org.polariz.desktop/contents/layouts/org.kde.plasma.desktop-layout.js.

// Top panel — non-floating (v12.1 fix so clicks always answer), Launchpad on LEFT, centered clock
var topPanel = new Panel();
topPanel.location = "top";
topPanel.height = 40;
topPanel.floating = false;
topPanel.lengthMode = "fill";
topPanel.hiding = "dodgewindows";

var launcher = null;
try {
  launcher = topPanel.addWidget("org.polariz.launchpad");
} catch (e) {
  launcher = null;
}
if (launcher) {
  launcher.currentConfigGroup = ["General"];
  launcher.writeConfig("iconSize", 128);
  launcher.writeConfig("favIconSize", 64);
  launcher.writeConfig("hideTile", false);
} else {
  var fallbackMenu = topPanel.addWidget("org.kde.plasma.kickoff");
  fallbackMenu.currentConfigGroup = ["General"];
  fallbackMenu.writeConfig("icon", "polariz-menu");
}

topPanel.addWidget("org.kde.plasma.appmenu");
topPanel.addWidget("org.kde.plasma.panelspacer");
topPanel.addWidget("org.kde.plasma.digitalclock");
topPanel.addWidget("org.kde.plasma.panelspacer");
topPanel.addWidget("org.kde.plasma.systemtray");
topPanel.addWidget("org.kde.plasma.showdesktop"); // Peek at Desktop button at the end

// Bottom panel — Polariz Shore Dock (fit-width floating capsule with native KWin frosted blur)
var dock = new Panel();
dock.location = "bottom";
dock.height = 92;
dock.floating = true;
dock.alignment = "center";
dock.hiding = "dodgewindows";
dock.lengthMode = "fit";

var sd = null;
try {
  sd = dock.addWidget("org.polariz.shoredock");
} catch (e) {
  sd = null;
}
if (!sd) {
  dock.height = 64;
  dock.floating = true;
  var dockTasks = dock.addWidget("org.kde.plasma.icontasks");
  dockTasks.currentConfigGroup = ["General"];
  dockTasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox.desktop",
    "applications:org.libreoffice.LibreOffice.writer.desktop",
    "applications:org.kde.konsole.desktop"
  ]);
}
