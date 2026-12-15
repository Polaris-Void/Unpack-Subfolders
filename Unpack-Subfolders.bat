@echo off
setlocal enabledelayedexpansion

:: Set target directory to script location
set "TARGET_DIR=%~dp0"
cd /d "%TARGET_DIR%"

echo Moving files from subdirectories to parent folder...
echo ---------------------------------------------------

:: Move files from all subfolders to current folder
for /r "%TARGET_DIR%" %%F in (*) do (
    if /i not "%%~fF"=="%~f0" (
        if /i not "%%~dpF"=="%TARGET_DIR%" (
            if exist "%TARGET_DIR%%%~nxF" (
                call :ResolveUniqueName "%TARGET_DIR%" "%%~nF" "%%~xF"
                echo Moving: "%%~nxF" --^> "!resolvedName!"  [duplicate avoided]
                move /y "%%~fF" "%TARGET_DIR%!resolvedName!" >nul
            ) else (
                echo Moving: "%%~nxF"
                move /y "%%~fF" "%TARGET_DIR%" >nul
            )
        )
    )
)

echo ---------------------------------------------------
echo Operation completed successfully.
echo.

:: Wait for 5 seconds or close immediately on key press
timeout /t 5
exit

:: --- Subroutines ---

:ResolveUniqueName
:: %1 = target directory (trailing backslash included)
:: %2 = base file name without extension
:: %3 = file extension (leading dot included)
:: Returns a collision-free file name in "resolvedName"
setlocal enabledelayedexpansion
set "dirPart=%~1"
set "namePart=%~2"
set "extPart=%~3"
set "suffix=1"
:RUN_loop
if exist "!dirPart!!namePart! (!suffix!)!extPart!" (
    set /a "suffix+=1"
    goto RUN_loop
)
endlocal & set "resolvedName=%namePart% (%suffix%)%extPart%"
goto :eof