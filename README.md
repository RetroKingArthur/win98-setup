# win98-setup: Windows 98 SE on PCs and laptops <a href="https://buymeacoffee.com/retrokingarthur"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" height="32"></a>

Drivers, programs and a Setup that make a computer's devices work under
Windows 98 SE.

Supported machines:

- Sony VAIO VPCW11S1E netbook (Atom N280, Intel 945GSE / ICH7-M)
- Samsung Atom N450 netbook (Intel GMA 3150 / NM10, subsystem `144D:C072`),
  in progress: the Wi-Fi driver starts, and the sound, camera and display
  drivers install, and Laptop Manager shows the battery; Bluetooth, the
  wired network (Marvell 88E8040) and the Fn keys are open

One package, WIN98PC, for all of them. Its Setup looks at the devices the
computer has and offers the drivers for those; it knows the machine by the
subsystem id of its devices, and offers what belongs to one model (the
VAIO's LCD panel and FnKeys, each laptop's own Laptop Manager) only there.

Three repositories make it:

| Repository | What |
|---|---|
| win98-drivers | every driver, and how each works |
| win98-apps | every program |
| win98-setup (this one) | `SETUP.EXE`, and the package it installs from |

The first two are git submodules here: links to one exact commit of each. This
repository builds them from source and holds no copy of their files.

Unofficial: not made or supported by Sony, Atheros, Ricoh, Chicony or
Microsoft.

**Windows 98 SE has to be installed with
[Windows 9x QuickInstall](https://github.com/oerg866/win98-quickinstall)
by oerg866: that is the only supported way.** See [Install](#install).

## Features

### Setup (`SETUP.EXE`)

- Looks at this computer's devices and lists the drivers and programs it
  needs, each with a check box; what is installed already can be ticked to
  install it again.
- Installs from the `Programs` and `Drivers` folders next to it; programs
  go to `C:\Program Files\WIN98PC`.
- Replaces another driver on the Wi-Fi or Ethernet adapter with the open one.
- Sets what is not a driver: the LCD panel, the card readers' drive
  letters and the touchpad's name.
- Ends with a report of what it installed.
- Updates in place and keeps the programs' settings; run it again any time.
- Uninstall from Add/Remove Programs, the Remove button on its first page or
  `SETUP.EXE /uninstall`: the programs only, or everything (programs,
  their settings and the drivers).

### Drivers

| Device | Driver | Version | What works |
|---|---|---|---|
| Wi-Fi, Atheros AR9285 | `W98ATH.SYS`, from FreeBSD's `ath` | 1.0.0 | 802.11b/g/n; open, WEP and WPA2 Personal networks (with Network Tray) |
| Ethernet, Atheros AR8132 | `W98ALC.SYS`, from FreeBSD's `alc` | 1.0.0 | wired network |
| Bluetooth, Broadcom BCM2046 | `W98BT.SYS` | 1.0.0 | the radio and searching for devices; mice and keyboards are new and not yet tried (BtTray) |
| Camera, Chicony USB 2.0 | `W98CAM.SYS` | 1.0.0 | a Windows video capture device, with the picture sizes and controls (brightness, contrast and others) the camera offers; works with NetMeeting and any Video for Windows or DirectShow program |
| SD card reader, Ricoh R5C822 | `RICOHSD.MPD` | 1.0.0 | SD and SDHC cards as a removable drive with its own letter |
| Memory Stick reader, Ricoh R5C592 | `RICOHMS.MPD` | 1.0.0 | Memory Stick PRO (and Duo) read and write; older Memory Stick read only |
| Sound, Intel HD Audio | `HDA.SYS` (WDMHDA) | 0.26 | sound |
| Display, Intel GMA 950 | Velocity9x | 1.2.0 | the panel's 1366x768 in High Colour, with DirectDraw, Direct3D and OpenGL |
| Video decoder, Broadcom Crystal HD BCM70015 (some Samsung N150) | `W98CHD.AX`, `W98FILE.AX`, `W98CHD.VXD`, with Broadcom's firmware | 1.0.0 | H.264 up to 1920x1080 in AVI, MP4, MOV and MKV files, in Windows Media Player and other DirectShow players; works on the N150 through Setup |
| LCD panel, other devices | `VAIOLCD.INF`, `SYSNUL98.INF` | 1.0.0 | the VAIO's own panel instead of "Default Monitor"; names for devices that need no driver, so Device Manager shows no unknown devices |

The Wi-Fi and Ethernet drivers each come with a viewer (`ATHLOOK.EXE`,
`ALCLOOK.EXE`) that shows how the driver's start went.

### Programs

**Network Tray** (`NETTRAY.EXE`)
- Lists the Wi-Fi networks with their signal and security.
- Connects to open, WEP and WPA2 Personal networks; asks for the password.
- Remembers networks; Forget removes one.
- Gets an IP address once connected.
- Switches Wi-Fi off while the Ethernet cable is in.
- Starts with Windows (can be turned off).

**BtTray** (`BTTRAY.EXE`)
- Searches for Bluetooth devices and lists them with type and signal.
- Pairs (PIN or simple pairing) and connects a Bluetooth 2.1 mouse or
  keyboard, and reconnects it later.
- New: not yet tried on a real mouse or keyboard.

**Camera** (`CAMERA.EXE`)
- Live picture from the built-in camera, or any Video for Windows camera.
- Take a picture (Space, saved as BMP) and record video (R, saved as AVI),
  both into `My Documents\Camera`.
- Picture size, video source and display settings; fit the picture to the
  window.

**Laptop Manager** (`LAPMGR.EXE`)
- Processor speed: Auto (full speed only while busy) or one fixed speed:
  1.00 or 1.66 GHz, on the Samsung N150 also 1.16, 1.33 and 1.50 GHz. The
  processor halts when Windows is idle.
- The processor's temperature.
- A power icon: a plug on mains power, otherwise the battery and how full it
  is (the charge in its tooltip); "Show battery" turns it off. Warnings at
  10% and 5%. Without ACPI, Windows does not know the battery, so Laptop
  Manager reads it through FnKeys' `W98KEYS.VXD`: FnKeys has to be
  installed for the icon and the warnings.
- On the Samsung N150, Setup installs its own build, with its own
  `W98KEYS.VXD`: FnKeys is not needed (nor offered), and a click on the
  battery shows its charge, health and power. No Fn Lock there.
- Fn Lock.
- Hides the SD and Memory Stick drives while their slots are empty, and sets
  their drive letters.
- Details: everything it reads, in one window.
- Exit puts the processor back to full speed.

**FnKeys** (`FNKEYS.EXE`)
- The Fn keys: mute (Fn+F2), volume down and up (Fn+F3, F4), brightness
  down and up (Fn+F5, F6), with a bar on screen.

## Install

**Install Windows 98 SE with
[Windows 9x QuickInstall](https://github.com/oerg866/win98-quickinstall)
first: that is the only supported way.** QuickInstall installs a patched
Windows 98 SE quickly from a USB stick, a CD or an SD card, with native USB
2.0 and many drivers built in. A Windows 98 installed any other way may
work, but problems on it are not supported.

Then you need the Windows 98 SE CD or its files at hand: Windows may ask
for them when it sets the network adapters up.

1. Unzip `win98pc-<version>.zip` and copy its `WIN98PC` folder to a USB
   stick or a CD.
2. On the computer, copy the whole `WIN98PC` folder to `C:` first (reading the
   USB stick can freeze the netbook), then run `C:\WIN98PC\SETUP.EXE`.
   Its list shows the drivers and programs this computer needs, ticked;
   untick what you do not want.
3. Install. The last page reports what was installed. Press Finish and let
   Windows restart.
4. At the restart Windows finds the devices again ("New hardware found")
   and installs their drivers itself. If it asks to restart once more, say
   yes. If a network adapter had a fixed IP address, enter it again.
5. For Wi-Fi, click Network Tray's icon next to the clock, choose a
   network and enter its password.

### How Setup installs drivers

Windows 98 lets only its own installer put a driver on a device. So Setup
copies the driver, puts its INF in `WINDOWS\INF\OTHER` and removes the
device from Device Manager; at the restart Windows finds the device again
and installs the driver from that INF. A device that already runs our
driver is left alone; an update only replaces its files.

A Wi-Fi or Ethernet adapter on another driver is removed the same way. Our
INF names the adapter's full id, so Windows picks it over the other
driver's. Windows then sets the adapter up as a new one: it may ask for the
Windows 98 CD, and a fixed IP address has to be entered again.

**Hard disk or SATA SSD.** Nothing to install, but one setting: with the SATA
controller in the BIOS's IDE or *Compatibility* mode, Windows' own driver ignores
the disk if the BIOS leaves its old disk table (CMOS) empty, and Windows then uses
the disk through DOS. Setup sees that in `IOS.LOG` and sets `NoCMOSorFDPT` for the
first IDE channel, so the driver asks the disk itself. On the Samsung N150 reading
130 MB went from 11 to 3 seconds, without errors. The setting belongs to the disk
driver QuickInstall installs. In AHCI mode Setup can only say what to change:
on the N150, AHCI mode with the AHCI driver gave wrong data now and then. Why, and
what was measured: [win98-drivers, `disk/`](https://github.com/RetroKingArthur/win98-drivers/tree/main/disk).

Windows' driver shows every such disk as "GENERIC IDE  DISK TYPE95". Setup asks the
disk for its model and writes that in, for the first disk only. It is a name and
nothing else, and an INF cannot do it: the id it would have to match is the same for
all disks. On a new install it takes a second run of Setup, after the restart that
gives Windows' driver the disk.

The video decoder is not a device driver to Windows but a DirectShow filter:
Setup copies it with its VxD and the chip's firmware to
`WINDOWS\SYSTEM\W98CHD` and registers it.
Device Manager shows only the chip's name.

The LCD panel, the card readers' drive letters and the touchpad's name are
not drivers: Setup writes them directly, as Windows' own dialogs would.

## Update

1. Copy the new version's `WIN98PC` folder to the computer, as for an install.
2. Run its `SETUP.EXE`. The list shows each part already installed with
   its version, and "update <old> to <new>" where it has another version.
3. Install, then restart. The programs keep their settings and saved Wi-Fi
   networks.

To remove it: Add/Remove Programs, the Remove button on Setup's first page,
or `SETUP.EXE /uninstall`.

### How updates work

Each program Setup installs gets a record under
`HKLM\Software\WIN98PC\Components\<name>`: its version, files, shortcut and
"starts with Windows" entry. Each driver gets one under
`HKLM\Software\WIN98PC\Drivers\<name>`: its version, files and how its
devices are found (`defs[]` in `setup/src/drvinst.c`). An update or
uninstall removes exactly what the record lists, so renaming or moving a
file in a later version needs no migration code: change the `apps[]` table
in `setup/src/setup.c` and nothing else. An update keeps the programs'
own settings; only a full uninstall deletes them.

The one exception to "the records say what is installed" is the two network
adapters: where an adapter does not run the open driver, Setup offers it
ticked whatever the record says.

## Screenshots

Taken on the VAIO (how: `docs/screenshots/README.md`).

**Laptop Manager**: processor speed, Fn Lock, the card drives.

![Laptop Manager's menu](docs/screenshots/laptop-manager-menu.png)

**Network Tray**: the Wi-Fi networks.

![Network Tray](docs/screenshots/network-tray.png)

**BtTray**: searching for Bluetooth devices.

![BtTray](docs/screenshots/bttray.png)

**Camera**: the live picture.

![Camera](docs/screenshots/camera.png)

## Build

    git clone --recurse-submodules https://github.com/RetroKingArthur/win98-setup.git
    cd win98-setup
    ./build.sh

(in a clone without them: `git submodule update --init`)

builds Setup and runs its host tests, builds our drivers and programs in
`win98-drivers/` and `win98-apps/`, takes the drivers by others from
`machines/sony-vaio-vpcw11s1e/`, and writes

    dist/WIN98PC/                        what goes on the USB stick
    release/win98pc-<VERSION>.zip        the same, as one archive

Releases and GitHub's builds use

    ./docker-build.sh

which does the same in a container with exact compiler versions (GCC 16.2, clang 21)
and needs only Docker. It gives the same files on a Mac, on Linux and on GitHub.
`./build.sh` alone uses the compilers installed here: `clang`, `python3`, `perl`,
`openssl`, `zip` and `mingw-w64`; another compiler version gives other files.

The version comes from the `VERSION` file. The same commit on the same toolchain
gives the same archives byte for byte.

Setup's host tests (`setup/tests/`) are three: the device scan's
classification and report, the plan (which driver a computer needs, from
each state its adapters can be in) and the install itself, which runs
`drvinst.c` against a registry and a disk kept in memory and checks every
key and file an install or uninstall of the network drivers and the video
decoder writes or removes. None of them can show what Windows does at the restart.

### Taking newer drivers and programs

Setup does not follow the newest drivers and programs by itself: it stays on the
commits the submodules name until somebody moves them, so that nothing untried
gets into a release. Dependabot opens a pull request when there is something
newer. By hand:

    git -C win98-drivers fetch && git -C win98-drivers checkout <commit>
    git -C win98-apps fetch && git -C win98-apps checkout <commit>
    ./build.sh
    git add win98-drivers win98-apps

Merge it after the package has run on a laptop: the one GitHub built (the build's
artifact), or the same from `./docker-build.sh`.

They are now on the last commits **before `W98NET.VXD`** (win98-drivers on its branch
`before-w98net`, which adds only a fixed link order and the video decoder): the Network Tray there, with
`W98WIFI.VXD`, has worked on the VAIO; the new one has not run on a laptop yet. The
build stops if only one of the two is moved past that. To take the new pair, move
both submodules, change `W98WIFI.VXD` to `W98NET.VXD` in `build.sh` and
`setup/src/setup.c`, and have Setup remove the old `W98WIFI.VXD`.

## Limitations

- Hard disk: keep every partition below 137 GB. Only a disk on the controller's first
  channel gets the setting. Tried with the N150's own disk; no SSD was tried yet, and
  Windows 98 has no TRIM, so an SSD may get slower at writing over time.
- An installed card reader does not get the new `CardReader` mark from an update,
  because Setup then only replaces the driver's files.
- The video decoder plays H.264 only. An MP4 or MKV film with another kind of picture
  (DivX, H.265) plays its sound only, and subtitles are not shown.
- If a player has the video decoder open during a full uninstall, its files go at
  the restart but the empty folder `WINDOWS\SYSTEM\W98CHD` stays.

## Debugging

The programs keep no logs. Exit one and start it again with `/log` (for
example `"C:\Program Files\WIN98PC\NETTRAY.EXE" /log`) and it writes a `.LOG`
file next to itself. That works for Network Tray, BtTray, Laptop Manager and
FnKeys.

## Credits

- win98-drivers and win98-apps: our drivers and programs. The Wi-Fi and Ethernet
  drivers are FreeBSD's `ath` / `net80211` and `alc`, unchanged (ISC and BSD
  licences, stated in each file), with our own Windows 98 side around them. The
  card readers are written from the SD Association's simplified specifications
  and from notes on the Linux kernel's `r592` and `ms_block` / `mspro_block`
  drivers; the camera driver from the USB Video Class specification and
  Microsoft's Stream Class documentation; the laptop drivers from the VAIO's ACPI
  tables and by testing its keys.
- [WDMHDA](https://github.com/andrew-hoffman/WDMHDA) 0.26 by Andrew
  Hoffman: sound (Intel HD Audio), MIT licence, included unchanged.
- [Velocity9x](https://github.com/michaeldale/velocity9x) 1.2.0 by Michael
  Dale: display (Intel GMA 950), GPL 3, included unchanged.
- The video decoder's start-up code is from Broadcom's Linux driver (GPL 2). The
  chip's firmware is Broadcom's, included unchanged: `firmware/crystal-hd/`.

## Licence

MIT: see `LICENSE`. The two drivers by others under Credits keep their own
licences: WDMHDA is MIT, Velocity9x is GPL 3. The video decoder is GPL 2, and its
firmware has Broadcom's licence: it may be passed on unchanged with that text. Each
ships with its licence text.
