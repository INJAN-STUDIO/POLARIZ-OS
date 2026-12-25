// Polariz layout v9 (Shoreline): one long rounded top panel (Launchpad on the left) + short invisible-frame Shore Dock + desktop widgets.
// Wallpaper: Polariz Bears (system-wide /usr/share/wallpapers/Polariz-Bears)
try {
  var ds = desktops();
  for (var d = 0; d < ds.length; d++) {
    ds[d].wallpaperPlugin = "org.kde.image";
    ds[d].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    ds[d].writeConfig("Image", "file:///usr/share/wallpapers/Polariz-Bears");
  }
} catch (e) {}

var oldPanels = panels();
for (var i = 0; i < oldPanels.length; i++) { oldPanels[i].remove(); }

// ---- top: a single long floating rounded panel. Polariz Launchpad button on the LEFT (Windows key opens it too).
var top = new Panel;
top.location = "top";
top.height = 40;
top.floating = false;   // a floating top panel stopped answering clicks with the borderless glass frame
top.lengthMode = "fill";
top.hiding = "dodgewindows";
var launcher = null;
try { launcher = top.addWidget("org.polariz.launchpad"); } catch (e) { launcher = null; }
if (launcher) {
  launcher.currentConfigGroup = ["General"];
  launcher.writeConfig("iconSize", 128);      // Enormous
  launcher.writeConfig("favIconSize", 64);    // Huge
  launcher.writeConfig("hideTile", false);
} else {
  // Polariz Launchpad not installed: use the normal Plasma menu so there is still a launcher
  var fb = top.addWidget("org.kde.plasma.kickoff");
  fb.currentConfigGroup = ["General"];
  fb.writeConfig("icon", "polariz-menu");
}
top.addWidget("org.kde.plasma.appmenu");
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.digitalclock");
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.systemtray");
top.addWidget("org.kde.plasma.showdesktop");   // Peek at Desktop, at the end of the top panel

// ---- bottom: the Polariz Shore Dock. Full-width but invisible panel (frame made invisible by the theme)
// (south- elements in panel-background.svg). The glowing shore line + icy sea are in the wallpaper.
var dock = new Panel;
dock.location = "bottom";
dock.height = 123;
dock.floating = false;
dock.hiding = "dodgewindows";
dock.lengthMode = "fill";
var sd = null;
try { sd = dock.addWidget("org.polariz.shoredock"); } catch (e) { sd = null; }
if (!sd) {
  // Shore Dock missing: fall back to a normal dock so the desktop is still usable
  dock.height = 64; dock.floating = true;
  var tasks = dock.addWidget("org.kde.plasma.icontasks");
  tasks.currentConfigGroup = ["General"];
  tasks.writeConfig("launchers", ["applications:org.kde.dolphin.desktop", "applications:org.mozilla.firefox.desktop", "applications:org.kde.konsole.desktop", "applications:systemsettings.desktop"]);
}

// ---- desktop widgets on the right edge: clock + calendar (no media player). Old copies are removed first.
try {
  for (var k = 0; k < ds.length; k++) {
    try {
      var ws = ds[k].widgets();
      for (var w = ws.length - 1; w >= 0; w--) {
        var t = ws[w].type;
        if (t == "org.kde.plasma.digitalclock" || t == "org.kde.plasma.calendar" || t == "org.kde.plasma.mediacontroller") ws[w].remove();
      }
    } catch (e1) {}
    var r = screenGeometry(ds[k].screen);
    var x = r.x + r.width - 300;
    ds[k].addWidget("org.kde.plasma.digitalclock", x, r.y + 70, 280, 120);
    ds[k].addWidget("org.kde.plasma.calendar", x, r.y + 210, 280, 260);
  }
} catch (e) {}
