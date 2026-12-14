# Google Gemini Setup Tool
### For Xiaomi China ROM / HyperOS Devices

![Banner](screenshots/menu.png)

A lightweight, rootless ADB tool (Windows `.bat` & Linux/macOS/Termux `.sh`) that enables **Google Gemini Assistant** on Xiaomi devices running **China ROM / HyperOS**—both via **Long Press Power Button** and **Hands-Free Voice Wake**!

Starting from **v1.3.0**:
1. **Reboot-Persistent Power Button**: Configures HyperOS's native shortcut keys (`long_press_power_key = launch_google_search`) alongside Android's `RoleManager` so Gemini persists across reboots without uninstalling Xiao AI.
2. **Voice Wake Bridge (`Xiao AI -> Gemini`)**: Includes a lightweight companion Accessibility APK ([gemini_voice_bridge.apk](apk/gemini_voice_bridge.apk)) that automatically dismisses Xiao AI's voice wake overlay (`voice_assist_root`) and launches the native **Google Gemini Voice Overlay** whenever you say `"小爱同学"` (or your custom wake word).

---

## Features

✔ Enable Google Gemini via Long Press Power Button (**Reboot-persistent**)

✔ **Voice Wake Bridge**: Wake Google Gemini hands-free by voice via Xiao AI's hardware DSP wake word (**No Root required**)

✔ Keep Xiaomi AI (Xiao AI) installed for Mi Home / custom wake words, or optionally uninstall it

✔ Configure Default Assistant via Android `RoleManager` & Voice Interaction Service

✔ Grant required microphone & Accessibility permissions automatically via ADB (bypasses Android 13–16 *"Restricted setting"* blocks)

✔ Restore stock Xiaomi Voice Assistant & original Power Button mapping anytime

✔ Detailed multi-layer Assistant & Voice Wake Bridge status check

---

## Requirements

### Device Requirements
- Xiaomi / Redmi / POCO device
- HyperOS / MIUI China ROM
- **Google App** installed (`com.google.android.googlequicksearchbox`)
- **Google Gemini App** recommended (`com.google.android.apps.bard`, with Gemini selected as Assistant inside Google App)
- USB Debugging, Install via USB, & USB Debugging (Security Settings) enabled

### PC Requirements
- **Windows**: Windows 10 / 11
- **Linux / macOS / Termux**: Bash shell environment
- ADB Tools (The Bash script can automatically install ADB via your package manager if missing)

Verify ADB installation:

```cmd
adb version
```

---

## Enable USB Debugging

1. Open **Settings** ➔ **About Phone**.
2. Tap **OS Version** (or **MIUI Version**) 7 times to unlock Developer Options.
3. Go back to **Settings** ➔ **Additional Settings** ➔ **Developer Options**.
4. Enable the following toggles:
   - **USB Debugging**
   - **Install via USB** *(Required if installing the Voice Wake Bridge APK)*
   - **USB Debugging (Security Settings)** *(Crucial for modifying HyperOS shortcut settings & granting permissions via ADB)*
5. Connect your device to the PC and allow the **RSA fingerprint authorization prompt** on your phone screen.

---

## Usage

### On Windows
Run the interactive batch script:
```cmd
Activation_google_gemini_assistant.bat
```

### On Linux / macOS / Termux
Grant executable permission and run the bash script:
```bash
chmod +x Activation_google_gemini_assistant.sh
./Activation_google_gemini_assistant.sh
```

You will see:

```text
[1] Setup Google Gemini Assistant (via Power Button)
[2] Restore Xiaomi Voice Assistant (Xiao AI)
[3] Check Assistant Status
[4] Setup Voice Wake Bridge (Xiao AI -> Gemini)
[5] About
[0] Exit
```

---

## Option 1
### Setup Google Gemini Assistant (via Power Button)

This option will:

1. Verify device connection & authorization.
2. Verify Google App (`com.google.android.googlequicksearchbox`) installation (and check if the Gemini app is installed).
3. Grant microphone permission:
   ```cmd
   adb shell pm grant com.google.android.googlequicksearchbox android.permission.RECORD_AUDIO
   ```
4. Configure HyperOS native Power Button shortcut & Android Default Assistant role:
   ```cmd
   adb shell settings put system long_press_power_launch_xiaoai 0
   adb shell settings put system long_press_power_key launch_google_search
   adb shell settings put global power_button_long_press 0
   adb shell cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox
   adb shell settings put secure assistant com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService
   adb shell settings put secure voice_interaction_service com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService
   ```
5. Verify the applied settings.
6. **Optional**: Ask whether you want to keep **Xiaomi Voice Assistant (Xiao AI)** (default: Keep — required if you want to use Option `[4] Voice Wake Bridge`) or uninstall it for User 0.

---

## Option 2
### Restore Xiaomi Voice Assistant (Xiao AI)

Re-installs Xiaomi Voice Assistant (if previously removed), disables the Voice Wake Bridge (if active), and restores HyperOS's native Power Button trigger & Default Assistant role back to Xiao AI:

```cmd
adb shell cmd package install-existing com.miui.voiceassist
adb shell settings put system long_press_power_launch_xiaoai 1
adb shell settings put system long_press_power_key launch_voice_assistant
adb shell settings put global power_button_long_press 0
adb shell cmd role remove-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox
adb shell cmd role add-role-holder android.app.role.ASSISTANT com.miui.voiceassist
```

---

## Option 3
### Check Assistant Status

Reads and displays:
- `system long_press_power_key`
- `system long_press_power_launch_xiaoai`
- `global power_button_long_press`
- `android.app.role.ASSISTANT` role holder
- `com.miui.voiceassist` installation state
- **Voice Wake Bridge** Accessibility status (`Enabled` / `Disabled`)

---

## Option 4
### Setup Voice Wake Bridge (`Xiao AI -> Gemini`)

Because China ROMs hardwire hardware DSP hotword detection to `com.miui.voiceassist:voice_trigger` and omit privileged Google `HotwordEnrollment` permissions, pure ADB settings alone cannot rebind the wake word.

Option `[4]` solves this **without Root** by installing and auto-enabling the bundled companion APK (`apk/gemini_voice_bridge.apk`):

1. Ensures `com.miui.voiceassist` and Google's `GsaVoiceInteractionService` are active.
2. Installs `apk/gemini_voice_bridge.apk` (`com.phahoang.geminictshelper`).
3. Grants `ACCESS_RESTRICTED_SETTINGS`, adds battery-optimization whitelist, and appends `XiaoAiBridgeService` to `enabled_accessibility_services` (preserving all your existing Accessibility apps).
4. **How it works at runtime**:
   - When you speak `"小爱同学"` (or a custom wake word configured inside Xiao AI), HyperOS spawns the `voice_assist_root` (`STATUS_BAR_SUB_PANEL`) overlay.
   - `XiaoAiBridgeService` immediately dismisses `voice_assist_root` (releasing the microphone while keeping `:voice_trigger` alive in the background) and invokes `IVoiceInteractionManagerService.showSessionFromSession` to pop up the **native floating Google Gemini Voice Overlay**!
   - **Smart Settings Guard**: Opening the Xiao AI main/settings app directly (`TYPE_APPLICATION`) is **never** hijacked, so you can freely edit Xiao AI settings or train custom wake words anytime.

---

## Safety & Reversibility

This utility is completely safe:
- Does **NOT** require an unlocked bootloader.
- Does **NOT** require root access (`su`).
- Does **NOT** alter read-only system partitions.
- Does **NOT** wipe or format user data.

Everything modified can be reverted back to stock Xiaomi AI anytime using `[2] Restore Xiaomi Voice Assistant (Xiao AI)` or `[4] -> [2] Disable Voice Wake Bridge`.

---

## Tested On

- Xiaomi HyperOS 1
- Xiaomi HyperOS 2
- Xiaomi HyperOS 3
- Xiaomi HyperOS 3.1
- Android 15
- Android 16

Additional versions may also work.

---

## Troubleshooting

### Device Unauthorized
Unlock your phone and accept the USB debugging RSA authorization prompt.

### Permission Denied / SecurityException
Enable all three toggles in **Developer Options**:
- **USB Debugging**
- **Install via USB**
- **USB Debugging (Security Settings)**

### Voice Wake Bridge Stops Responding After Hours Idle
HyperOS aggressively freezes background apps. Open **App Info** for **Gemini CTS & Voice Bridge** (`com.phahoang.geminictshelper`):
- Enable **Autostart** (自启动)
- Set Battery Saver to **No restrictions** (无限制)

---

## Disclaimer

This tool is not affiliated with Xiaomi or Google.

Use at your own risk. Always review the included ADB commands before running the tool.

---

## Screenshots

### Main Menu

![Main Menu](screenshots/menu.png)

### Activation Process

![Activation](screenshots/setup.png)

### Restore Process

![Restore](screenshots/restore.png)

### Status Check

![Status](screenshots/status.png)

### About

![About](screenshots/about.png)

---

## Download

Download latest version here:
[Releases](https://github.com/PhaPhePha/Google-Gemini-Setup-Tool/releases)

---

## Changelog

### v1.3.0

- **Voice Wake Bridge (`Xiao AI -> Gemini`)**: Added Option `[4]` with bundled lightweight Accessibility Bridge APK (`apk/gemini_voice_bridge.apk`) to redirect Xiao AI voice wake popups directly to the native floating Google Gemini Voice Overlay without Root
- **Reboot-Persistent Power Button**: Switched from AOSP `power_button_long_press 5` to native HyperOS shortcut settings (`long_press_power_key launch_google_search` + `long_press_power_launch_xiaoai 0` + `power_button_long_press 0`)
- **Xiao AI Coexistence**: Uninstalling `com.miui.voiceassist` is now optional (`[y/N]`) instead of forced
- **Android RoleManager Integration**: Added `cmd role add-role-holder android.app.role.ASSISTANT` and `voice_interaction_service` configuration
- **Full Xiao AI Restoration**: Option `[2]` now disables Voice Wake Bridge, restores Power Button shortcut keys, and restores Default Assistant role back to Xiao AI
- **Enhanced Status Check & Parity**: Option `[3]` inspects HyperOS shortcut keys, AOSP setting, Assistant Role, and Voice Wake Bridge status; added `[5] About` screen to Bash script

### v1.2.0

- Added ADB detection before launch
- Added Google App detection step
- Expanded setup workflow from 5 steps to 6 steps
- Fixed WRITE_SECURE_SETTINGS activation issues reported by users
- Improved HyperOS permission error handling
- Updated UI and version information
- General stability improvements

---

## Author

**PhaPhePha** - Original Windows Batch Script, Companion Bridge APK & Core Logic - [GitHub](https://github.com/PhaPhePha).

**Vanphat111** - POSIX Bash Refactoring, Package Manager Auto-Installer - [GitHub](https://github.com/vanphat111).

---

## License

This project is licensed under the MIT License.
See the LICENSE file for details.
