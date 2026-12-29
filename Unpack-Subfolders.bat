@echo off
setlocal DisableDelayedExpansion

:: ============================================================================
:: Unpack-Subfolders
:: Moves every file from all subfolders of this folder up into this folder
:: (flattening the tree). Name collisions become "name (1).ext", etc. -
:: nothing is ever overwritten. This is a MOVE with no undo: the original
:: folder structure is not recorded. Confirmation is asked first, every
:: move is checked, and the final message reports moved/failed counts.
:: Delayed expansion stays OFF for the whole script, and file names travel
:: through environment variables (never through CALL arguments), so names
:: containing "!", "%" or "&" are handled literally.
:: ============================================================================

:: Set target directory to script location
set "TARGET_DIR=%~dp0"
cd /d "%TARGET_DIR%"
if errorlevel 1 (
    echo [ERROR] Could not open the script folder. Nothing was moved.
    timeout /t 5
    exit /b 1
)

:: Refuse obviously catastrophic locations: a drive root or a system /
:: profile root must never be flattened by one stray "Y".
if "%TARGET_DIR:~3%"=="" goto :REFUSE
for %%D in ("%USERPROFILE%\" "%SystemRoot%\" "%ProgramFiles%\" "%ProgramFiles(x86)%\") do if /i "%TARGET_DIR%"=="%%~D" goto :REFUSE
goto :CONFIRM

:REFUSE
echo [ERROR] Refusing to flatten "%TARGET_DIR%".
echo [ERROR] This looks like a drive root or a system/profile folder.
echo [ERROR] Copy this script into the specific folder you want to flatten.
echo.
timeout /t 5
exit /b 1

:CONFIRM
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
if "%ERRORLEVEL%" NEQ "1" (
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

:: Move files from all subfolders to current folder. Names are passed to
:: the subroutine through SRC/BASE/EXT variables: a variable VALUE is not
:: re-scanned for "%...%" or "!" when it is expanded, unlike CALL argument
:: text, so special characters in names survive literally.
for /r "%TARGET_DIR%" %%F in (*) do (
    if /i not "%%~fF"=="%~f0" (
        if /i not "%%~dpF"=="%TARGET_DIR%" (
            set "SRC=%%~fF"
            set "BASE=%%~nF"
            set "EXT=%%~xF"
            call :MoveOne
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
:: Uses SRC (full source path), BASE (name without extension) and EXT
:: (extension, leading dot included). Moves the file to TARGET_DIR; if a
:: file with the same name already exists there, the incoming file is
:: renamed to "Base (N).ext" (first free N). The move result is checked
:: and counted; failures are reported as [FAIL]. No delayed expansion is
:: used anywhere here, so "!" in a name (or in TARGET_DIR) stays literal.
if not exist "%TARGET_DIR%%BASE%%EXT%" (
    move /y "%SRC%" "%TARGET_DIR%" >nul 2>&1
    if errorlevel 1 (
        echo [FAIL] "%BASE%%EXT%" -- could not be moved, left in place
        set /a "FAILED+=1"
    ) else (
        echo Moving: "%BASE%%EXT%"
        set /a "MOVED+=1"
    )
    goto :eof
)
set "suffix=1"
:RUN_loop
if not exist "%TARGET_DIR%%BASE% (%suffix%)%EXT%" goto :RUN_found
set /a "suffix+=1"
goto :RUN_loop
:RUN_found
move /y "%SRC%" "%TARGET_DIR%%BASE% (%suffix%)%EXT%" >nul 2>&1
if errorlevel 1 (
    echo [FAIL] "%BASE%%EXT%" -- could not be moved, left in place
    set /a "FAILED+=1"
) else (
    echo Moving: "%BASE%%EXT%" --^> "%BASE% (%suffix%)%EXT%"  [duplicate avoided]
    set /a "MOVED+=1"
    set /a "RENAMED+=1"
)
goto :eof
