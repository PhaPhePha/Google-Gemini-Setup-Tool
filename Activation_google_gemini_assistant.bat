@echo off
chcp 65001 >nul
title Google Gemini Setup Tool v1.3.0
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "TEMP_FILE=%TEMP%\gges_adb_temp.txt"
set "BRIDGE_APK=%~dp0apk\gemini_voice_bridge.apk"
set "BRIDGE_PKG=com.phahoang.geminictshelper"
set "BRIDGE_SVC=com.phahoang.geminictshelper/com.phahoang.geminictshelper.XiaoAiBridgeService"
set "BRIDGE_SVC_SHORT=com.phahoang.geminictshelper/.XiaoAiBridgeService"

where adb >nul 2>&1
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m ADB not found!
    echo.
    echo Please place adb.exe in this folder
    echo or add ADB to PATH.
    echo.
    pause
    exit
)



:MENU
cls
echo    %ESC%[92mActive%ESC%[0m %ESC%[94m____ _____ __  __ ___ _   _ ___
echo          / ___^| ____^|  \/  ^|_ _^| \ ^| ^|_ _^|
echo         ^| ^|  _^|  _^| ^| ^|\/^| ^|^| ^|^|  \^| ^|^| ^|
echo         ^| ^|_^| ^| ^|___^| ^|  ^| ^|^| ^|^| ^|\  ^|^| ^|
echo          \____^|_____^|_^|  ^|_^|___^|_^| \_^|___^|%ESC%[0m v1.3.0
echo.
echo %ESC%[96m##################################################%ESC%[0m
echo %ESC%[96m#%ESC%[0m            %ESC%[94mG%ESC%[0m%ESC%[91mo%ESC%[0m%ESC%[93mo%ESC%[0m%ESC%[94mg%ESC%[0m%ESC%[92ml%ESC%[0m%ESC%[91me%ESC%[0m %ESC%[94mGemini%ESC%[0m %ESC%[93mSetup Tool%ESC%[0m            %ESC%[96m#%ESC%[0m
echo %ESC%[96m#%ESC%[0m         %ESC%[93mfor Xiaomi China ROM Devices%ESC%[0m           %ESC%[96m#%ESC%[0m
echo %ESC%[96m#%ESC%[0m          %ESC%[93mby PhaPhePha ^& Vanphat111%ESC%[0m             %ESC%[96m#%ESC%[0m
echo %ESC%[96m##################################################%ESC%[0m
echo.
echo [1] Setup Google Gemini Assistant (via Power Button)
echo [2] Restore Xiaomi Voice Assistant (Xiao AI)
echo [3] Check Assistant Status
echo [4] Setup Voice Wake Bridge (Xiao AI -^> Gemini)
echo [5] About
echo [0] Exit
echo.

choice /c 123450 /n /m "Select an option: "

if errorlevel 6 exit
if errorlevel 5 goto ABOUT
if errorlevel 4 goto VOICE_BRIDGE_MENU
if errorlevel 3 goto CHECK
if errorlevel 2 goto RESTORE
if errorlevel 1 goto SETUP

echo.
echo Invalid option!
pause
goto MENU



:SETUP
cls
echo %ESC%[93m============================================%ESC%[0m
echo        %ESC%[96mSetup Google Gemini Assistant%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.

echo %ESC%[96m[1/6]%ESC%[0m Device Check
adb devices

adb devices | findstr "unauthorized" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Device unauthorized!
    echo.
    echo Please unlock your phone and allow USB debugging.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

adb devices | findstr /R /C:".*device$" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m No device detected!
    echo.
    echo Please:
    echo - Connect your phone via USB
    echo - Enable USB Debugging
    echo - Allow the RSA fingerprint prompt
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo.
echo %ESC%[92mDEVICE DETECTED SUCCESSFULLY!%ESC%[0m

echo.
echo %ESC%[96m[2/6]%ESC%[0m Google App Check
adb shell pm list packages | findstr /C:"package:com.google.android.googlequicksearchbox" >nul
if errorlevel 1 (
    echo %ESC%[91m[ERROR]%ESC%[0m Google App not installed!
    echo.
    echo Please install Google App first.
    echo Package: com.google.android.googlequicksearchbox
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)
echo %ESC%[92mGOOGLE APP DETECTED!%ESC%[0m

adb shell pm list packages | findstr /C:"package:com.google.android.apps.bard" >nul
if errorlevel 1 (
    echo %ESC%[93m[TIP]%ESC%[0m Google Gemini app ^(com.google.android.apps.bard^) is not installed yet.
    echo       Install it from Play Store and select Gemini as your Google Assistant.
)

echo.
echo %ESC%[96m[3/6]%ESC%[0m Permission Setup
adb shell pm grant com.google.android.googlequicksearchbox android.permission.RECORD_AUDIO > "%TEMP_FILE%" 2>&1

findstr /C:"SecurityException" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[93m[WARNING]%ESC%[0m Unable to grant microphone permission automatically.
    echo *Gemini may request microphone permission on first launch*
    del /q "%TEMP_FILE%" >nul 2>&1
    goto STEP4
)

findstr /C:"Unknown package" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo %ESC%[91m[ERROR]%ESC%[0m Google App not found!
    del /q "%TEMP_FILE%" >nul 2>&1
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

del /q "%TEMP_FILE%" >nul 2>&1
echo %ESC%[92mSUCCESS!%ESC%[0m

:STEP4
echo.
echo %ESC%[96m[4/6]%ESC%[0m HyperOS Power Button ^& Default Assistant Configuration
(
    adb shell settings put system long_press_power_launch_xiaoai 0
    adb shell settings put system long_press_power_key launch_google_search
    adb shell settings put global power_button_long_press 0
) > "%TEMP_FILE%" 2>&1

findstr /C:"SecurityException" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR] Permission denied!%ESC%[0m
    echo Please enable in Developer Options:
    echo - USB debugging
    echo - USB debugging ^(Security settings^)
    echo - Install via USB
    echo.
    del /q "%TEMP_FILE%" >nul 2>&1
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

findstr /C:"Exception occurred" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Failed to modify system settings.
    echo.
    type "%TEMP_FILE%"
    del /q "%TEMP_FILE%" >nul 2>&1
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

del /q "%TEMP_FILE%" >nul 2>&1

adb shell cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox >nul 2>&1
adb shell settings put secure assistant com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService >nul 2>&1
adb shell settings put secure voice_interaction_service com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService >nul 2>&1

echo %ESC%[92mCONFIGURED!%ESC%[0m

echo.
echo %ESC%[96m[5/6]%ESC%[0m Configuration Verification
set "POWER_KEY="
set "XIAOAI_FLAG="
set "GLOBAL_VAL="
for /f %%i in ('adb shell settings get system long_press_power_key') do set "POWER_KEY=%%i"
for /f %%i in ('adb shell settings get system long_press_power_launch_xiaoai') do set "XIAOAI_FLAG=%%i"
for /f %%i in ('adb shell settings get global power_button_long_press') do set "GLOBAL_VAL=%%i"

echo long_press_power_key           : %POWER_KEY%
echo long_press_power_launch_xiaoai : %XIAOAI_FLAG%
echo power_button_long_press        : %GLOBAL_VAL%

if not "%POWER_KEY%"=="launch_google_search" goto VERIFY_FAIL
if not "%GLOBAL_VAL%"=="0" goto VERIFY_FAIL
goto VERIFY_OK

:VERIFY_FAIL
echo.
echo %ESC%[91mVerification failed!%ESC%[0m
echo.
echo Possible causes:
echo - USB debugging ^(Security settings^) is disabled
echo - Your ROM does not allow changing this setting
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU

:VERIFY_OK
echo %ESC%[92mVERIFIED!%ESC%[0m

echo.
echo %ESC%[96m[6/6]%ESC%[0m Xiaomi Voice Assistant ^(Xiao AI^) Option
echo Note: Keep Xiao AI installed if you want to use Option [4] Voice Wake Bridge
echo       or Mi Home voice control. Keeping it will NOT override your Power Button.
echo.
choice /c YN /n /m "Do you still want to uninstall Xiaomi Voice Assistant? [Y/N]: "
if errorlevel 2 goto KEEP_XIAOAI
if errorlevel 1 goto REMOVE_XIAOAI

:REMOVE_XIAOAI
adb shell pm uninstall -k --user 0 com.miui.voiceassist > "%TEMP_FILE%" 2>&1

findstr /C:"Success" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo %ESC%[92mUNINSTALLED!%ESC%[0m
    del /q "%TEMP_FILE%" >nul 2>&1
    goto COMPLETE
)

findstr /C:"not installed for 0" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    echo %ESC%[96mXiaomi Voice Assistant is already removed.%ESC%[0m
    del /q "%TEMP_FILE%" >nul 2>&1
    goto COMPLETE
)

echo %ESC%[93m[WARNING] Could not uninstall Xiao AI:%ESC%[0m
type "%TEMP_FILE%"
del /q "%TEMP_FILE%" >nul 2>&1
goto COMPLETE

:KEEP_XIAOAI
echo %ESC%[96mKeeping Xiaomi Voice Assistant installed.%ESC%[0m

:COMPLETE
echo.
echo %ESC%[92m============================================
echo                 [ACTIVATED]               
echo ============================================%ESC%[0m
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU



:VOICE_BRIDGE_MENU
cls
echo %ESC%[93m============================================%ESC%[0m
echo     %ESC%[96mVoice Wake Bridge ^(Xiao AI -^> Gemini^)%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.
echo Redirects Xiao AI's voice wake popup directly to Google Gemini
echo using a lightweight companion Accessibility Service APK.
echo.
echo [1] Enable Voice Wake Bridge ^(Install APK ^& Activate^)
echo [2] Disable Voice Wake Bridge
echo [0] Return to Main Menu
echo.

choice /c 120 /n /m "Select an option: "
if errorlevel 3 goto MENU
if errorlevel 2 goto DISABLE_VOICE_BRIDGE
if errorlevel 1 goto ENABLE_VOICE_BRIDGE
goto VOICE_BRIDGE_MENU

:ENABLE_VOICE_BRIDGE
cls
echo %ESC%[93m============================================%ESC%[0m
echo   %ESC%[96mEnable Voice Wake Bridge ^(Xiao AI -^> Gemini^)%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.

if not exist "%BRIDGE_APK%" (
    echo %ESC%[91m[ERROR]%ESC%[0m Companion APK not found at:
    echo   %BRIDGE_APK%
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo %ESC%[96m[1/5]%ESC%[0m Checking device connection...
adb devices

adb devices | findstr "unauthorized" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Device unauthorized!
    echo Please unlock your phone and allow USB debugging.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

adb devices | findstr /R /C:".*device$" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m No device detected!
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

adb shell pm list packages | findstr /C:"package:com.google.android.googlequicksearchbox" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Google App not installed! Please install Google App first.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo.
echo %ESC%[96m[2/5]%ESC%[0m Ensuring Xiao AI ^& Google Assistant Service are ready...
adb shell cmd package install-existing com.miui.voiceassist >nul 2>&1
adb shell pm grant com.google.android.googlequicksearchbox android.permission.RECORD_AUDIO >nul 2>&1
adb shell cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox >nul 2>&1
adb shell settings put secure assistant com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService >nul 2>&1
adb shell settings put secure voice_interaction_service com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService >nul 2>&1
echo %ESC%[92mREADY!%ESC%[0m

echo.
echo %ESC%[96m[3/5]%ESC%[0m Installing Gemini Voice Bridge APK...
adb install -r "%BRIDGE_APK%" > "%TEMP_FILE%" 2>&1
findstr /C:"Success" "%TEMP_FILE%" >nul
if errorlevel 1 (
    echo %ESC%[91m[ERROR] Failed to install APK:%ESC%[0m
    type "%TEMP_FILE%"
    del /q "%TEMP_FILE%" >nul 2>&1
    echo.
    echo Make sure "Install via USB" is enabled in Developer Options.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)
del /q "%TEMP_FILE%" >nul 2>&1
echo %ESC%[92mINSTALLED!%ESC%[0m

echo.
echo %ESC%[96m[4/5]%ESC%[0m Activating Accessibility Service ^& battery whitelist...
REM Wait for PackageManager and AccessibilityManagerService to index the newly installed APK
timeout /t 2 /nobreak >nul
adb shell appops set %BRIDGE_PKG% ACCESS_RESTRICTED_SETTINGS allow >nul 2>&1
adb shell dumpsys deviceidle whitelist +%BRIDGE_PKG% >nul 2>&1

set "ACC_ATTEMPT=0"
:RETRY_ACC_BIND
set /a ACC_ATTEMPT+=1
adb shell "SVC='%BRIDGE_SVC%'; CUR=$(settings get secure enabled_accessibility_services); if [ -z \"$CUR\" ] || [ \"$CUR\" = \"null\" ]; then NEW=\"$SVC\"; elif echo \"$CUR\" | grep -q 'XiaoAiBridgeService'; then NEW=\"$CUR\"; else NEW=\"$CUR:$SVC\"; fi; settings put secure enabled_accessibility_services \"$NEW\"; settings put secure accessibility_enabled 1" > "%TEMP_FILE%" 2>&1

findstr /C:"SecurityException" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    del /q "%TEMP_FILE%" >nul 2>&1
    echo.
    echo %ESC%[91m[ERROR] Permission denied!%ESC%[0m
    echo Please enable USB debugging ^(Security settings^) in Developer Options.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)
del /q "%TEMP_FILE%" >nul 2>&1

timeout /t 1 /nobreak >nul
adb shell settings get secure enabled_accessibility_services | findstr /C:"XiaoAiBridgeService" >nul
if errorlevel 1 (
    if %ACC_ATTEMPT% LSS 3 goto RETRY_ACC_BIND
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Accessibility service did not stay bound.
    echo Please toggle "Gemini Voice Wake Bridge" manually in Settings -^> Accessibility -^> Downloaded apps.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)
echo %ESC%[92mACCESSIBILITY ENABLED ^& VERIFIED!%ESC%[0m

echo.
echo %ESC%[96m[5/5]%ESC%[0m Configuring Bridge target to Google Gemini...
adb shell am broadcast -a com.phahoang.geminictshelper.SET_BRIDGE_MODE --es mode gemini -n com.phahoang.geminictshelper/.TriggerReceiver >nul 2>&1
echo %ESC%[92mDONE!%ESC%[0m

echo.
echo %ESC%[92m============================================
echo         [VOICE WAKE BRIDGE ACTIVE]         
echo ============================================%ESC%[0m
echo Tips:
echo 1. Open the Xiao AI app to enable Voice Wake ^(or set a custom wake word^).
echo    ^(Opening the Xiao AI Settings app directly will NOT be hijacked^).
echo 2. Lock Gemini Bridge / enable Autostart in Security if HyperOS kills background apps.
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU

:DISABLE_VOICE_BRIDGE
cls
echo %ESC%[93m============================================%ESC%[0m
echo          %ESC%[96mDisable Voice Wake Bridge%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.

adb devices
adb devices | findstr /R /C:".*device$" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m No device detected!
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo.
echo [*] Disabling XiaoAiBridgeService in Accessibility...
call :REMOVE_BRIDGE_FROM_ACCESSIBILITY

echo.
choice /c YN /n /m "Do you also want to uninstall the Bridge APK? [Y/N]: "
if errorlevel 2 goto SKIP_UNINSTALL_BRIDGE
if errorlevel 1 (
    adb uninstall %BRIDGE_PKG% >nul 2>&1
    echo %ESC%[92mBridge APK uninstalled.%ESC%[0m
)
:SKIP_UNINSTALL_BRIDGE

echo.
echo %ESC%[92mVoice Wake Bridge disabled! Xiao AI voice wake now opens Xiao AI normally.%ESC%[0m
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU

:REMOVE_BRIDGE_FROM_ACCESSIBILITY
adb shell "CUR=$(settings get secure enabled_accessibility_services); if [ -n \"$CUR\" ] && [ \"$CUR\" != \"null\" ]; then NEW=$(echo \"$CUR\" | tr ':' '\n' | grep -v '^com.phahoang.geminictshelper/' | tr '\n' ':' | sed 's/:$//'); if [ -z \"$NEW\" ]; then settings delete secure enabled_accessibility_services; else settings put secure enabled_accessibility_services \"$NEW\"; fi; fi" >nul 2>&1
exit /b 0



:RESTORE
cls
echo %ESC%[93m============================================%ESC%[0m
echo        %ESC%[96mRestore Xiaomi Voice Assistant%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.

echo Checking device...
echo.
adb devices

adb devices | findstr "unauthorized" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Device unauthorized!
    echo Please unlock your phone and allow USB debugging.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

adb devices | findstr /R /C:".*device$" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m No device detected!
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo.
echo [*] Re-installing Xiaomi Voice Assistant ^(if removed^)...
adb shell cmd package install-existing com.miui.voiceassist >nul 2>&1

echo [*] Restoring Power Button shortcut to Xiao AI...
(
    adb shell settings put system long_press_power_launch_xiaoai 1
    adb shell settings put system long_press_power_key launch_voice_assistant
    adb shell settings put global power_button_long_press 0
) > "%TEMP_FILE%" 2>&1

findstr /C:"SecurityException" "%TEMP_FILE%" >nul
if not errorlevel 1 (
    del /q "%TEMP_FILE%" >nul 2>&1
    echo.
    echo %ESC%[91m[ERROR] Permission denied!%ESC%[0m
    echo Please enable USB debugging ^(Security settings^) in Developer Options.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)
del /q "%TEMP_FILE%" >nul 2>&1

echo [*] Disabling Voice Wake Bridge ^(if active^)...
call :REMOVE_BRIDGE_FROM_ACCESSIBILITY

echo [*] Restoring default assistant role to Xiao AI...
adb shell cmd role remove-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox >nul 2>&1
adb shell cmd role add-role-holder android.app.role.ASSISTANT com.miui.voiceassist >nul 2>&1

echo.
echo %ESC%[92mXiaomi Voice Assistant restored successfully!%ESC%[0m
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU



:CHECK
cls
echo %ESC%[93m============================================%ESC%[0m
echo            %ESC%[96mAssistant Status Check%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.

echo Checking device...
echo.
adb devices

adb devices | findstr "unauthorized" >nul
if not errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m Device unauthorized!
    echo Please unlock your phone and allow USB debugging.
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

adb devices | findstr /R /C:".*device$" >nul
if errorlevel 1 (
    echo.
    echo %ESC%[91m[ERROR]%ESC%[0m No device detected!
    echo.
    echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
    pause >nul
    goto MENU
)

echo.
set "MODEL="
set "ANDROID="
set "HYPEROS="
for /f "delims=" %%i in ('adb shell getprop ro.product.model') do set "MODEL=%%i"
for /f "delims=" %%i in ('adb shell getprop ro.build.version.release') do set "ANDROID=%%i"
for /f "delims=" %%i in ('adb shell getprop ro.miui.ui.version.name') do set "HYPEROS=%%i"

echo %ESC%[91mDevice%ESC%[0m  : %MODEL%
echo %ESC%[92mAndroid%ESC%[0m : %ANDROID%
echo %ESC%[94mHyperOS%ESC%[0m : %HYPEROS%
echo.

set "POWER_KEY="
set "XIAOAI_FLAG="
set "GLOBAL_VAL="
set "ROLE_HOLDER=None"
for /f %%i in ('adb shell settings get system long_press_power_key') do set "POWER_KEY=%%i"
for /f %%i in ('adb shell settings get system long_press_power_launch_xiaoai') do set "XIAOAI_FLAG=%%i"
for /f %%i in ('adb shell settings get global power_button_long_press') do set "GLOBAL_VAL=%%i"
for /f %%i in ('adb shell cmd role get-role-holders android.app.role.ASSISTANT 2^>nul') do set "ROLE_HOLDER=%%i"

set "XIAOAI_STATE=Uninstalled (for user 0)"
adb shell pm list packages --user 0 com.miui.voiceassist | findstr /C:"package:com.miui.voiceassist" >nul
if not errorlevel 1 set "XIAOAI_STATE=Installed"

set "BRIDGE_STATE=Disabled"
adb shell settings get secure enabled_accessibility_services | findstr /C:"XiaoAiBridgeService" >nul
if not errorlevel 1 set "BRIDGE_STATE=%ESC%[92mEnabled (Xiao AI Voice to Gemini)%ESC%[0m"

echo %ESC%[93mlong_press_power_key          :%ESC%[0m %POWER_KEY%
echo %ESC%[93mlong_press_power_launch_xiaoai:%ESC%[0m %XIAOAI_FLAG%
echo %ESC%[93mpower_button_long_press       :%ESC%[0m %GLOBAL_VAL%
echo %ESC%[93mDefault Assistant Role        :%ESC%[0m %ROLE_HOLDER%
echo %ESC%[93mXiao AI Package               :%ESC%[0m %XIAOAI_STATE%
echo %ESC%[93mVoice Wake Bridge             :%ESC%[0m %BRIDGE_STATE%
echo.

if "%POWER_KEY%"=="launch_google_search" if "%GLOBAL_VAL%"=="0" (
    echo %ESC%[92m[ACTIVE]%ESC%[0m Google Gemini Assistant is enabled on Power Button ^(Reboot-persistent^).
    goto CHECK_DONE
)

if "%GLOBAL_VAL%"=="5" (
    echo %ESC%[93m[LEGACY ACTIVE]%ESC%[0m Enabled via legacy AOSP method ^(may reset on reboot^).
    echo Run Option [1] to upgrade to the persistent HyperOS shortcut method.
    goto CHECK_DONE
)

echo %ESC%[91m[INACTIVE]%ESC%[0m Google Gemini Assistant is disabled on Power Button.

:CHECK_DONE
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU



:ABOUT
cls
echo %ESC%[93m============================================%ESC%[0m
echo                    %ESC%[96mAbout%ESC%[0m
echo %ESC%[93m============================================%ESC%[0m
echo.
echo %ESC%[96mGGeS Tool%ESC%[0m - %ESC%[94mG%ESC%[0m%ESC%[91mo%ESC%[0m%ESC%[93mo%ESC%[0m%ESC%[94mg%ESC%[0m%ESC%[92ml%ESC%[0m%ESC%[91me%ESC%[0m %ESC%[94mGemini%ESC%[0m %ESC%[93mSetup Tool%ESC%[0m 
echo Version : %ESC%[93m1.3.0%ESC%[0m
echo Author  : %ESC%[93mPhaPhePha ^& Vanphat111%ESC%[0m
echo.
echo %ESC%[92mGitHub:%ESC%[0m
echo https://github.com/PhaPhePha/Google-Gemini-Setup-Tool
echo.
echo %ESC%[93mDesigned for Xiaomi China ROM / HyperOS devices.%ESC%[0m
echo.
echo %ESC%[93mPress any key to return to the menu.%ESC%[0m
pause >nul
goto MENU
