@echo off
rem ==========================================================
rem  Empaquetado de GymFit Manager (Tema 11 - Distribucion)
rem  JAR -> firma -> JRE -> EXE (Launch4j) -> instalador (Inno Setup)
rem  La contrasena del keystore NO se escribe aqui: se lee de la variable de
rem  entorno GYMFIT_PASS (guardada fuera del repositorio, en C:\claves).
if "%GYMFIT_PASS%"=="" if exist C:\claves\contrasena.txt set /p GYMFIT_PASS=<C:\claves\contrasena.txt
if "%GYMFIT_PASS%"=="" set /p GYMFIT_PASS=Contrasena del keystore: 
rem ==========================================================
cd /d "%~dp0.."

set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot"
set "PATH=%JAVA_HOME%\bin;%PATH%"
set "MVN=C:\Program Files\JetBrains\IntelliJ IDEA 2026.3\plugins\maven\lib\maven3\bin\mvn.cmd"
if not exist "%MVN%" for /d %%D in ("C:\Program Files\JetBrains\*") do if exist "%%D\plugins\maven\lib\maven3\bin\mvn.cmd" set "MVN=%%D\plugins\maven\lib\maven3\bin\mvn.cmd"
if not exist "%MVN%" for /r "%USERPROFILE%\.m2\wrapper" %%F in (mvn.cmd) do if exist "%%F" set "MVN=%%F"
if not exist "%MVN%" set "MVN=mvn"
set "LAUNCH4J=%USERPROFILE%\Downloads\launch4j\launch4jc.exe"
set "ISCC=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"

echo === 1. Generar el JAR con Maven ===
call "%MVN%" -q clean package
if errorlevel 1 goto error

echo === 2. Copiar el JAR y las librerias a distribucion ===
copy /Y target\gymfit-manager.jar distribucion\
xcopy /E /I /Y target\lib distribucion\lib

echo === 3. Crear el keystore (solo la primera vez) ===
if not exist C:\claves mkdir C:\claves
if not exist C:\claves\gymfit.jks keytool -genkeypair -keyalg DSA -keysize 2048 -validity 365 -alias gymfit -keystore C:\claves\gymfit.jks -dname "CN=Sergio Mitchell Bocero, OU=2 DAM, O=MEDAC, C=ES" -storepass:env GYMFIT_PASS -keypass:env GYMFIT_PASS

echo === 4. Firmar el JAR y verificar la firma ===
jarsigner -keystore C:\claves\gymfit.jks -storepass:env GYMFIT_PASS distribucion\gymfit-manager.jar gymfit
if errorlevel 1 goto error
jarsigner -verify -verbose -certs distribucion\gymfit-manager.jar > distribucion\verificacion-firma.txt
jarsigner -verify distribucion\gymfit-manager.jar

echo === 5. Crear el JRE que va dentro del instalador (solo la primera vez) ===
if not exist distribucion\jre jlink --add-modules java.base,java.desktop,java.logging,java.xml,java.scripting,jdk.unsupported --strip-debug --no-header-files --no-man-pages --output distribucion\jre

echo === 6. Crear GymFitManager.exe con Launch4j ===
"%LAUNCH4J%" distribucion\launch4j-gymfit.xml
if errorlevel 1 goto error

echo === 7. Compilar el instalador con Inno Setup ===
"%ISCC%" distribucion\gymfit-instalador.iss
if errorlevel 1 goto error

echo.
echo === LISTO: distribucion\salida\GymFitManager-Setup-1.0.exe ===
if not "%~1"=="sinpausa" pause
exit /b 0

:error
echo.
echo *** Ha fallado el paso anterior. Revisa el mensaje de arriba. ***
if not "%~1"=="sinpausa" pause
exit /b 1
