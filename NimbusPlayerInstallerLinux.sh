#!/bin/bash
# Copyright (c) 2026 Torpehdo
# Licensed under the BSD 3-Clause License. See LICENSE file in the project root.

set -e

export WINEPREFIX="$HOME/.nimbuswine"
export WINEARCH="win64"
export WINEDLLOVERRIDES="mshtml="

if [ ! -d "$HOME/.nimbuswine" ]; then
    echo "Creating isolated Wine prefix at $HOME/.nimbuswine..."
    wineboot --init
    wineserver -w

    echo "Removing host filesystem access..."
    rm -f "$HOME/.nimbuswine/dosdevices/z:"

    for dir in "Desktop" "Documents" "Downloads" "Music" "Pictures" "Videos" "Templates"; do
        TARGET_DIR="$HOME/.nimbuswine/drive_c/users/$USER/$dir"
        if [ -L "$TARGET_DIR" ]; then
            rm -f "$TARGET_DIR"
        fi
        mkdir -p "$TARGET_DIR"
    done

    echo "Configuring OpenGL renderer..."
    wine reg add "HKEY_CURRENT_USER\Software\Wine\Direct3D" /v "renderer" /t REG_SZ /d "gl" /f
    wine reg add "HKEY_CURRENT_USER\Software\Wine\DllOverrides" /v "d3d9" /t REG_SZ /d "builtin" /f
    wine reg add "HKEY_CURRENT_USER\Software\Wine\DllOverrides" /v "d3d10core" /t REG_SZ /d "" /f
    wine reg add "HKEY_CURRENT_USER\Software\Wine\DllOverrides" /v "d3d11" /t REG_SZ /d "" /f
    wine reg add "HKEY_CURRENT_USER\Software\Wine\DllOverrides" /v "dxgi" /t REG_SZ /d "" /f
    wineserver -w
fi

echo "Downloading NimbusPlayerInstaller.exe..."
curl -fL --progress-bar "https://download.nimbusrev.xyz/client/windows/version-b451c9aec1d8d92b/NimbusPlayerInstaller.exe" -o "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusPlayerInstaller.exe"

mkdir -p "$HOME/.local/share/icons"
curl -fsL "https://nimbusrev.xyz/img/favicon.png" -o "$HOME/.local/share/icons/nimbusplayer.png" || true

mkdir -p "$HOME/.local/share/applications"

cat <<EOF > "$HOME/.local/share/applications/nimbusclient.desktop"
[Desktop Entry]
Name=Nimbus Client
Exec=env WINEPREFIX="$HOME/.nimbuswine" wine "C:\\\\users\\\\$USER\\\\Documents\\\\NimbusPlayerInstaller.exe" %u
Type=Application
Terminal=false
MimeType=x-scheme-handler/nimbus-player;
NoDisplay=true
EOF

xdg-mime default nimbusclient.desktop x-scheme-handler/nimbus-player
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "Launching NimbusPlayerInstaller.exe..."
wine "C:\\users\\$USER\\Documents\\NimbusPlayerInstaller.exe" &

mkdir -p "$HOME/.local/bin"

cat <<EOF > "$HOME/.local/bin/nimbus-uninstall"
#!/bin/bash
set -e

echo "Stopping any running Nimbus processes..."
if [ -d "$HOME/.nimbuswine" ]; then
    WINEPREFIX="$HOME/.nimbuswine" wineserver -k 2>/dev/null || true
fi

echo "Removing URL handler and shortcuts..."
rm -f "$HOME/.local/share/applications/nimbusclient.desktop"
rm -f "$HOME/.local/share/applications/nimbus-uninstall.desktop"
rm -f "$HOME/.local/share/icons/nimbusplayer.png"

if [ -f "$HOME/.config/mimeapps.list" ]; then
    sed -i '/x-scheme-handler\/nimbus-player/d' "$HOME/.config/mimeapps.list"
fi

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

if [ ! -f "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusStudioInstaller.exe" ]; then
    echo "Removing Wine prefix at $HOME/.nimbuswine..."
    rm -rf "$HOME/.nimbuswine"
else
    rm -f "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusPlayerInstaller.exe"
    rm -rf "$HOME/.nimbuswine/drive_c/users/$USER/AppData/Local/Nimbus/Player"
fi

rm -f "$HOME/.local/bin/nimbus-uninstall"
echo "Nimbus Player has been uninstalled!"
EOF

chmod +x "$HOME/.local/bin/nimbus-uninstall"

cat <<EOF > "$HOME/.local/share/applications/nimbus-uninstall.desktop"
[Desktop Entry]
Name=Uninstall Nimbus
Exec=$HOME/.local/bin/nimbus-uninstall
Icon=$HOME/.local/share/icons/nimbusplayer.png
Type=Application
Terminal=true
Categories=Game;
EOF

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

sleep 15 && echo "Done!"
echo "To uninstall, run 'nimbus-uninstall' in your terminal or select 'Uninstall Nimbus' in your application menu."
