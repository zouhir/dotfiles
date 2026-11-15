#!/bin/bash
set -euo pipefail

# Plasma keeps panel layout in files it rewrites itself, so set it through
# its scripting API instead. Other widgets on the panel are left alone.
if ! gdbus introspect --session --dest org.kde.plasmashell --object-path /PlasmaShell >/dev/null 2>&1; then
  echo "plasmashell is not running; skipping panel setup" >&2
  exit 0
fi

gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
  --method org.kde.PlasmaShell.evaluateScript '
panels().forEach(function (p) {
  p.location = "bottom";
  p.lengthMode = "fill";
  p.floating = false;
  p.height = 36;
  p.hiding = "none";

  // Pin only Ghostty and Chrome, replacing the default launchers.
  p.widgets("org.kde.plasma.icontasks").forEach(function (w) {
    w.currentConfigGroup = ["General"];
    w.writeConfig("launchers", [
      "applications:com.mitchellh.ghostty.desktop",
      "applications:google-chrome.desktop",
    ]);
    w.reloadConfig();
  });
});
' >/dev/null
