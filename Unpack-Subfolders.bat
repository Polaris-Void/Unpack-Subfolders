@echo off
setlocal DisableDelayedExpansion

:: ============================================================================
:: Unpack-Subfolders
:: Moves every file from all subfolders of this folder up into this folder
:: (flattening the tree). Name collisions become "name (1).ext", etc. -
:: nothing is ever overwritten. This is a MOVE with no undo: the original
:: folder structure is not recorded. Confirmation is asked first, every
:: move is checked, and the final message reports moved/failed counts.
:: ============================================================================

:: Set target directory to script location
set "TARGET_DIR=%~dp0"
cd /d "%TARGET_DIR%"

echo Flatten this folder tree?
echo.
echo   Folder : "%TARGET_DIR%"
echo   Action : move EVERY file from ALL subfolders into this folder.
echo.
echo   WARNING: this is a move, not a copy, and there is no undo.
echo   The original folder structure is not recorded anywhere.
echo   Empty subfolders are left behind.
echo.
choice /c YN /n /m "Proceed? [Y/N]: "
if errorlevel 2 (
    echo.
    echo Cancelled. Nothing was moved.
    echo.
    timeout /t 5
    exit /b 2
)
echo.
echo Moving files from subdirectories to parent folder...
echo ---------------------------------------------------

set "MOVED=0"
set "RENAMED=0"
set "FAILED=0"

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
echo Moved: %MOVED% file(s), of which %RENAMED% renamed to avoid collisions.
echo Failed: %FAILED% file(s).
if not "%FAILED%"=="0" (
    echo Completed with errors - failed files stayed where they were.
    echo.
    timeout /t 5
    exit /b 1
)
if "%MOVED%"=="0" (
    echo No files were moved - no files were found in subfolders.
) else (
    echo Operation completed successfully.
)
echo.

:: Wait for 5 seconds or close immediately on key press
timeout /t 5
exit /b 0

:: --- Subroutines ---

:MoveOne
:: %1 = full path of the source file
:: %2 = base file name without extension
:: %3 = extension (leading dot included)
:: Moves the file to TARGET_DIR; if a file with the same name already exists
:: there, the incoming file is renamed to "Base (N).ext" (first free N).
:: The move result is checked and counted; failures are reported as [FAIL].
if not exist "%TARGET_DIR%%~2%~3" (
    move /y "%~1" "%TARGET_DIR%" >nul 2>&1
    if errorlevel 1 (
        echo [FAIL] "%~2%~3" -- could not be moved, left in place
        set /a "FAILED+=1"
    ) else (
        echo Moving: "%~2%~3"
        set /a "MOVED+=1"
    )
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
move /y "%~1" "%TARGET_DIR%%~2 (%MOVE_SUFFIX%)%~3" >nul 2>&1
if errorlevel 1 (
    echo [FAIL] "%~2%~3" -- could not be moved, left in place
    set /a "FAILED+=1"
) else (
    echo Moving: "%~2%~3" --^> "%~2 (%MOVE_SUFFIX%)%~3"  [duplicate avoided]
    set /a "MOVED+=1"
    set /a "RENAMED+=1"
)
goto :eof
