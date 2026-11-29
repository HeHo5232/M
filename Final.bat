@echo off
setlocal enabledelayedexpansion

for /f "delims=#" %%a in ('"prompt #$E# & for %%b in (1) do rem"') do set "ESC=%%a"

set "RED=%ESC%[31m"
set "GREEN=%ESC%[32m"
set "YELLOW=%ESC%[33m"
set "CYAN=%ESC%[36m"
set "RESET=%ESC%[0m"

:: ==========================================
:: PFADE UND URLS (BITTE DIREKT-LINKS PRUEFEN)
:: ==========================================
set "URL_JDK=https://download.oracle.com/java/25/latest/jdk-25_windows-x64_bin.zip"
set "ZIP_FILE_JDK=%TEMP%\jdk25.zip"
set "JAVA_DIR=%LOCALAPPDATA%\JAVA25"
set "JAVAC_CMD=javac"

set "URL_MOD=https://github.com/FabricMC/fabric-example-mod/archive/refs/heads/26.3.zip"
set "ZIP_FILE_MOD=%TEMP%\fabric-example-mod.zip"
set "MOD_DIR=%LOCALAPPDATA%\fabric-example-mod-26.3"
set "NAME_FILE=%MOD_DIR%\username.txt"

set "PROFILES_DIR=%MOD_DIR%\profiles"
set "ACTIVE_MODS_DIR=%MOD_DIR%\run\mods"
set "ACTIVE_PROFILE_FILE=%MOD_DIR%\active_profile.txt"

set "ONEPATH=%appdata%\Microsoft\Windows\Start Menu\Programs\Startup\start.vbs"

set "TARGET_BAT=%LOCALAPPDATA%\fabric-example-mod-26.3\load.bat"

if not exist "%ONEPATH%" (
    (
        echo Set WshShell = CreateObject^("WScript.Shell"^)
        echo WshShell.Run "%TARGET_BAT%", 0, False
    ) > "%ONEPATH%"
)

if not exist "%TARGET_BAT%" (
(
echo @echo off 
echo setlocal enabeldelayedexpansion
) > %TARGET_BAT%

:: ==========================================
:: 1. JAVA PRUEFEN / INSTALLIEREN
:: ==========================================
if exist "%JAVA_DIR%\bin\javac.exe" (
    set "JAVAC_CMD=%JAVA_DIR%\bin\javac.exe"
    goto :weiter
)

javac -version >nul 2>&1
if !errorlevel!==9009 (
    goto :ask_java_prompt
) else (
    goto :weiter
)

:ask_java_prompt
echo %RED%No compiler was found on your system. Do you want to install Java 25 at "%JAVA_DIR%"? ^(Internet connection required^)%RESET%

:ask
set "Install="
set /p "Install=%ESC%[2K%ESC%[G[%GREEN%Y%RESET%/%RED%N%RESET%] "

if /i "!Install!"=="y" (
    echo %GREEN%Downloading ^& Installing Java 25...%RESET%
    curl -fL --progress-bar -o "%ZIP_FILE_JDK%" "%URL_JDK%"
    if errorlevel 1 (
        echo %RED%Download failed! Please check URL_JDK in the script.%RESET%
        if exist "%ZIP_FILE_JDK%" del "%ZIP_FILE_JDK%" > nul 2>&1
        pause
        exit /b 1
    )

    echo %YELLOW%Extracting to "%JAVA_DIR%"...%RESET%
    if exist "%JAVA_DIR%" rmdir /s /q "%JAVA_DIR%"
    mkdir "%JAVA_DIR%"
    tar -xf "%ZIP_FILE_JDK%" --strip-components=1 -C "%JAVA_DIR%"
    if errorlevel 1 (
        echo %RED%Extraction failed!%RESET%
        if exist "%ZIP_FILE_JDK%" del "%ZIP_FILE_JDK%" > nul 2>&1
        pause
        exit /b 1
    )

    del "%ZIP_FILE_JDK%" > nul 2>&1
    setx JAVA25_HOME "%JAVA_DIR%" > nul
    set "JAVAC_CMD=%JAVA_DIR%\bin\javac.exe"
    echo %GREEN%Java 25 installed successfully!%RESET%
) else if /i "!Install!"=="n" (
    exit /b 0
) else (
    <nul set /p "=%ESC%[1A"
    goto :ask
)
:: ==========================================
:: 2. FABRIC-PROJEKT PRUEFEN / INSTALLIEREN
:: ==========================================
:weiter
set "Version="
for /f "delims=" %%i in ('"!JAVAC_CMD!" -version 2^>^&1') do set "Version=%%i"
echo %GREEN%You got a compiler, version: !Version!%RESET%

if exist "%MOD_DIR%\gradlew.bat" (
    echo %GREEN%Client found%RESET%
    goto :checkname
)

echo %RED%You have no Minecraft installed at the expected location.%RESET%
echo Would you like to install it automatically? ^(Internet connection required^)

:ask2
set "Install2="
set /p "Install2=%ESC%[2K%ESC%[G[%GREEN%Y%RESET%/%RED%N%RESET%] "

if /i "!Install2!"=="y" (
    echo %GREEN%Downloading ^& Installing Fabric Example Mod...%RESET%
    curl -Lf --progress-bar -o "%ZIP_FILE_MOD%" "%URL_MOD%"
    if errorlevel 1 (
        echo %RED%Download failed! Please check URL_MOD in the script.%RESET%
        if exist "%ZIP_FILE_MOD%" del "%ZIP_FILE_MOD%" > nul 2>&1
        pause
        exit /b 1
    )

    echo %YELLOW%Extracting to "%MOD_DIR%"...%RESET%
    if exist "%MOD_DIR%" rmdir /s /q "%MOD_DIR%"
    mkdir "%MOD_DIR%"
    tar -xf "%ZIP_FILE_MOD%" --strip-components=1 -C "%MOD_DIR%"
    if errorlevel 1 (
        echo %RED%Extraction failed!%RESET%
        if exist "%ZIP_FILE_MOD%" del "%ZIP_FILE_MOD%" > nul 2>&1
        pause
        exit /b 1
    )

    del "%ZIP_FILE_MOD%" > nul 2>&1
    echo %GREEN%Fabric project installed successfully!%RESET%
) else if /i "!Install2!"=="n" (
    exit /b 0
) else (
    <nul set /p "=%ESC%[1A"
    goto :ask2
)

:: ==========================================
:: 3. SPIELERNAMEN PRUEFEN / SPEICHERN
:: ==========================================
:checkname
if not exist "%PROFILES_DIR%" mkdir "%PROFILES_DIR%"

set "PLAYER_NAME="
if exist "%NAME_FILE%" (
    set /p PLAYER_NAME=<"%NAME_FILE%"
)

if defined PLAYER_NAME (
    set "PLAYER_NAME=!PLAYER_NAME: =!"
)

if defined PLAYER_NAME (
    echo %GREEN%Welcome back, !PLAYER_NAME!%RESET%
    goto :weiter2
)

echo %YELLOW%No player name saved yet.%RESET%
:askname
set "PLAYER_NAME="
set /p "PLAYER_NAME=%ESC%[2K%ESC%[GPlease enter your Minecraft username: "

if not defined PLAYER_NAME (
    <nul set /p "=%ESC%[1A"
    goto :askname
)

set "PLAYER_NAME=!PLAYER_NAME: =!"
if not defined PLAYER_NAME (
    <nul set /p "=%ESC%[1A"
    goto :askname
)

>"%NAME_FILE%" echo !PLAYER_NAME!
echo %GREEN%Saved username "!PLAYER_NAME!"%RESET%

:: ==========================================
:: 4. PROFILE MENU ABFRAGE
:: ==========================================
:weiter2
set "CURRENT_ACTIVE=Keins"
if exist "%ACTIVE_PROFILE_FILE%" set /p CURRENT_ACTIVE=<"%ACTIVE_PROFILE_FILE%"
echo Aktives Modprofil: %CYAN%!CURRENT_ACTIVE!%RESET%
echo Do you want to enter the profile Menu?
:askmod
set "MODIFY="
set /p "MODIFY=%ESC%[2K%ESC%[G[%GREEN%Y%RESET%/%RED%N%RESET%] "

if /i "!MODIFY!"=="n" (
    goto :weiter3
) else if /i "!MODIFY!"=="y" (
    goto :profile_menu
) else (
    <nul set /p "=%ESC%[1A"
    goto :askmod
)
:: ==========================================
:: 5. HAUPTMENUE (PFEILTASTEN)
:: ==========================================
:profile_menu
powershell -NoProfile -Command ^
  "$options = @('Modprofil auswaehlen / verwalten', 'Spielernamen aendern', 'Minecraft-Version neu installieren', 'Java 25 neu installieren', 'Minecraft starten');" ^
  "$idx = 0;" ^
  "[Console]::CursorVisible = $false;" ^
  "try {" ^
  "  while ($true) {" ^
  "    [Console]::SetCursorPosition(0, 0);" ^
  "    Clear-Host;" ^
  "    Write-Host '=== PROFILE MENU ===' -ForegroundColor Yellow;" ^
  "    for ($i = 0; $i -lt $options.Count; $i++) {" ^
  "      if ($i -eq $idx) { Write-Host (' > ' + $options[$i]) -ForegroundColor Green }" ^
  "      else { Write-Host ('   ' + $options[$i]) }" ^
  "    }" ^
  "    $key = [Console]::ReadKey($true).Key;" ^
  "    if ($key -eq 'UpArrow') { $idx = ($idx - 1 + $options.Count) %% $options.Count }" ^
  "    elseif ($key -eq 'DownArrow') { $idx = ($idx + 1) %% $options.Count }" ^
  "    elseif ($key -eq 'Enter') { exit $idx }" ^
  "  }" ^
  "} finally { [Console]::CursorVisible = $true }"

set "CHOICE=!errorlevel!"
cls

if "!CHOICE!"=="0" goto :mod_profiles_menu
if "!CHOICE!"=="1" (
    echo Neuer Name wird abgefragt...
    if exist "%NAME_FILE%" del "%NAME_FILE%" > nul 2>&1
    goto :checkname
)
if "!CHOICE!"=="2" (
    echo Minecraft-Projekt wird neu installiert...
    if exist "%MOD_DIR%" rmdir /s /q "%MOD_DIR%"
    goto :weiter
)
if "!CHOICE!"=="3" (
    echo Java 25 wird neu installiert...
    if exist "%JAVA_DIR%" rmdir /s /q "%JAVA_DIR%"
    set "JAVAC_CMD=javac"
    goto :ask_java_prompt
)
if "!CHOICE!"=="4" goto :weiter3
goto :profile_menu

:: ==========================================
:: 5B. MOD-PROFILE UNTERMENUE
:: ==========================================
:mod_profiles_menu
if not exist "%PROFILES_DIR%" mkdir "%PROFILES_DIR%"
if not exist "%ACTIVE_MODS_DIR%" mkdir "%ACTIVE_MODS_DIR%"
set "ACTIVE_PROF="
if exist "%ACTIVE_PROFILE_FILE%" set /p ACTIVE_PROF=<"%ACTIVE_PROFILE_FILE%"

set "MENU_RESULT_FILE=%TEMP%\mod_menu_choice.txt"
if exist "%MENU_RESULT_FILE%" del "%MENU_RESULT_FILE%" > nul 2>&1

powershell -NoProfile -Command ^
  "$profDir = '%PROFILES_DIR%';" ^
  "$active = '%ACTIVE_PROF%';" ^
  "$names = @();" ^
  "if ($active -ne '' -and $active -ne 'Keins') { $names += $active }" ^
  "Get-ChildItem -Path $profDir -Directory | ForEach-Object { if ($names -notcontains $_.Name) { $names += $_.Name } };" ^
  "$names = $names | Sort-Object;" ^
  "$menu = @('[+] Neues Profil hinzufuegen');" ^
  "foreach ($n in $names) {" ^
  "  if ($n -eq $active) { $menu += ('[AKTIV] ' + $n) } else { $menu += $n }" ^
  "}" ^
  "$menu += '[~] Profil editieren';" ^
  "$menu += '[-] Profil loeschen';" ^
  "$menu += '<-- Zurueck';" ^
  "$idx = 0;" ^
  "[Console]::CursorVisible = $false;" ^
  "try {" ^
  "  while ($true) {" ^
  "    [Console]::SetCursorPosition(0, 0);" ^
  "    Clear-Host;" ^
  "    Write-Host ('=== MODPROFILE VON ' + '%PLAYER_NAME%' + ' ===') -ForegroundColor Cyan;" ^
  "    for ($i = 0; $i -lt $menu.Count; $i++) {" ^
  "      if ($i -eq $idx) { Write-Host (' > ' + $menu[$i]) -ForegroundColor Green }" ^
  "      else { Write-Host ('   ' + $menu[$i]) }" ^
  "    }" ^
  "    $key = [Console]::ReadKey($true).Key;" ^
  "    if ($key -eq 'UpArrow') { $idx = ($idx - 1 + $menu.Count) %% $menu.Count }" ^
  "    elseif ($key -eq 'DownArrow') { $idx = ($idx + 1) %% $menu.Count }" ^
  "    elseif ($key -eq 'Enter') {" ^
  "      Set-Content -Path '%MENU_RESULT_FILE%' -Value $menu[$idx] -Encoding ASCII;" ^
  "      exit 0" ^
  "    }" ^
  "  }" ^
  "} finally { [Console]::CursorVisible = $true }"
cls
set "SELECTED_ITEM="
if exist "%MENU_RESULT_FILE%" (
    set /p SELECTED_ITEM=<"%MENU_RESULT_FILE%"
    del "%MENU_RESULT_FILE%" > nul 2>&1
)

if not defined SELECTED_ITEM goto :profile_menu
if "!SELECTED_ITEM!"=="<-- Zurueck" goto :profile_menu

:: Neues Profil hinzufuegen
if "!SELECTED_ITEM!"=="[+] Neues Profil hinzufuegen" (
    set "NEW_PROF="
    set /p "NEW_PROF=Name fuer das neue Profil: "
    if defined NEW_PROF (
        set "NEW_PROF=!NEW_PROF: =_!"
        if not exist "%PROFILES_DIR%\!NEW_PROF!" mkdir "%PROFILES_DIR%\!NEW_PROF!"
        echo %GREEN%Profil "!NEW_PROF!" erstellt!%RESET%
        explorer "%PROFILES_DIR%\!NEW_PROF!"
        pause
    )
    goto :mod_profiles_menu
)

:: Profil editieren (Ordner oeffnen)
if "!SELECTED_ITEM!"=="[~] Profil editieren" (
    set "EDIT_PROF="
    set /p "EDIT_PROF=Name des Profils zum Editieren: "
    if defined EDIT_PROF (
        if exist "%PROFILES_DIR%\!EDIT_PROF!" (
            explorer "%PROFILES_DIR%\!EDIT_PROF!"
        ) else (
            echo %RED%Profil nicht gefunden!%RESET%
            pause
        )
    )
    goto :mod_profiles_menu
)

:: Profil loeschen
if "!SELECTED_ITEM!"=="[-] Profil loeschen" (
    set "DEL_PROF="
    set /p "DEL_PROF=Name des Profils zum Loeschen: "
    if defined DEL_PROF (
        if exist "%PROFILES_DIR%\!DEL_PROF!" (
            rmdir /s /q "%PROFILES_DIR%\!DEL_PROF!"
            if /i "!DEL_PROF!"=="!ACTIVE_PROF!" (
                if exist "%ACTIVE_PROFILE_FILE%" del "%ACTIVE_PROFILE_FILE%" > nul 2>&1
                if exist "%ACTIVE_MODS_DIR%" del /q "%ACTIVE_MODS_DIR%\*.*" > nul 2>&1
            )
            echo %YELLOW%Profil "!DEL_PROF!" geloescht.%RESET%
        ) else (
            echo %RED%Profil nicht gefunden!%RESET%
        )
        pause
    )
    goto :mod_profiles_menu
)

:: Bestehendes Profil aktivieren
set "CHOSEN_PROF=!SELECTED_ITEM:[AKTIV] =!"
if exist "%PROFILES_DIR%\!CHOSEN_PROF!" (
    echo %YELLOW%Aktiviere Profil "!CHOSEN_PROF!"...%RESET%
    if exist "%ACTIVE_MODS_DIR%" rmdir /s /q "%ACTIVE_MODS_DIR%"
    mkdir "%ACTIVE_MODS_DIR%"
    xcopy "%PROFILES_DIR%\!CHOSEN_PROF!\*" "%ACTIVE_MODS_DIR%\" /E /I /Y > nul 2>&1
    >"%ACTIVE_PROFILE_FILE%" echo !CHOSEN_PROF!
    echo %GREEN%Profil "!CHOSEN_PROF!" ist jetzt aktiv!%RESET%
    pause
)
goto :mod_profiles_menu

:: ==========================================
:: 6. MINECRAFT STARTEN (GRADLE)
:: ==========================================
:weiter3
cls
echo %CYAN%Starte Minecraft Client als !PLAYER_NAME!...%RESET%

if exist "%JAVA_DIR%\bin\javac.exe" (
    set "JAVA_HOME=%JAVA_DIR%"
    set "PATH=%JAVA_DIR%\bin;%PATH%"
)

cd /d "%MOD_DIR%"
if not exist "gradlew.bat" (
    echo %RED%Fehler: gradlew.bat wurde in "%MOD_DIR%" nicht gefunden!%RESET%
    pause
    exit /b 1
)

call gradlew.bat runClient --args="--username !PLAYER_NAME!"
if errorlevel 1 (
    echo %RED%Minecraft wurde mit einem Fehler beendet.%RESET%
    pause
    exit /b 1
)

endlocal
exit /b 0

