# Nimbus-for-Linux

Scripts to easily install and uninstall **Nimbus Player** and **Nimbus Studio** on Linux directly via terminal.

---

## Requirements
Before running the scripts, make sure you have the following dependencies installed:
* **Wine** (`wine`)
* **cURL** (`curl`)
* **On minimal/WM-only distros like Arch or Void, make sure you have xdg-utils.**
---

## Nimbus Player

### Install
1. Download `NimbusPlayerInstallerLinux.sh`
2. Open a terminal on the folder you downloaded it *(Do not run as `root`/`sudo`.)* and run:
```bash
chmod +x NimbusPlayerInstallerLinux.sh
./NimbusPlayerInstallerLinux.sh
```

### Uninstall
To remove Nimbus Player, run the uninstaller from your application menu or run `nimbus-uninstall` *(Do not run as `root`/`sudo`.)* in your terminal.

---

## Nimbus Studio

### Install
1. Download `NimbusStudioInstallerLinux.sh`
2. Open a terminal on the folder you downloaded it *(Do not run as `root`/`sudo`.)* and run:
```bash
chmod +x NimbusStudioInstallerLinux.sh
./NimbusStudioInstallerLinux.sh
```

### Uninstall
To remove Nimbus Studio, run the uninstaller from your application menu or run `nimbusstudio-uninstall` *(Do not run as `root`/`sudo`.)* in your terminal.

---

## License
This project is licensed under the **BSD 3-Clause License** - see the [LICENSE](LICENSE) file for details.

