# HP ProBook 450 G7 — OpenCore Hackintosh for macOS Tahoe

[![macOS](https://img.shields.io/badge/macOS-Tahoe-333333?logo=apple)](https://github.com/AntonioR-dev/HP-ProBook-450-G7-Hackintosh)
[![OpenCore](https://img.shields.io/badge/Bootloader-OpenCore-blue)](https://github.com/acidanthera/OpenCorePkg)

An OpenCore EFI configuration developed and tested on an **HP ProBook 450 G7** with **Intel Core i7-10610U**, targeting **macOS Tahoe 26.x**. The project aims to make the laptop practical as a daily-use macOS machine: working graphics, networking, external displays, audio, Apple ecosystem features, and custom fixes for HP-specific hardware.

> **Hardware-specific project:** this is not a universal HP ProBook EFI. Review every ACPI patch, kext, and SMBIOS setting before using it on another machine.

## Project at a glance

| Item | Configuration |
| --- | --- |
| Laptop | HP ProBook 450 G7 |
| CPU | Intel Core i7-10610U |
| Operating system | macOS Tahoe 26.x (working project installation: 26.7.3) |
| Bootloader | OpenCore |
| SMBIOS | MacBookPro16,2 |
| Wireless adapter | **Intel AX210** — replacement for the original Wi-Fi card |
| Wireless integration | Native macOS Wi-Fi integration through ForbiddenItlwm |

The original Wi-Fi module was replaced with an **Intel AX210** both to improve wireless/Bluetooth stability and to enable **native macOS Wi-Fi integration through ForbiddenItlwm**. The published EFI is intended for this modified hardware configuration; do not assume it will work with the factory wireless card.

> **ForbiddenItlwm is not included in this repository.** Obtain the kext yourself from the official project — [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) — place `ForbiddenItlwm.kext` in `EFI/OC/Kexts/`, and enable its entry in `config.plist` (`Kernel → Add`, set `Enabled` to `true`). Without it there is no Wi-Fi or Bluetooth. The official build provides standard Wi-Fi/Bluetooth; **wireless Sidecar additionally requires the author's custom build of ForbiddenItlwm, which is not shared.**

## Feature status

Results reported for the project laptop, not guaranteed for other hardware revisions.

| Feature | Status / notes |
| --- | --- |
| macOS boot | OpenCore boots macOS; 5-second picker timeout |
| Internal display | Working, including macOS brightness adjustment |
| Brightness shortcuts | Project includes a dedicated **F3/F4 ACPI hotkey patch**; see the verification note below |
| Keyboard | Internal keyboard with Italian PC layout |
| Ethernet | Realtek Gigabit Ethernet — Working |
| Wi-Fi and Bluetooth | Working — native macOS Wi-Fi integration through **ForbiddenItlwm** with Intel AX210 (ForbiddenItlwm kext **not bundled** — see note above) |
| HDMI | External video output working |
| USB-C DisplayPort | External DisplayPort output working |
| Audio output | Working |
| Internal microphone | Working after boot and after waking from sleep, with SIP enabled, using OpenCore-injected LatSOFAudio 1.1.6 and the [Core Audio HAL plug-in](docs/INTERNAL-MICROPHONE.md) |
| Apple services | iCloud, App Store, iMessage, FaceTime, AirDrop (both directions), Handoff and Continuity — Working |
| Wireless Sidecar | **(experimental)** — works with the author's **custom ForbiddenItlwm build** (not provided) |
| Apple Watch authorization prompts | **(experimental)** — approval prompts (not lock-screen unlock) work via the **bundled Eric-BlueToolFixup** (a BlueToolFixup fork with RPA patch) and the `-btlfxrpa` boot-arg; still requires a working ForbiddenItlwm for Wi-Fi/AWDL |

### Important: brightness patch verification

The published project's original v1.0.0 README describes **F3 = brightness down** and **F4 = brightness up** without Fn. Earlier experimental WMI patches did **not** fix these keys on the same laptop. The source below documents the later `SSDT-HPBRT` implementation; the exact released binary's behavior has not been independently reverified during this documentation update. Please test F3/F4 on your own device and report discrepancies. macOS brightness control through **Fn+C / Fn+W** was independently reported working.

## Custom fixes

### 1. HP F3/F4 brightness hotkeys — `SSDT-HPBRT`

HP firmware exposes embedded-controller queries `_Q87` and `_Q86`. The project-specific SSDT replaces the macOS-side handling of these methods (using ACPI method renaming to preserve the firmware methods as `ZQ87` and `ZQ86`).

- **F3 / `_Q87`** sends `Notify (\\_SB.PCI0.LPCB.PS2K, 0x0346)`, emulating the already-working **Fn+C / brightness down** path.
- **F4 / `_Q86`** sends `Notify (\\_SB.PCI0.LPCB.PS2K, 0x0445)`, emulating **Fn+W / brightness up**.
- Outside macOS, the original renamed firmware methods remain callable through the `Else` branches.

Source: [`Sorgente/SSDT-HPBRT.dsl`](Sorgente/SSDT-HPBRT.dsl). For the logic and testing limitations, see [Brightness hotkeys documentation](docs/BRIGHTNESS-HOTKEYS.md).

**This patch is hardware-specific.** It relies on the correct OpenCore ACPI rename configuration, device paths and the existing PS/2 keyboard driver. Do not combine it with earlier WMI test SSDTs.

### 2. Internal digital microphone — custom LatSOFAudio

The internal microphone needed a **modified LatSOFAudio implementation**: ordinary audio-output support alone did not provide a working internal digital microphone.

The HP-specific development focused on enabling the **Intel SOF digital-microphone capture path**, including firmware and DSP initialization, protecting coexistence with macOS **AppleHDA**, and preventing unsupported playback / RT5682 paths from interfering with working speaker and headphone audio. Development included *capture-only*, PCI/coexistence guards, and later experimental gain and sleep/wake variants.

On Tahoe, OpenCore loads the HP build of LatSOFAudio 1.1.6 with SIP fully enabled. Its companion HAL plug-in exposes the Intel microphone to apps. The dedicated guide includes both downloads and installation steps for the original v1.0.0 EFI.

Read [Internal microphone and LatSOFAudio notes](docs/INTERNAL-MICROPHONE.md) before rebuilding or installing this kext.

### 3. Machine-specific SSDTs and boot time

The generic Dortania samples `SSDT-PLUG-DRTNIA`, `SSDT-EC-USBX-LAPTOP` and `SSDT-PNLF` were replaced with SSDTs written for this laptop's DSDT:

| SSDT | What it does |
| --- | --- |
| [`SSDT-PLUG`](Sorgente/SSDT-PLUG.dsl) | Sets `plugin-type = 1` directly on the real CPU object `\_SB.PR00` (no runtime search over processor paths) |
| [`SSDT-EC-USBX`](Sorgente/SSDT-EC-USBX.dsl) | Adds a fake `EC` device (enabled only under macOS) next to the real `\_SB.PCI0.LPCB.EC0`, plus `USBX` with the laptop USB power limits |
| [`SSDT-PNLF`](Sorgente/SSDT-PNLF.dsl) | Minimal backlight device under `GFX0` with `_UID 0x13`, the value WhateverGreen expects for this iGPU; no register writes |

Checked on the project laptop: `plugin-type` is 1, PNLF has `_UID` 19, EC and USBX are present with the expected USB current limits, brightness works, and the ACPI error count is unchanged.

`Kernel -> Quirks -> SetApfsTrimTimeout` is now `0`. On this laptop's Intel 660p SSD, the APFS trim at boot always ran for about 10.5 seconds and hit its timeout. With the boot-time trim disabled, the time from kernel start to the login window fell from 13.6–18.4 s to **2.8 s** (measured without `-v`). The trade-off is that the boot volume is no longer trimmed at mount. If your SSD behaves differently, restore `-1` (the default).

## Download and installation

Use the [`EFI/`](EFI) folder in this repository and inspect it before copying it to your ESP. The published EFI ships **without any personal SMBIOS identifiers** and **without the ForbiddenItlwm kext**.

1. **Back up** your current working EFI and prepare a bootable USB recovery option.
2. Inspect your hardware configuration. This project uses an **Intel AX210**, not the factory Wi-Fi module.
3. Obtain **ForbiddenItlwm** from the [official repository](https://github.com/retropineaple/ForbiddenItlwm), place `ForbiddenItlwm.kext` in `EFI/OC/Kexts/`, and set its entry to `Enabled = true` in `config.plist`. The author's own build is a custom version that is not distributed here.
4. In `EFI/OC/config.plist`, populate `PlatformInfo -> Generic` with **your own** `MLB`, `ROM`, `SystemSerialNumber` and `SystemUUID`, appropriate for the configured SMBIOS.
5. Test the EFI **from USB first**; then verify boot, graphics, networking, audio, sleep and hotkeys.
6. Do not install an experimental microphone kext or experimental brightness SSDT on top of the working configuration without confirming compatibility and keeping a rollback path.

**Never reuse someone else's serialized Apple platform identifiers.**

## Repository structure

```text
EFI/                              OpenCore EFI (config.plist + kexts; ForbiddenItlwm NOT included, no personal SMBIOS)
README.md                         Project overview and feature matrix
Sorgente/SSDT-HPBRT.dsl           Source for the HP brightness hotkey patch
Sorgente/SSDT-PLUG.dsl            Source for plugin-type on _SB.PR00
Sorgente/SSDT-EC-USBX.dsl         Source for the fake EC and USBX power properties
Sorgente/SSDT-PNLF.dsl            Source for the backlight device (PNLF)
docs/BRIGHTNESS-HOTKEYS.md        ACPI method mapping and verification notes
docs/INTERNAL-MICROPHONE.md       Custom LatSOFAudio technical notes
```

The full OpenCore EFI is included in the [`EFI/`](EFI) folder (without the ForbiddenItlwm kext and without any personal SMBIOS identifiers). Copy it directly from the repository; there is no separate release download.

## Limitations and ongoing work

- F3/F4 behavior must be validated against the exact released EFI and hardware revision.
- The working microphone binaries are available. A reproducible source revision and matching SOF firmware version remain to be documented.
- Input gain and distortion can vary across experimental LatSOFAudio builds.
- Final boot-log review and broader testing on other HP ProBook 450 G7 configurations remain open.

## Credits and upstream projects

Built using work from the OpenCore and macOS Hackintosh communities, including [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg), [Lilu](https://github.com/acidanthera/Lilu), [WhateverGreen](https://github.com/acidanthera/WhateverGreen), [AppleALC](https://github.com/acidanthera/AppleALC), [VoodooPS2](https://github.com/acidanthera/VoodooPS2), [BrightnessKeys](https://github.com/acidanthera/BrightnessKeys), [OpenIntelWireless](https://github.com/OpenIntelWireless), and the upstream LatSOFAudio authors. Bluetooth ships **Eric-BlueToolFixup**, a third-party fork of acidanthera's BlueToolFixup that adds the RPA / Filter-Accept-List patch (`-btlfxrpa`). Original licenses and credits remain applicable to redistributed components.

This is an independent, community-maintained configuration and is **not affiliated with HP or Apple**.
