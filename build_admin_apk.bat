@echo off
setlocal
cd /d "%~dp0"
flutter clean
if errorlevel 1 exit /b 1
flutter pub get
if errorlevel 1 exit /b 1
flutter build apk --release --flavor admin -t lib/main_admin.dart
if errorlevel 1 exit /b 1
echo.
echo Admin APK created under build\app\outputs\flutter-apk\
pause
