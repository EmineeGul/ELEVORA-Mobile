@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set /a count=0
for /f "tokens=1,2" %%A in ('adb devices') do (
    if "%%B"=="device" (
        set /a count+=1
        set "serial[!count!]=%%A"
        echo !count!. %%A
    )
)
if !count! equ 0 (
    echo No authorized Android device. Check USB debugging or start an emulator.
    exit /b 1
)
set "choice=1"
if !count! gtr 1 (
    set "choice="
    set /p "choice=Android device number: "
)
set "device="
for /l %%N in (1,1,!count!) do if "!choice!"=="%%N" set "device=!serial[%%N]!"
if not defined device exit /b 1
set "host=10.0.2.2"
if /i not "!device:~0,9!"=="emulator-" (
    adb -s "!device!" reverse tcp:8082 tcp:8082 || exit /b 1
    set "host=127.0.0.1"
)
flutter run -d "!device!" --dart-define=MOBILE_API_BASE_URL=http://!host!:8082
