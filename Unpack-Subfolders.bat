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
    timeout /t 5 2>nul
    exit /b 1
)

:: Refuse obviously catastrophic locations: a drive root, a UNC
:: share root, a system/profile root, or anywhere inside a system
:: folder (Windows, Program Files, ProgramData, profile AppData)
:: must never be flattened by one stray "Y".
if "%TARGET_DIR:~3%"=="" goto :REFUSE
for %%D in ("%USERPROFILE%\" "%SystemRoot%\" "%ProgramFiles%\" "%ProgramFiles(x86)%\" "%ProgramData%\" "%SystemDrive%\Users\") do if /i "%TARGET_DIR%"=="%%~D" goto :REFUSE
:: UNC share root is \\server\share\ (4 backslashes in total);
:: a subfolder below the share has more and is allowed.
if not "%TARGET_DIR:~0,2%"=="\\" goto :UNC_DONE
call :CountBackslashes
if %BS_COUNT% LEQ 4 goto :REFUSE
:UNC_DONE
set "CHECK_DIR=%SystemRoot%\"
call :IsUnder
if "%UNDER%"=="1" goto :REFUSE
set "CHECK_DIR=%ProgramFiles%\"
call :IsUnder
if "%UNDER%"=="1" goto :REFUSE
set "CHECK_DIR=%ProgramFiles(x86)%\"
call :IsUnder
if "%UNDER%"=="1" goto :REFUSE
set "CHECK_DIR=%ProgramData%\"
call :IsUnder
if "%UNDER%"=="1" goto :REFUSE
set "CHECK_DIR=%USERPROFILE%\AppData\"
call :IsUnder
if "%UNDER%"=="1" goto :REFUSE
goto :CONFIRM

:REFUSE
echo [ERROR] Refusing to flatten "%TARGET_DIR%".
echo [ERROR] This looks like a drive/share root or a system/profile folder.
echo [ERROR] Copy this script into the specific folder you want to flatten.
echo.
timeout /t 5 2>nul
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
    timeout /t 5 2>nul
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
    timeout /t 5 2>nul
    exit /b 1
)
if "%MOVED%"=="0" (
    echo No files were moved - no files were found in subfolders.
) else (
    echo Operation completed successfully.
)
echo.

:: Wait for 5 seconds or close immediately on key press
timeout /t 5 2>nul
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

:CountBackslashes
:: Sets BS_COUNT to the number of backslashes in TARGET_DIR.
:: Delayed expansion is off, so "!" in the path stays literal;
:: values travel through variables, never call arguments.
set "BS_COUNT=0"
set "BS_TMP=%TARGET_DIR%"
:BS_loop
if "%BS_TMP%"=="" goto :eof
if "%BS_TMP:~0,1%"=="\" set /a "BS_COUNT+=1"
set "BS_TMP=%BS_TMP:~1%"
goto :BS_loop

:IsUnder
:: Sets UNDER=1 if TARGET_DIR starts with CHECK_DIR (which must end
:: with a backslash), else UNDER=0. The prefix length is counted
:: with a goto loop because a dynamic substring length cannot be
:: written directly; only the numeric length enters the call-set.
set "UNDER=0"
set "LEN_TMP=%CHECK_DIR%"
set "LEN=0"
:LEN_loop
if "%LEN_TMP%"=="" goto :LEN_done
set "LEN_TMP=%LEN_TMP:~1%"
set /a "LEN+=1"
goto :LEN_loop
:LEN_done
call set "PREFIX=%%TARGET_DIR:~0,%LEN%%%"
if /i "%PREFIX%"=="%CHECK_DIR%" set "UNDER=1"
goto :eof
