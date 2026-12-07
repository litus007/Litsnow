@echo off
rem Builds and debug-signs the personal Litsnow APK without Gradle.
rem Override JAVA_HOME and ANDROID_SDK_ROOT if the SDK lives somewhere else;
rem the defaults reuse the toolchain downloaded under .work\android-tools.
setlocal
if not defined JAVA_HOME set "JAVA_HOME=%~dp0..\.work\android-tools\jdk-17.0.21.1+2"
if not defined ANDROID_SDK_ROOT if defined ANDROID_HOME set "ANDROID_SDK_ROOT=%ANDROID_HOME%"
if not defined ANDROID_SDK_ROOT set "ANDROID_SDK_ROOT=%~dp0..\.work\android-tools\sdk"
set "BT=%ANDROID_SDK_ROOT%\build-tools\34.0.0"
set "PLATFORM=%ANDROID_SDK_ROOT%\platforms\android-34\android.jar"
set "PATH=%JAVA_HOME%\bin;%PATH%"
cd /d "%~dp0"

if not exist "%PLATFORM%" (
  echo MISSING_SDK: %PLATFORM%
  exit /b 1
)

if exist build rmdir /s /q build
mkdir build\res build\classes build\gen build\dex

echo [1/6] aapt2 compile
"%BT%\aapt2.exe" compile --dir res -o build\res\compiled.zip || exit /b 1

echo [2/6] aapt2 link
"%BT%\aapt2.exe" link -o build\app-unsigned.apk -I "%PLATFORM%" --manifest AndroidManifest.xml --java build\gen --min-sdk-version 24 --target-sdk-version 34 build\res\compiled.zip || exit /b 1

echo [3/6] javac
javac -source 8 -target 8 -nowarn -bootclasspath "%PLATFORM%" -d build\classes java\cat\litsnow\web\MainActivity.java build\gen\cat\litsnow\web\R.java || exit /b 1

echo [4/6] d8
"%JAVA_HOME%\bin\jar.exe" --create --file build\classes.jar -C build\classes . || exit /b 1
call "%BT%\d8.bat" --lib "%PLATFORM%" --min-api 24 --output build\dex build\classes.jar || exit /b 1

echo [5/6] package + align
"%JAVA_HOME%\bin\jar.exe" --update --file build\app-unsigned.apk -C build\dex classes.dex || exit /b 1
"%BT%\zipalign.exe" -f -p 4 build\app-unsigned.apk build\app-aligned.apk || exit /b 1

echo [6/6] sign
if not exist litsnow-debug.keystore (
  "%JAVA_HOME%\bin\keytool.exe" -genkeypair -v -keystore litsnow-debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Litsnow, OU=Personal, O=Litsnow, C=ES" >nul || exit /b 1
)
"%BT%\apksigner.bat" sign --ks litsnow-debug.keystore --ks-pass pass:android --key-pass pass:android --out Litsnow-web.apk build\app-aligned.apk || exit /b 1
"%BT%\apksigner.bat" verify --print-certs Litsnow-web.apk || exit /b 1

echo APK_OK %~dp0Litsnow-web.apk
