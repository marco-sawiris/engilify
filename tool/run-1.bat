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
if not defined MODEL set "MODEL=small"
if not defined THREADS set "THREADS="
if not defined WORKDIR set "WORKDIR=%USERPROFILE%\align-cache"

echo ================================================== >> "%LOG%"
echo PART 1 started  %DATE%  %TIME%   folder: %CD% >> "%LOG%"
echo ================================================== >> "%LOG%"

echo.
echo ============================================
echo   Engilify alignment - PART 1
echo   الجزء الاول: اول 10 اسفار من كل قارئ
echo   كل حاجة بتتسجل في run.log جنب الملف
echo   سيب الجهاز شغال. ممكن ياخد ساعات.
echo ============================================
echo.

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
  echo [!] بايثون مش مسطّب. سطّبه من python.org وفعّل "Add python.exe to PATH"
  start "" https://www.python.org/downloads/
  goto :theend
)
echo [ok] Python >> "%LOG%"
echo [ok] Python

echo [..] installing faster-whisper (one time) >> "%LOG%"
%PY% -m pip install --user --upgrade faster-whisper >> "%LOG%" 2>&1
if errorlevel 1 (
  echo [X] pip failed >> "%LOG%"
  set "FAILED=1"
  set "FAILMSG=تسطيب faster-whisper فشل - ابعت run.log"
  echo [!] تسطيب المكتبات فشل
  goto :theend
)
echo [ok] faster-whisper >> "%LOG%"
echo [ok] faster-whisper
echo.

set "TH=%THREADS%"
if not defined TH set "TH=%NUMBER_OF_PROCESSORS%"
if not defined TH set "TH=4"

echo. 
echo ---- nosshy : 10 books ----
echo [..] nosshy GEN 1-50
%PY% -u tool\align_timings.py --voice nosshy --book GEN --chapters 1-50 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy EXO 1-40
%PY% -u tool\align_timings.py --voice nosshy --book EXO --chapters 1-40 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy LEV 1-5,7-26
%PY% -u tool\align_timings.py --voice nosshy --book LEV --chapters 1-5,7-26 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy NUM 1-36
%PY% -u tool\align_timings.py --voice nosshy --book NUM --chapters 1-36 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy DEU 1-34
%PY% -u tool\align_timings.py --voice nosshy --book DEU --chapters 1-34 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JOS 1-24
%PY% -u tool\align_timings.py --voice nosshy --book JOS --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JDG 1-21
%PY% -u tool\align_timings.py --voice nosshy --book JDG --chapters 1-21 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy RUT 1-4
%PY% -u tool\align_timings.py --voice nosshy --book RUT --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1SA 1-31
%PY% -u tool\align_timings.py --voice nosshy --book 1SA --chapters 1-31 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2SA 1-24
%PY% -u tool\align_timings.py --voice nosshy --book 2SA --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo. 
echo ---- barsoum : 10 books ----
echo [..] barsoum PSA 52-151
%PY% -u tool\align_timings.py --voice barsoum --book PSA --chapters 52-151 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum PRO 1-31
%PY% -u tool\align_timings.py --voice barsoum --book PRO --chapters 1-31 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum ECC 0-12
%PY% -u tool\align_timings.py --voice barsoum --book ECC --chapters 0-12 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum SNG 0-8
%PY% -u tool\align_timings.py --voice barsoum --book SNG --chapters 0-8 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum MAT 1-28
%PY% -u tool\align_timings.py --voice barsoum --book MAT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum MRK 1-16
%PY% -u tool\align_timings.py --voice barsoum --book MRK --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum LUK 1-24
%PY% -u tool\align_timings.py --voice barsoum --book LUK --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum JHN 1-21
%PY% -u tool\align_timings.py --voice barsoum --book JHN --chapters 1-21 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum ACT 1-28
%PY% -u tool\align_timings.py --voice barsoum --book ACT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum GAL 1-6
%PY% -u tool\align_timings.py --voice barsoum --book GAL --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo. 
echo ---- drama : 10 books ----
echo [..] drama GEN 1-50
%PY% -u tool\align_timings.py --voice drama --book GEN --chapters 1-50 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama EXO 1-40
%PY% -u tool\align_timings.py --voice drama --book EXO --chapters 1-40 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama LEV 1-27
%PY% -u tool\align_timings.py --voice drama --book LEV --chapters 1-27 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama NUM 1-36
%PY% -u tool\align_timings.py --voice drama --book NUM --chapters 1-36 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama DEU 1-34
%PY% -u tool\align_timings.py --voice drama --book DEU --chapters 1-34 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JOS 1-24
%PY% -u tool\align_timings.py --voice drama --book JOS --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JDG 1-21
%PY% -u tool\align_timings.py --voice drama --book JDG --chapters 1-21 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama RUT 1-4
%PY% -u tool\align_timings.py --voice drama --book RUT --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1SA 1-31
%PY% -u tool\align_timings.py --voice drama --book 1SA --chapters 1-31 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2SA 1-24
%PY% -u tool\align_timings.py --voice drama --book 2SA --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"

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
echo   خلصت 1.
echo.
echo   الملف اللي محتاجه: assets\timings.json
echo   غير اسمه لـ timings.txt وابعتهولي على واتساب.
goto :report_done

:report_fail
echo   وقف في مشكلة في 1.
echo.
echo   السبب: %FAILMSG%
echo   تفاصيل اكتر في: run.log
echo   ابعتلي run.log او صورة الشاشة.

:report_done
echo ============================================
echo ===== PART 1 ended %DATE% %TIME% ===== >> "%LOG%"
echo.
pause
exit /b 0

