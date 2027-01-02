# Nanolx

`Nanolx` is a set of meta-packages, configuration files (optionally, maintained through scripts), [scripts](#scripts), [utilities](#utilities), I use on my `Debian GNU/Linux` machines. The differentiation between *scripts* and *utilities* might be arbitrary, so for clarification: *scripts* alter system or user configuration, where *utilities* are general shell utilities.

**Note:** starting with version 5.0.0 `Nanolx` diverts the following system files to identify the system as `Nanolx` rather than `Debian GNU/Linux` (but "like" `Debian` for compatibility):

- `/etc/issue`
- `/etc/issue.net`
- `/etc/motd`
- `/etc/xdg/kcm-about-distrorc`
- `/usr/lib/os-release`

once `nanolx-base` package is installed. The diversion is reverted upon removal or purge of that package. Manual installation will not divert the system identification. Additionally `Nanolx` branding for `Cockpit` is added, a slightly modified 'kmscon' configuration, as well as a default `fastfetch` configuration displaying the `Nanolx` Logo rather than the `Debian` Logo.

*There's no technical reason for this - I've just put much time and love into this project so consider this self-praise.*

The package `nanolx-themes` will set `debian-mac-style` as the default `Plymouth` theme upon **first** install (not on upgrades), as well as `rEFInd-digital-void` as default `refind` theme. Both changes will be reverted upon package removal or purge.

While I'm not actively looking for donations, a tip is always welcome.

[![Liberapay](https://img.shields.io/badge/Liberapay-F6C915?logo=liberapay&color=a80030)](https://liberapay.com/nanolx)

## Release Information

see [debian/changelog](https://gitlab.com/Nanolx/nanolx/-/blob/master/debian/changelog?ref_type=heads) for changes

- Version:      5.1.0
- Release:      20270101
- Codename:     Solstice

## Git repository access

You can access the source from

- [GitLab Repository](https://gitlab.com/Nanolx/nanolx)

## Installation on Debian GNU/Linux

`Nanolx` is distributed via Git repository above or through my personal `Photonic` [apt repository](https://nanolx.org/posts/photonic/). Get its signing key located at:

[https://www.nanolx.org/apt/photonic2026.asc](https://www.nanolx.org/apt/photonic2026.asc)

and save it as:
* /etc/apt/trusted.gpg.d/photonic2026.asc

create:
* /etc/apt/sources.list.d/nanolx.sources

with the following content:

    Types: deb deb-src
    URIs: https://apt.nanolx.org/
    Suites: photonic
    Components: main
    Signed-By: /etc/apt/trusted.gpg.d/photonic2026.asc

then proceed to install. Install either

- `nanolx-base` + selected individual packages
    - `nanolx-base` only requires `nanolx-apt-sources` and `nanolx-apt-tools`
- `nanolx-full` for all packages except nanolx-citrix-config

If you prefer not to use the apt repository, you can install manually from the Git repository instead: clone it (see above) and run `sudo ./make install`, or one of the selective targets listed [below](#for-non-debian-gnulinux-users).

**Note:** `Nanolx` is built to be used with `Debian Sid` (unstable), additionally some of the sub-packages depend on packages only available from the `deb-multimedia` or my own `Photonic` repository, so both are considered required for `nanolx-full`. See also: `nanolx-apt` [script](#scripts) below.

## For non Debian GNU/Linux-Users

On `Debian`-based distributions (like `Ubuntu`) you'll likely not be able to meet all dependencies of the meta-packages. On non Debian-based distributions you'll be able to use the following system administration [scripts](#scripts):

* `hugo-push`
* `nanolx-backup` (if `systemd` is in use)
* `nanolx-ctx`
* `nanolx-gtksettings-kde`
* `nanolx-skel`
* `nanolx-pam-yubikey`
* `nanolx-refind`

you may want to install them manually if desired. The general [utilities](#utilities) work on all GNU/Linux distributions. Clone the Git repository first (see above), then run the following commands as root (e.g. via `sudo`) to install the desired components:

* ./make install    - install everything
* ./make scripts    - only install system administration scripts + config
* ./make updateconf - only update system administration scripts configuration
* ./make utils      - only install general shell utilities

## License

`Nanolx` is licensed under the GNU GPL v3 (or newer).

## Packages

refer to [debian/control](https://gitlab.com/Nanolx/nanolx/-/blob/master/debian/control?ref_type=heads) for full description and pulled packages.

1. `nanolx-full`
    * pulls all packages below, except `nanolx-citrix-config`
2. `nanolx-base`
    * base-package pulling `nanolx-apt-sources` and `nanolx-apt-tools`
    * diverts the system identification from `Debian` to `Nanolx`
3. `nanolx-admin`
    * pulls cli and gui tools for system administration, like gkdebconf, localepurge, packagesearch or cruft-ng.
4. `nanolx-apt-sources`
    * provides additional, curated, apt repositories - which are not enabled by default, see the `nanolx-apt` [script](#scripts) below.
5. `nanolx-apt-tools`
    * pulls nanolx-apt-sources and additional tools regarding apt, like gdebi, reprepro, debdelta.
6. `nanolx-cli`
    * pulls a collection of command line utilities, like rsync, mc, unp, plocate, bashstyle-ng and more.
7. `nanolx-x11`
    * pulls a small collection of ui tools, like psensor, conky, libgtk-nocsd0 and KDE/Plasma.
8. `nanolx-security`
    * pulls a collection of security related tools, like psad, lynis, rkhunter, clamav.
9. `nanolx-net`
    * pulls a collection of networking and connectivity tools, like firefox, thunderbird, kvirc, syncthing or nextcloud-desktop.
10. `nanolx-media-codecs`
    * pulls additional codecs for gstreamer, as well as libdvdcss2 and libbluray2.
11. `nanolx-media-cli`
    * pulls cli media tools, like lame, sox, flac, streamripper or cdparanoia.
12. `nanolx-media-x11`
    * pulls ui media tools, like audacity, geeqie, okular, gimp, k3b and more.
13. `nanolx-devel-cli`
    * pulls cli development tools, like ccache, schroot, sbuild, gcc/g++, lintian, gdb, code checking tools and more.
14. `nanolx-devel-android`
    * pulls android related tools, like adb, fastboot, gradle and more.
15. `nanolx-devel-x11`
    * pulls ui development tools, like cambalache, geany, bluefish, qownnotes and more.
16. `nanolx-games`
    * pulls a collection of games, including FreedroidRPG, Globulation2, Pingus, Supertuxkart, Lincity-NG, Neverball, Lutris Launcher and Zelda fan games.
17. `nanolx-games-emu`
    * pulls a collection of emulators, including dosbox, retroarch and more.
18. `nanolx-office`
    * pulls a collection of office related packages, like libreoffice, okular, gnucash or scantpaper.
19. `nanolx-yubikey`:
    * collection of `Yubikey` related tools.
20. `nanolx-themes`
    * this package installs the default theme collection I use, see [themes](#themes) below.
    * use `konsave -i /usr/share/nanolx/Nanolx.knsv` followed by `konsave -a Nanolx` if you want to apply the full KDE theme suite.
    * sets the default `Plymouth` theme to `debian-mac-style` and the default `refind` theme to `rEFInd-digital-void` upon first install (only).
21. `nanolx-citrix-config`
    * see [Citrix](#citrix) below.

## Scripts

`Nanolx` includes a set of system administration scripts, all ship their own manpage (`man <scriptname>`) and bash completion.

1. `nanolx-base`
    1. `nanolx-backup`   create and manage `systemd` timers for rsync backups alternatively create backup triggers for when a specific device/partition was plugged in (sends desktop notifications).
    2. `nanolx-skel`     enable or disable `Nanolx` skel files (`/usr/share/nanolx/skel`) for newly created users instead of `/etc/skel`.
        * **Note**: you most likely don't want that.
    3. `conky-on-second-screen`  uses `ydotool` to force `conky` on second screen. This is part of the `Nanolx` skel files, so not installed to `/usr`, see `skel/bin` if you want to check it. *If* you would be using the `Nanolx` skel the script would be installed to `${HOME}/bin`
2. `nanolx-apt-sources`
    1. `nanolx-apt`      manages additional repository configurations, including key handling, as well as matching pinning and apt configuration changes (both optional). Currently supported repos are:
        - debian (rolls-out full suite stable->experimental)
        - nanolx
        - liquorix
        - i2p
        - winehq
        - deb-multimedia
        - mozilla
    2. `nanolx-apt-hook` optional hook script for `apt update` which will check for completely new packages and list them (when run from terminal) and creates a history file, which can be inspected via `nanolx-apt show-new`, enable it via `nanolx-apt enable-listnew` or disable it via `nanolx-apt disable-listnew`. It allows to force update initramfs for `liquorix` kernels aswell, when specific system packages are updated via `nanolx-apt enable-liquorix-regen` or disable it via `nanolx-apt disable-liquorix-regen`. A third option is managed through `nanolx-refind` to keep `refind` default after updates of `grub` or `shim` - see below. All three possibilities can be manually enabled or disabled through editing `/etc/nanolx.conf`
3. `nanolx-apt-tools`
    1. `repokit`         personal wrapper script for `reprepro`, `sbuild` and `dpkg-buildpackage` with config file support, auto ftp-upload and more features.
    2. `nanolx-orbit`    manages installation of 3rdparty packages, including checking sha256sums, currently supported packages:
        - citrix
        - citrix-usb
        - citrix-epa
        - zoom
        - zoom vdi plugin
        - webex vdi plugin
        - mscorefonts (old Microsoft Fonts, free to use, still required by some old applications/games)
4. `nanolx-citrix-config`
    1. `nanolx-ctx`      see [Citrix](#citrix) below
5. `nanolx-yubikey`
    1. `nanolx-pam-yubikey`  script to enable password-less logins when a recognized `Yubikey` is plugged in, using **PAM**, currently hooked-into **PAM** modules:
        - login
        - sddm
        - su
        - sudo
        - sudo-i
        - polkit-1
        - kde

        optionally, the script can tell `logind` to lock the session, as soon as the `Yubikey` is plugged out.
6. `nanolx-themes`
    1. `nanolx-refind`   simple script to manage `rEFInd` bootloader themes, supports showing installed themes, setting theme, showing current theme in use or reverting to default, as well as ensuring `refind` stays default when `grub` or `shim` got updated.
7. `nanolx-x11`
    1. `nanolx-gtksettings-kde`     This scripts reads KDE's theme, icon, font, toolbar settings and creates Gtk3 (through ini file) and Gtk4 (through gsettings) configuration, as close as possible. Note that Adwaita apps may ignore some settings, additionally you may apply those settings to **root** as well (imagine opening `Synaptic` at night without being blinded).

## Utilities

`Nanolx` includes a set of general shell utilities, all ship their own manpage (`man <utils>`) and bash completion.

**Note:** These have been part of `BashStyle-NG` until version 11.6, but moved to `Nanolx` as of `BashStyle-NG` version 11.7, respectively `Nanolx` 5.1.0.

1. `nanolx-base`
     1. `basefile`      variant of `basename` for files
     2. `batchrename`   batch rename files in NAME-NNN.SUFFIX scheme, with additonal options
     3. `box`           create a boxes around text
     4. `camelcase`     camelcase transform string
     5. `check`         additional test functions (like check if value is integer, float or boolean true/false)
     6. `cleannames`    cleans up file or directory names for Windows compatibility, cleans up file for directory names when those aren't correct UTF-8 (e.g.: japanese filenames get scrambled by some unpacking tools); originally private shell script, reviewed and ported to `Python` by `Mistral`.
     7. `convasc`       convert ascii char to numerical equivalents
     8. `convbin`       convert binaries to other numerical equivalents
     9. `convdec`       convert decimals to other numerical equivalents
    10. `convhex`       convert hexadecimals to other numerical equivalents
    11. `convoct`       convert octals to other numerical equivalents
    12. `convtemp`      convert between °C, °F and °K
    13. `crypt`         crypt input string by shift 13 (also known as ceasars code)
    14. `deadlink`      find dead links
    15. `empty`         find empty files
    16. `list`          various `ls` variants
    17. `loop`          search for file inside colon-separated list of directories
    18. `map`           run a command on given files or directories
    19. `nanolx-help`   util to display fancy, colorful help messages
    20. `nseq`          print a sequence of numbers from X to Y of same width
    21. `power`         calculate powers of numbers
    22. `progressbar`   display a progressbar while given PID is running, with five visual styles
    23. `radical`       calculate square root of a number
    24. `random`        print random numbers or strings, with several options
    25. `randomfile`    run a command on a random file
    26. `round`         round number
    27. `ruler`         print a numbered ruler on the terminal
    28. `sufffix`       fix suffix for files (uses mimetype database)
    29. `treefind`      `tree`-ified variant of `find`
    30. `xmlpager`      pager for xml files with highlighted text
2. `nanolx-admin`
    1. `ngroups`        show groups current or given user is **not** part of
    2. `psgrep`         find process by name, like `pgrep`, but prints more information
    3. `systemkit`      show various system information, eg.: show cpu load, battery, used/free RAM
    4. `treeps`         `tree`-ified variant of `ps`
3. `nanolx-devel-android`
    1. `apkdump`        grab apk infos using `aapt`
4. `nanolx-devel-cli`
    1. `gitkit`         various companion functions for `git`
    2. `nvlist`         util written by `Mistral` which works like `nvmcp`, but prints the URL of the update as well, honours `nvchecker` settings. If `systemd` is available on the system, `nvlist` additionally allows to create a `systemd` user timer, which runs `nvchecker` at 07:00 and 19:00 (07:00 PM).
5. `nanolx-net`
    1. `hugo-push`      simple util to build a `hugo` website and push it to webspace using lftp, uses a configuration file.

## Themes

Use `konsave -i /usr/share/nanolx/Nanolx.knsv` followed by `konsave -a Nanolx` if you want to apply the full KDE theme suite.

The package `nanolx-themes` installs the following themes and effects, which are available in my `Photonic` apt repository. If you choose to not install `nanolx-themes` (or `nanolx-full`, which depends on `nanolx-themes`), you can install them individually.

1. `refind-theme-digital-void`: Futuristic red theme for rEFInd
2. `empty-butterfly-cursors`: Come in blue, butter, cyan, green, magenta, orange, purple, red, white and yellow.
3. `tela-icon-theme-red`:  Tela icon theme (Red variant)
4. `tela-icon-theme-red-dark`: Tela icon theme (Red Dark variant)
5. `plasma-global-theme-nothing`: Plasma theme inspired by Nothing design language
6. `kvantum-midnight-bright`: comes in blue, green, purple, red and yellow
7. `kwin-effect-geometry-change`: KWin animation for windows moved/resized by programs/scripts
8. `kwin-effect-aura-glow`: KWin aura glow animation for created/deleted windows
9. `kwin-script-kneko`: An Oneko-style script implemented in kwinscript
10. `kwin-script-kzones`: KDE KWin Script for snapping windows into zones
11. `kwin-script-remember-window-positions`: KWin Script for remembering application window properties
12. `kde-macesque-taskmanager`: A macOS-flavored task manager applet for KDE Plasma,
13. `kde-syntax-theme-revolunti`: syntax highlighting theme for Kate/KDevelop
14. `kde-thumbnail-bloom`: Whenever an inactive window disappears behind another one, Thumbnail Bloom shrinks it into a thumbnail and slides that thumbnail to the nearest free spot on the same screen, so nothing is ever completely hidden
15. `plasma-andromeda-launcher`: A simple Launcher for KDE Plasma based on the mmcklauncher
16. `plasma-kde-control-station`: A beautiful and modern configuration center for KDE plasma based on the kde_controlcentre
17. `plasma-advanced-separator`: Customizable separator widget for the KDE Plasma Desktop
18. `plasma-panel-colorizer`: Fully-featured widget to bring Latte-Dock and WM status bar customization features to the default Plasma panels.
19. `plasma-splash-infinity`: Infinity splash screen for plasma
20. `plasma-matrix-rain-wallpaper`: Provides a Matrix-esque "code rainfall" background wallpaper for Plasma 6, with some fun custommizations.
21. `plymouth-theme-debian-mac-style`: Debian Mac style Plymouth theme
22. `sddm-theme-pixel-rainyroom`: Pixel Rainy Room sddm theme

Here's a preview of the default `Nanolx` settings fully applied:

[![Nanolx Screenshot 01](screenshots/nanolx_preview_01.png "Plasma with Dolphin, Aurora Launcher and KDevelop (rendered via kde-thumbnail-bloom)"){width=500}](screenshots/nanolx_preview_01.png)

*Plasma with Dolphin, Aurora Launcher and KDevelop (rendered via kde-thumbnail-bloom)*

[![Nanolx Screenshot 02](screenshots/nanolx_preview_02.png "Plasma with Yakuake, Dolphin, Synaptic and KDevelop (all rendered via kde-thumbnail-bloom)"){width=500}](screenshots/nanolx_preview_02.png)

*Plasma with Yakuake open and Dolphin, Synaptic and KDevelop (all rendered via kde-thumbnail-bloom)*

[![Nanolx Screenshot 03](screenshots/nanolx_preview_03.png "Yakuake showing Nanolx fastfech configuration, prompt is Equinox from BashStyle-NG"){width=500}](screenshots/nanolx_preview_03.png)

*Yakuake showing Nanolx fastfech configuration, prompt is Equinox from BashStyle-NG*

[![Nanolx Screenshot 04](screenshots/nanolx_preview_04.png "Nanolx branding for Cockpit"){width=500}](screenshots/nanolx_preview_04.png)

*Nanolx branding for Cockpit*

The following only applies, when `Nanolx` is installed through apt repository on `Debian GNU/Linux`, for manual installation no system branding is changed.

[![Nanolx Screenshot 05](screenshots/nanolx_preview_05.png "Nanolx branding in KDE Infocenter"){width=500}](screenshots/nanolx_preview_05.png)

*Nanolx branding in KDE Infocenter*

## Citrix

The package `nanolx-citrix-config` is not automatically pulled by `nanolx-full`, as it requires citrix, zoom, incl. plugins to be already installed. For that purpose see the `nanolx-orbit` script, which is bundled with `nanolx-apt-tools`.

`nanolx-citrix-config` provides the script `nanolx-ctx` which allows you to enhance your Citrix experience by

* disable/enable Citrix telemetry
* switch between system's and Citrix' ssl certificates
* disable/enable scd logging (may pollute ${HOME})
* enable/disable teams optimizations
* restrict/allow Citrix Remote Session access to your local machine

If you use a Citrix version built with GCC 8, linked against old libraries, further options are available

* install Citrix bundled webkit2gtk version 4.0 to your system, or uninstall it
* enable PulseAudio dummy, required by some old version to work with PipeWire

`nanolx-ctx` checks what Citrix build you have, those two options do nothing, if you're using a new build of Citrix.

Additional options for `Zoom`

* register `Zoom` VDI plugin if it got unregistered for some reason
* enable/disable smart virtual backgrounds
* enable/disable (experimental) graphics/hardware acceleration

Additional options for `Webex`

* register `Webex` VDI plugin if it got unregistered for some reason

and checking the status of all above and Citrix itself.

## Disclaimer

`Nanolx` is mostly written by hand (note that the first release was in 2014, and for the utilities imported from `BashStyle-NG`: the first release of `BashStyle-NG` dropped 2007, both long before the advent of AI), starting with version 5.0.9 however, `Mistral` was used for assistance (most notable migrating all old-style translatable strings in shell scripts to new-style syntax, or mass-generating manpages/completion files for all utilities, bug hunting/code review). If `Mistral` was used further than just assisting, it's explicitely mentioned in the README or changelog accordingly, see `nvlist` [script](#scripts) above, or the improved certificate checks in `repokit`/`hugo-push` as examples.
