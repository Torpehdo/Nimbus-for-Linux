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

echo "Downloading NimbusStudioInstaller.exe..."
curl -fL --progress-bar "https://download.nimbusrev.xyz/client/windows/version-a48ed3e9233477b1/NimbusStudioInstaller.exe" -o "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusStudioInstaller.exe"

mkdir -p "$HOME/.local/share/icons"
curl -fsL "https://nimbusrev.xyz/img/favicon.png" -o "$HOME/.local/share/icons/nimbusstudio.png" || true

mkdir -p "$HOME/.local/share/applications"

cat <<EOF > "$HOME/.local/share/applications/nimbusstudio.desktop"
[Desktop Entry]
Name=Nimbus Studio
Exec=env WINEPREFIX="$HOME/.nimbuswine" wine "C:\\\\users\\\\$USER\\\\Documents\\\\NimbusStudioInstaller.exe" %u
Type=Application
Terminal=false
MimeType=x-scheme-handler/nimbus-studio;
NoDisplay=true
EOF

cat <<EOF > "$HOME/.local/share/applications/nimbusstudio-menu.desktop"
[Desktop Entry]
Name=Nimbus Studio
Exec=env WINEPREFIX="$HOME/.nimbuswine" wine "C:\\\\users\\\\$USER\\\\Documents\\\\NimbusStudioInstaller.exe" --studio
Icon=$HOME/.local/share/icons/nimbusstudio.png
Type=Application
Terminal=false
Categories=Development;Game;
EOF

xdg-mime default nimbusstudio.desktop x-scheme-handler/nimbus-studio
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "Launching NimbusStudioInstaller.exe..."
wine "C:\\users\\$USER\\Documents\\NimbusStudioInstaller.exe" &

mkdir -p "$HOME/.local/bin"

cat <<EOF > "$HOME/.local/bin/nimbusstudio-uninstall"
#!/bin/bash
set -e

echo "Stopping any running Nimbus processes..."
if [ -d "$HOME/.nimbuswine" ]; then
    WINEPREFIX="$HOME/.nimbuswine" wineserver -k 2>/dev/null || true
fi

echo "Removing URL handler and shortcuts..."
rm -f "$HOME/.local/share/applications/nimbusstudio.desktop"
rm -f "$HOME/.local/share/applications/nimbusstudio-uninstall.desktop"
rm -f "$HOME/.local/share/icons/nimbusstudio.png"
rm -f "$HOME/.local/share/applications/nimbusstudio-menu.desktop"

if [ -f "$HOME/.config/mimeapps.list" ]; then
    sed -i '/x-scheme-handler\/nimbus-studio/d' "$HOME/.config/mimeapps.list"
fi

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

if [ ! -f "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusPlayerInstaller.exe" ]; then
    echo "Removing Wine prefix at $HOME/.nimbuswine..."
    rm -rf "$HOME/.nimbuswine"
else
    rm -f "$HOME/.nimbuswine/drive_c/users/$USER/Documents/NimbusStudioInstaller.exe"
    rm -rf "$HOME/.nimbuswine/drive_c/users/$USER/AppData/Local/Nimbus/Studio"
fi

rm -f "$HOME/.local/bin/nimbusstudio-uninstall"
echo "Nimbus Studio has been uninstalled!"
EOF

chmod +x "$HOME/.local/bin/nimbusstudio-uninstall"

cat <<EOF > "$HOME/.local/share/applications/nimbusstudio-uninstall.desktop"
[Desktop Entry]
Name=Uninstall Nimbus Studio
Exec=$HOME/.local/bin/nimbusstudio-uninstall
Icon=$HOME/.local/share/icons/nimbusstudio.png
Type=Application
Terminal=true
Categories=Development;Game;
EOF

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

sleep 15 && echo "Done!"
echo "To uninstall, run 'nimbusstudio-uninstall' in your terminal or select 'Uninstall Nimbus Studio' in your application menu."
