@echo off
chcp 1252 >nul

echo Detecting Android physical device...

set DEVICE_ID=

for /f "tokens=1,2,3,4,5 delims= " %%a in ('flutter devices ^| findstr /i "android-arm64"') do (
    set DEVICE_ID=%%d
)

if "%DEVICE_ID%"=="" (
    echo No Android device detected!
    echo Make sure your phone is connected and USB debugging is enabled.
    pause
    exit /b
)

echo Device detected: %DEVICE_ID%
flutter run -d %DEVICE_ID%

pause
