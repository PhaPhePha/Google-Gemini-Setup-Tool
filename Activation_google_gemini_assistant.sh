#!/bin/bash

ESC=$(printf '\033')
RED="${ESC}[91m"
GREEN="${ESC}[92m"
YELLOW="${ESC}[93m"
BLUE="${ESC}[94m"
CYAN="${ESC}[96m"
RESET="${ESC}[0m"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BRIDGE_APK="${SCRIPT_DIR}/apk/gemini_voice_bridge.apk"
BRIDGE_PKG="com.phahoang.geminictshelper"
BRIDGE_SVC="com.phahoang.geminictshelper/com.phahoang.geminictshelper.XiaoAiBridgeService"
BRIDGE_SVC_SHORT="com.phahoang.geminictshelper/.XiaoAiBridgeService"

# Check for ADB
if ! command -v adb &> /dev/null; then
    echo -e "\n${YELLOW}[INFO] ADB not found! Attempting to detect distro...${RESET}"
    echo "----------------------------------------"

    INSTALL_CMD=""

    if command -v pacman &>/dev/null; then
        echo -e "[+] Found: pacman (Arch Linux based)"
        INSTALL_CMD="sudo pacman -Syu --noconfirm android-tools"
    elif command -v dnf &>/dev/null; then
        echo -e "[+] Found: dnf (Modern RHEL/Fedora/CentOS)"
        INSTALL_CMD="sudo dnf install -y android-tools"
    elif command -v apt &>/dev/null || command -v apt-get &>/dev/null; then
        echo -e "[+] Found: apt/apt-get (Debian/Ubuntu based)"
        INSTALL_CMD="sudo apt update && sudo apt install -y adb"
    elif command -v zypper &>/dev/null; then
        echo -e "[+] Found: zypper (SUSE/openSUSE)"
        INSTALL_CMD="sudo zypper install -y android-tools"
    elif command -v apk &>/dev/null; then
        echo -e "[+] Found: apk (Alpine Linux)"
        INSTALL_CMD="sudo apk add android-tools"
    elif command -v pkg &>/dev/null; then
        echo -e "[+] Found: pkg (Termux)"
        INSTALL_CMD="pkg install -y android-tools"
    elif command -v brew &>/dev/null; then
        echo -e "[+] Found: brew (Homebrew)"
        INSTALL_CMD="brew install android-platform-tools"
    fi

    echo "----------------------------------------"

    if [ -n "$INSTALL_CMD" ]; then
        read -p "ADB is missing. Do you want to install it now? [Y/n]: " CHOICE
        CHOICE=$(echo "$CHOICE" | tr '[:upper:]' '[:lower:]')

        if [ "$CHOICE" = "n" ] || [ "$CHOICE" = "no" ]; then
            echo -e "${RED}[ERROR] ADB installation aborted by user.${RESET}"
            read -n 1 -s -r -p "Press any key to exit..."
            exit 1
        fi

        echo -e "${YELLOW}[*] Executing: $INSTALL_CMD${RESET}"
        eval "$INSTALL_CMD"

        if command -v adb &> /dev/null; then
            echo -e "${GREEN}[SUCCESS] ADB installed successfully!${RESET}\n"
            sleep 2
        else
            echo -e "${RED}[ERROR] Installation failed. Please install ADB manually.${RESET}"
            read -n 1 -s -r -p "Press any key to exit..."
            exit 1
        fi
    else
        echo -e "${RED}[ERROR] Could not reliably determine the package manager to install ADB.${RESET}"
        echo -e "Please install 'android-tools' or 'adb' manually."
        read -n 1 -s -r -p "Press any key to exit..."
        exit 1
    fi
fi

CHECK_DEVICE_CONNECTED() {
    echo "Checking device connection (Ensure USB Debugging is ON)..."
    local DEVICES_OUT
    DEVICES_OUT=$(adb devices | tr -d '\r')
    echo "$DEVICES_OUT"

    if echo "$DEVICES_OUT" | grep -q "unauthorized"; then
        echo -e "\n${RED}[ERROR]${RESET} ${YELLOW}Device unauthorized!${RESET}"
        echo -e "\nPlease unlock your phone and allow USB debugging (RSA fingerprint)."
        read -n 1 -s -r -p "Press any key to return to menu..."
        return 1
    fi

    if ! echo "$DEVICES_OUT" | grep -v "List of devices" | grep -q "device$"; then
        echo -e "\n${RED}[ERROR] No device detected!${RESET}"
        echo -e "\nPlease:"
        echo -e "- Connect your phone via USB"
        echo -e "- Enable USB Debugging"
        echo -e "- Allow the RSA fingerprint prompt\n"
        read -n 1 -s -r -p "Press any key to return to menu..."
        return 1
    fi
    return 0
}

DISABLE_BRIDGE_SERVICE_HELPER() {
    local CURRENT_ACC NEW_ACC
    CURRENT_ACC=$(adb shell settings get secure enabled_accessibility_services | tr -d '\r\n')
    if [ -z "$CURRENT_ACC" ] || [ "$CURRENT_ACC" = "null" ]; then
        return 0
    fi

    NEW_ACC=$(echo "$CURRENT_ACC" | tr ':' '\n' | grep -v "^${BRIDGE_PKG}/" | tr '\n' ':' | sed 's/:$//')
    if [ -z "$NEW_ACC" ]; then
        adb shell settings delete secure enabled_accessibility_services &>/dev/null
    else
        adb shell settings put secure enabled_accessibility_services "$NEW_ACC" &>/dev/null
    fi
}

MENU() {
    while true; do
        clear
        echo -e "   ${GREEN}Active${RESET} ${BLUE}____ _____ __  __ ___ _   _ ___"
        echo -e "         / ___| ____|  \/  |_ _| \ | |_ _|"
        echo -e "        | |  _|  _| | |\/| || ||  \| || |"
        echo -e "        | |_| | |___| |  | || || |\  || |"
        echo -e "         \____|_____|_|  |_|___|_| \_|___|${RESET} v1.3.0"
        echo ""
        echo -e "${CYAN}##################################################${RESET}"
        echo -e "${CYAN}#${RESET}            ${BLUE}G${RED}o${YELLOW}o${BLUE}g${GREEN}l${RED}e${RESET} ${BLUE}Gemini${RESET} ${YELLOW}Setup Tool${RESET}            ${CYAN}#${RESET}"
        echo -e "${CYAN}#${RESET}         ${YELLOW}for Xiaomi China ROM Devices${RESET}           ${CYAN}#${RESET}"
        echo -e "${CYAN}#${RESET}           ${YELLOW}by PhaPhePha & Vanphat111${RESET}            ${CYAN}#${RESET}"
        echo -e "${CYAN}##################################################${RESET}"
        echo ""
        echo "[1] Setup Google Gemini Assistant (via Power Button)"
        echo "[2] Restore Xiaomi Voice Assistant (Xiao AI)"
        echo "[3] Check Assistant Status"
        echo "[4] Setup Voice Wake Bridge (Xiao AI -> Gemini)"
        echo "[5] About"
        echo "[0] Exit"
        echo ""

        read -p "Select an option: " OPTION

        case "$OPTION" in
            1) SETUP ;;
            2) RESTORE ;;
            3) CHECK ;;
            4) VOICE_BRIDGE_MENU ;;
            5) ABOUT ;;
            0) exit 0 ;;
            *)
                echo -e "\nInvalid option!"
                read -n 1 -s -r -p "Press any key to continue..."
                ;;
        esac
    done
}

SETUP() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "        ${CYAN}Setup Google Gemini Assistant${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""

    echo -e "${CYAN}[1/6]${RESET} Checking device connection..."
    CHECK_DEVICE_CONNECTED || return
    echo -e "\n${GREEN}DEVICE DETECTED SUCCESSFULLY!${RESET}"

    echo -e "\n${CYAN}[2/6]${RESET} Checking Google App installation..."
    local PACKAGES
    PACKAGES=$(adb shell pm list packages | tr -d '\r')

    if ! echo "$PACKAGES" | grep -q "^package:com.google.android.googlequicksearchbox$"; then
        echo -e "\n${RED}[ERROR]${RESET} Google App not installed!"
        echo "Please install Google App first (com.google.android.googlequicksearchbox)."
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi
    echo -e "${GREEN}GOOGLE APP DETECTED!${RESET}"

    if ! echo "$PACKAGES" | grep -q "^package:com.google.android.apps.bard$"; then
        echo -e "${YELLOW}[TIP]${RESET} Google Gemini app (com.google.android.apps.bard) is not installed yet."
        echo "      Install it from Play Store and select Gemini as your Google Assistant."
    fi

    echo -e "\n${CYAN}[3/6]${RESET} Granting microphone permission..."
    local PERM_RES
    PERM_RES=$(adb shell pm grant com.google.android.googlequicksearchbox android.permission.RECORD_AUDIO 2>&1)
    if echo "$PERM_RES" | grep -q "SecurityException"; then
        echo -e "${YELLOW}[WARNING]${RESET} Unable to grant microphone permission automatically."
        echo "*Gemini may request microphone permission on first launch*"
    elif [ -n "$PERM_RES" ]; then
        echo -e "${YELLOW}[WARNING]${RESET} $PERM_RES"
    else
        echo -e "${GREEN}SUCCESS!${RESET}"
    fi

    echo -e "\n${CYAN}[4/6]${RESET} Configuring HyperOS Power Button & Default Assistant..."
    local CFG_RES
    CFG_RES=$(
        adb shell settings put system long_press_power_launch_xiaoai 0 2>&1
        adb shell settings put system long_press_power_key launch_google_search 2>&1
        adb shell settings put global power_button_long_press 0 2>&1
    )

    if echo "$CFG_RES" | grep -q "SecurityException"; then
        echo -e "\n${RED}[ERROR] Permission denied!${RESET}"
        echo "Please enable the following in Developer Options:"
        echo "- USB debugging"
        echo "- USB debugging (Security settings)"
        echo "- Install via USB"
        echo ""
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi

    if echo "$CFG_RES" | grep -q "Exception occurred"; then
        echo -e "\n${RED}[ERROR]${RESET} Failed to modify system settings:"
        echo "$CFG_RES"
        echo ""
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi

    adb shell cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox &>/dev/null
    adb shell settings put secure assistant com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService &>/dev/null
    adb shell settings put secure voice_interaction_service com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService &>/dev/null

    echo -e "${GREEN}CONFIGURED!${RESET}"

    echo -e "\n${CYAN}[5/6]${RESET} Verifying power button settings..."
    local POWER_KEY XIAOAI_FLAG GLOBAL_VAL
    POWER_KEY=$(adb shell settings get system long_press_power_key | tr -d '\r\n')
    XIAOAI_FLAG=$(adb shell settings get system long_press_power_launch_xiaoai | tr -d '\r\n')
    GLOBAL_VAL=$(adb shell settings get global power_button_long_press | tr -d '\r\n')

    echo "long_press_power_key           : $POWER_KEY"
    echo "long_press_power_launch_xiaoai : $XIAOAI_FLAG"
    echo "power_button_long_press        : $GLOBAL_VAL"

    if [ "$POWER_KEY" != "launch_google_search" ] || [ "$GLOBAL_VAL" != "0" ]; then
        echo -e "\n${RED}Verification failed!${RESET}"
        echo "Possible causes:"
        echo "- USB debugging (Security settings) is disabled"
        echo "- Your ROM restricted modifying system settings"
        echo ""
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi
    echo -e "${GREEN}VERIFIED!${RESET}"

    echo -e "\n${CYAN}[6/6]${RESET} Xiaomi Voice Assistant (Xiao AI) Option..."
    echo "Note: Keep Xiao AI installed if you want to use Option [4] Voice Wake Bridge"
    echo "      or Mi Home voice control. Keeping it will NOT override your Power Button."
    read -p "Do you still want to uninstall Xiaomi Voice Assistant? [y/N]: " RM_CHOICE
    RM_CHOICE=$(echo "$RM_CHOICE" | tr '[:upper:]' '[:lower:]')

    if [ "$RM_CHOICE" = "y" ] || [ "$RM_CHOICE" = "yes" ]; then
        local TEMP_RES
        TEMP_RES=$(adb shell pm uninstall -k --user 0 com.miui.voiceassist 2>&1)

        if echo "$TEMP_RES" | grep -q "Success"; then
            echo -e "${GREEN}UNINSTALLED!${RESET}"
        elif echo "$TEMP_RES" | grep -q "not installed for 0"; then
            echo -e "${CYAN}Xiaomi Voice Assistant is already removed.${RESET}"
        else
            echo -e "${YELLOW}[WARNING] Could not uninstall Xiao AI:${RESET} $TEMP_RES"
        fi
    else
        echo -e "${CYAN}Keeping Xiaomi Voice Assistant installed.${RESET}"
    fi

    COMPLETE
}

VOICE_BRIDGE_MENU() {
    while true; do
        clear
        echo -e "${YELLOW}============================================${RESET}"
        echo -e "     ${CYAN}Voice Wake Bridge (Xiao AI -> Gemini)${RESET}"
        echo -e "${YELLOW}============================================${RESET}"
        echo ""
        echo "Redirects Xiao AI's voice wake popup directly to Google Gemini"
        echo "using a lightweight companion Accessibility Service APK."
        echo ""
        echo "[1] Enable Voice Wake Bridge (Install APK & Activate)"
        echo "[2] Disable Voice Wake Bridge"
        echo "[0] Return to Main Menu"
        echo ""

        read -p "Select an option: " VB_OPT
        case "$VB_OPT" in
            1) ENABLE_VOICE_BRIDGE ; return ;;
            2) DISABLE_VOICE_BRIDGE ; return ;;
            0) return ;;
            *)
                echo -e "\nInvalid option!"
                read -n 1 -s -r -p "Press any key to continue..."
                ;;
        esac
    done
}

ENABLE_VOICE_BRIDGE() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "   ${CYAN}Enable Voice Wake Bridge (Xiao AI -> Gemini)${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""

    if [ ! -f "$BRIDGE_APK" ]; then
        echo -e "${RED}[ERROR]${RESET} Companion APK not found at:"
        echo "  $BRIDGE_APK"
        echo ""
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi

    echo -e "${CYAN}[1/5]${RESET} Checking device connection..."
    CHECK_DEVICE_CONNECTED || return

    if ! adb shell pm list packages | tr -d '\r' | grep -q "^package:com.google.android.googlequicksearchbox$"; then
        echo -e "\n${RED}[ERROR]${RESET} Google App not installed! Please install Google App first."
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi

    echo -e "\n${CYAN}[2/5]${RESET} Ensuring Xiao AI & Google Assistant Service are ready..."
    adb shell cmd package install-existing com.miui.voiceassist &>/dev/null
    adb shell pm grant com.google.android.googlequicksearchbox android.permission.RECORD_AUDIO &>/dev/null
    adb shell cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox &>/dev/null
    adb shell settings put secure assistant com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService &>/dev/null
    adb shell settings put secure voice_interaction_service com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService &>/dev/null
    echo -e "${GREEN}READY!${RESET}"

    echo -e "\n${CYAN}[3/5]${RESET} Installing Gemini Voice Bridge APK..."
    local INST_RES
    INST_RES=$(adb install -r "$BRIDGE_APK" 2>&1)
    if ! echo "$INST_RES" | grep -q "Success"; then
        echo -e "${RED}[ERROR] Failed to install APK:${RESET}"
        echo "$INST_RES"
        echo ""
        echo "Make sure 'Install via USB' is enabled in Developer Options."
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi
    echo -e "${GREEN}INSTALLED!${RESET}"

    echo -e "\n${CYAN}[4/5]${RESET} Activating Accessibility Service & battery whitelist..."
    # Wait for PackageManager & AccessibilityManagerService to index the newly installed service
    sleep 2
    adb shell appops set "$BRIDGE_PKG" ACCESS_RESTRICTED_SETTINGS allow &>/dev/null
    adb shell dumpsys deviceidle whitelist "+${BRIDGE_PKG}" &>/dev/null

    local ACC_ERR VERIFIED_ACC=""
    for ATTEMPT in 1 2 3; do
        local CURRENT_ACC NEW_ACC
        CURRENT_ACC=$(adb shell settings get secure enabled_accessibility_services | tr -d '\r\n')
        if [ -z "$CURRENT_ACC" ] || [ "$CURRENT_ACC" = "null" ]; then
            NEW_ACC="$BRIDGE_SVC"
        elif echo "$CURRENT_ACC" | tr ':' '\n' | grep -qE "^(${BRIDGE_SVC}|${BRIDGE_SVC_SHORT})$"; then
            NEW_ACC="$CURRENT_ACC"
        else
            NEW_ACC="${CURRENT_ACC}:${BRIDGE_SVC}"
        fi

        ACC_ERR=$(
            adb shell settings put secure enabled_accessibility_services "$NEW_ACC" 2>&1
            adb shell settings put secure accessibility_enabled 1 2>&1
        )

        if echo "$ACC_ERR" | grep -q "SecurityException"; then
            echo -e "\n${RED}[ERROR] Permission denied!${RESET}"
            echo "Please enable 'USB debugging (Security settings)' in Developer Options."
            read -n 1 -s -r -p "Press any key to return to menu..."
            return
        fi

        sleep 1
        VERIFIED_ACC=$(adb shell settings get secure enabled_accessibility_services | tr -d '\r\n')
        if echo "$VERIFIED_ACC" | grep -q "XiaoAiBridgeService"; then
            break
        fi
    done

    if ! echo "$VERIFIED_ACC" | grep -q "XiaoAiBridgeService"; then
        echo -e "\n${RED}[ERROR] AccessibilityManager rejected binding on first try.${RESET}"
        echo "Please run Enable Voice Wake Bridge once more or toggle 'Gemini Voice Wake Bridge' in Settings -> Accessibility."
        read -n 1 -s -r -p "Press any key to return to menu..."
        return
    fi
    echo -e "${GREEN}ACCESSIBILITY ENABLED & VERIFIED!${RESET}"

    echo -e "\n${CYAN}[5/5]${RESET} Configuring Bridge target to Google Gemini..."
    adb shell am broadcast -a com.phahoang.geminictshelper.SET_BRIDGE_MODE --es mode gemini -n com.phahoang.geminictshelper/.TriggerReceiver &>/dev/null
    echo -e "${GREEN}DONE!${RESET}"

    echo -e "\n${GREEN}============================================"
    echo -e "         [VOICE WAKE BRIDGE ACTIVE]         "
    echo -e "============================================${RESET}"
    echo "Tips:"
    echo "1. Open the Xiao AI app to enable Voice Wake (or set a custom wake word)."
    echo "   (Opening the Xiao AI Settings app directly will NOT be hijacked)."
    echo "2. Lock Gemini Bridge / enable Autostart in Security if HyperOS kills background apps."
    echo ""
    echo -e "${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

DISABLE_VOICE_BRIDGE() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "         ${CYAN}Disable Voice Wake Bridge${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""

    CHECK_DEVICE_CONNECTED || return

    echo -e "\n[*] Disabling XiaoAiBridgeService in Accessibility..."
    DISABLE_BRIDGE_SERVICE_HELPER

    read -p "Do you also want to uninstall the Bridge APK? [y/N]: " UN_OPT
    UN_OPT=$(echo "$UN_OPT" | tr '[:upper:]' '[:lower:]')
    if [ "$UN_OPT" = "y" ] || [ "$UN_OPT" = "yes" ]; then
        adb uninstall "$BRIDGE_PKG" &>/dev/null
        echo -e "${GREEN}Bridge APK uninstalled.${RESET}"
    fi

    echo -e "\n${GREEN}Voice Wake Bridge disabled! Xiao AI voice wake now opens Xiao AI normally.${RESET}"
    echo -e "\n${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

COMPLETE() {
    echo -e "\n${GREEN}============================================"
    echo -e "                 [ACTIVATED]               "
    echo -e "============================================${RESET}"
    echo ""
    echo -e "${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

RESTORE() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "        ${CYAN}Restore Xiaomi Voice Assistant${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""

    CHECK_DEVICE_CONNECTED || return

    echo -e "\n[*] Re-installing Xiaomi Voice Assistant (if removed)..."
    adb shell cmd package install-existing com.miui.voiceassist &> /dev/null

    echo "[*] Restoring Power Button shortcut to Xiao AI..."
    local RST_RES
    RST_RES=$(
        adb shell settings put system long_press_power_launch_xiaoai 1 2>&1
        adb shell settings put system long_press_power_key launch_voice_assistant 2>&1
        adb shell settings put global power_button_long_press 0 2>&1
    )

    if echo "$RST_RES" | grep -q "SecurityException"; then
        echo -e "\n${RED}[ERROR] Permission denied!${RESET}"
        echo "Please enable 'USB debugging (Security settings)' in Developer Options."
        echo -e "\n${YELLOW}Press any key to return to the menu.${RESET}"
        read -n 1 -s -r
        return
    fi

    echo "[*] Disabling Voice Wake Bridge (if active)..."
    DISABLE_BRIDGE_SERVICE_HELPER

    echo "[*] Restoring default assistant role to Xiao AI..."
    adb shell cmd role remove-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox &>/dev/null
    adb shell cmd role add-role-holder android.app.role.ASSISTANT com.miui.voiceassist &>/dev/null

    echo -e "\n${GREEN}Xiaomi Voice Assistant restored successfully!${RESET}"
    echo -e "\n${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

CHECK() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "            ${CYAN}Assistant Status Check${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""

    CHECK_DEVICE_CONNECTED || return
    echo ""

    local MODEL ANDROID HYPEROS POWER_KEY XIAOAI_FLAG GLOBAL_VAL ROLE_HOLDER XIAOAI_STATE ACC_SVCS BRIDGE_STATE
    MODEL=$(adb shell getprop ro.product.model | tr -d '\r\n')
    ANDROID=$(adb shell getprop ro.build.version.release | tr -d '\r\n')
    HYPEROS=$(adb shell getprop ro.miui.ui.version.name | tr -d '\r\n')

    echo -e "${RED}Device${RESET}  : $MODEL"
    echo -e "${GREEN}Android${RESET} : $ANDROID"
    echo -e "${BLUE}HyperOS${RESET} : $HYPEROS"
    echo ""

    POWER_KEY=$(adb shell settings get system long_press_power_key | tr -d '\r\n')
    XIAOAI_FLAG=$(adb shell settings get system long_press_power_launch_xiaoai | tr -d '\r\n')
    GLOBAL_VAL=$(adb shell settings get global power_button_long_press | tr -d '\r\n')
    ROLE_HOLDER=$(adb shell cmd role get-role-holders android.app.role.ASSISTANT 2>/dev/null | tr -d '\r\n')
    ACC_SVCS=$(adb shell settings get secure enabled_accessibility_services | tr -d '\r\n')

    if adb shell pm list packages --user 0 com.miui.voiceassist | tr -d '\r' | grep -q "^package:com.miui.voiceassist$"; then
        XIAOAI_STATE="Installed"
    else
        XIAOAI_STATE="Uninstalled (for user 0)"
    fi

    if echo "$ACC_SVCS" | grep -q "XiaoAiBridgeService"; then
        BRIDGE_STATE="${GREEN}Enabled (Xiao AI Voice -> Gemini)${RESET}"
    else
        BRIDGE_STATE="Disabled"
    fi

    echo -e "${YELLOW}long_press_power_key          :${RESET} $POWER_KEY"
    echo -e "${YELLOW}long_press_power_launch_xiaoai:${RESET} $XIAOAI_FLAG"
    echo -e "${YELLOW}power_button_long_press       :${RESET} $GLOBAL_VAL"
    echo -e "${YELLOW}Default Assistant Role        :${RESET} ${ROLE_HOLDER:-None}"
    echo -e "${YELLOW}Xiao AI Package               :${RESET} $XIAOAI_STATE"
    echo -e "${YELLOW}Voice Wake Bridge             :${RESET} $BRIDGE_STATE"
    echo ""

    if [ "$POWER_KEY" = "launch_google_search" ] && [ "$GLOBAL_VAL" = "0" ]; then
        echo -e "${GREEN}[ACTIVE]${RESET} Google Gemini Assistant is enabled on Power Button (Reboot-persistent)."
    elif [ "$GLOBAL_VAL" = "5" ]; then
        echo -e "${YELLOW}[LEGACY ACTIVE]${RESET} Enabled via legacy AOSP method (may reset on reboot)."
        echo "Run Option [1] to upgrade to the persistent HyperOS shortcut method."
    else
        echo -e "${RED}[INACTIVE]${RESET} Google Gemini Assistant is disabled on Power Button."
    fi

    echo -e "\n${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

ABOUT() {
    clear
    echo -e "${YELLOW}============================================${RESET}"
    echo -e "                   ${CYAN}About${RESET}"
    echo -e "${YELLOW}============================================${RESET}"
    echo ""
    echo -e "${CYAN}GGeS Tool${RESET} - ${BLUE}G${RED}o${YELLOW}o${BLUE}g${GREEN}l${RED}e${RESET} ${BLUE}Gemini${RESET} ${YELLOW}Setup Tool${RESET}"
    echo -e "Version : ${YELLOW}1.3.0${RESET}"
    echo -e "Author  : ${YELLOW}PhaPhePha & Vanphat111${RESET}"
    echo ""
    echo -e "${GREEN}GitHub:${RESET}"
    echo "https://github.com/PhaPhePha/Google-Gemini-Setup-Tool"
    echo ""
    echo -e "${YELLOW}Designed for Xiaomi China ROM / HyperOS devices.${RESET}"
    echo ""
    echo -e "${YELLOW}Press any key to return to the menu.${RESET}"
    read -n 1 -s -r
}

adb kill-server &>/dev/null
adb start-server &>/dev/null

MENU
