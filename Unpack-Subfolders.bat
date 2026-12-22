@echo off
setlocal DisableDelayedExpansion

:: Set target directory to script location
set "TARGET_DIR=%~dp0"
cd /d "%TARGET_DIR%"

echo Moving files from subdirectories to parent folder...
echo ---------------------------------------------------

:: Move files from all subfolders to current folder.
:: Delayed expansion stays OFF for the whole file loop so file names keep
:: their literal "!" characters. All name handling happens through %~1..%~3
:: argument text, which delayed expansion never touches.
for /r "%TARGET_DIR%" %%F in (*) do (
    if /i not "%%~fF"=="%~f0" (
        if /i not "%%~dpF"=="%TARGET_DIR%" (
            call :MoveOne "%%~fF" "%%~nF" "%%~xF"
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

:MoveOne
:: %1 = full path of the source file
:: %2 = base file name without extension
:: %3 = extension (leading dot included)
:: Moves the file to TARGET_DIR; if a file with the same name already exists
:: there, the incoming file is renamed to "Base (N).ext" (first free N).
if not exist "%TARGET_DIR%%~2%~3" (
    echo Moving: "%~2%~3"
    move /y "%~1" "%TARGET_DIR%" >nul
    goto :eof
)
setlocal EnableDelayedExpansion
set "suffix=1"
:RUN_loop
if exist "%TARGET_DIR%%~2 (!suffix!)%~3" (
    set /a "suffix+=1"
    goto RUN_loop
)
endlocal & set "MOVE_SUFFIX=%suffix%"
echo Moving: "%~2%~3" --^> "%~2 (%MOVE_SUFFIX%)%~3"  [duplicate avoided]
move /y "%~1" "%TARGET_DIR%%~2 (%MOVE_SUFFIX%)%~3" >nul
goto :eof
