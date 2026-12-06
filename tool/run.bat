@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "LOG=%~dp0run.log"
if exist "%LOG%" move /y "%LOG%" "%~dp0run-prev.log" >nul
set "FAILED="
set "FAILMSG="
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"

echo ================================================== >> "%LOG%"
echo run started  %DATE%  %TIME%   folder: %CD% >> "%LOG%"
echo ================================================== >> "%LOG%"

echo.
echo ============================================
echo   Engilify alignment
echo   كل حاجة بتتسجل في run.log جنب الملف
echo   الشغل ممكن ياخد ساعات. سيب الجهاز شغال.
echo ============================================
echo.

rem ---------- 1) Python ----------
echo [1/3] Python ... >> "%LOG%"
set "PY="
where py >nul 2>nul
if not errorlevel 1 set "PY=py"
if not defined PY (
  where python >nul 2>nul
  if not errorlevel 1 set "PY=python"
)
if not defined PY (
  echo [X] Python not found >> "%LOG%"
  set "FAILED=1"
  set "FAILMSG=بايثون مش مسطّب على الجهاز"
  echo [!] Python is not installed / بايثون مش مسطّب
  echo     Install Python 3 and tick "Add python.exe to PATH", then run again.
  start "" https://www.python.org/downloads/
  goto :theend
)
%PY% -c "import sys;print(sys.version)" >> "%LOG%" 2>&1
if errorlevel 1 (
  echo [X] Python found but does not run >> "%LOG%"
  set "FAILED=1"
  set "FAILMSG=بايثون موجود بس مش شغال"
  goto :theend
)
echo [ok] Python: %PY% >> "%LOG%"
echo [ok] Python

rem ---------- 2) faster-whisper ----------
echo [2/3] faster-whisper ... >> "%LOG%"
echo [..] installing faster-whisper (one time) / بنسطّب faster-whisper
%PY% -m pip install --user --upgrade faster-whisper >> "%LOG%" 2>&1
if errorlevel 1 (
  echo [X] pip install failed >> "%LOG%"
  set "FAILED=1"
  set "FAILMSG=تسطيب faster-whisper فشل - ابعت run.log"
  echo [!] pip install failed / تسطيب faster-whisper فشل
  goto :theend
)
echo [ok] faster-whisper >> "%LOG%"
echo [ok] faster-whisper

rem ---------- 3) alignment ----------
echo [3/3] alignment ... >> "%LOG%"
if exist "tool\align_all.py" goto :run_kit
if exist "engilify-align.py" goto :run_single
echo [X] kit files not found next to run.bat >> "%LOG%"
set "FAILED=1"
set "FAILMSG=ملفات الحزمة مش جنب run.bat - لازم تفك الضغط كله في فولدر واحد"
goto :theend

:run_kit
echo [..] %PY% tool\align_all.py nosshy >> "%LOG%"
%PY% -u tool\align_all.py nosshy 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
goto :theend

:run_single
echo [..] %PY% engilify-align.py nosshy >> "%LOG%"
%PY% -u engilify-align.py nosshy 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"

:theend
findstr /C:"Traceback (most recent call last)" "%LOG%" >nul 2>nul
if not errorlevel 1 (
  set "FAILED=1"
  set "FAILMSG=الشغل وقف بخطأ - ابعت run.log"
)
set "FAILN=0"
for /f %%c in ('findstr /C:"FAILED " "%LOG%" ^| find /c /v ""') do set "FAILN=%%c"
if "%FAILN%"=="0" goto :failcount_done
set "FAILED=1"
if not defined FAILMSG set "FAILMSG=مش كله خلص - %FAILN% إصحاح فشل - ابعت run.log"
:failcount_done
echo.
echo ============================================
if defined FAILED goto :report_fail
echo   خلصت.
echo.
echo   الملف اللي محتاجه: assets\timings.json
echo   غير اسمه لـ timings.txt وابعتهولي على واتساب.
echo.
echo   لو شغلته تاني بيكمل من حيث وقف
echo   ومش بيعيد اللي خلص.
goto :report_done

:report_fail
echo   وقف في مشكلة.
echo.
echo   السبب: %FAILMSG%
echo   تفاصيل اكتر في: run.log
echo   ابعتلي run.log او صورة الشاشة.

:report_done
echo ============================================
echo ===== run ended %DATE% %TIME% ===== >> "%LOG%"
echo.
pause
exit /b 0
