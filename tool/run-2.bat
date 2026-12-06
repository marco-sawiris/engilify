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
echo PART 2 started  %DATE%  %TIME%   folder: %CD% >> "%LOG%"
echo ================================================== >> "%LOG%"

echo.
echo ============================================
echo   Engilify alignment - PART 2
echo   الجزء التاني: باقي الاسفار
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
echo ---- nosshy : 54 books ----
echo [..] nosshy 1KI 1-22
%PY% -u tool\align_timings.py --voice nosshy --book 1KI --chapters 1-22 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2KI 1-25
%PY% -u tool\align_timings.py --voice nosshy --book 2KI --chapters 1-25 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1CH 1-29
%PY% -u tool\align_timings.py --voice nosshy --book 1CH --chapters 1-29 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2CH 1-36
%PY% -u tool\align_timings.py --voice nosshy --book 2CH --chapters 1-36 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy EZR 1-10
%PY% -u tool\align_timings.py --voice nosshy --book EZR --chapters 1-10 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy NEH 1-13
%PY% -u tool\align_timings.py --voice nosshy --book NEH --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy EST 1-10
%PY% -u tool\align_timings.py --voice nosshy --book EST --chapters 1-10 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JOB 1-42
%PY% -u tool\align_timings.py --voice nosshy --book JOB --chapters 1-42 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy PRO 1-31
%PY% -u tool\align_timings.py --voice nosshy --book PRO --chapters 1-31 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ECC 1-12
%PY% -u tool\align_timings.py --voice nosshy --book ECC --chapters 1-12 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy SNG 1-8
%PY% -u tool\align_timings.py --voice nosshy --book SNG --chapters 1-8 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ISA 1-66
%PY% -u tool\align_timings.py --voice nosshy --book ISA --chapters 1-66 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JER 1-52
%PY% -u tool\align_timings.py --voice nosshy --book JER --chapters 1-52 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy LAM 1-5
%PY% -u tool\align_timings.py --voice nosshy --book LAM --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy EZK 1-48
%PY% -u tool\align_timings.py --voice nosshy --book EZK --chapters 1-48 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy DAN 1-12
%PY% -u tool\align_timings.py --voice nosshy --book DAN --chapters 1-12 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy HOS 1-14
%PY% -u tool\align_timings.py --voice nosshy --book HOS --chapters 1-14 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JOL 1-3
%PY% -u tool\align_timings.py --voice nosshy --book JOL --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy AMO 1-9
%PY% -u tool\align_timings.py --voice nosshy --book AMO --chapters 1-9 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy OBA 1
%PY% -u tool\align_timings.py --voice nosshy --book OBA --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JON 1-4
%PY% -u tool\align_timings.py --voice nosshy --book JON --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy MIC 1-7
%PY% -u tool\align_timings.py --voice nosshy --book MIC --chapters 1-7 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy NAM 1-3
%PY% -u tool\align_timings.py --voice nosshy --book NAM --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy HAB 1-3
%PY% -u tool\align_timings.py --voice nosshy --book HAB --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ZEP 1-3
%PY% -u tool\align_timings.py --voice nosshy --book ZEP --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy HAG 1-2
%PY% -u tool\align_timings.py --voice nosshy --book HAG --chapters 1-2 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ZEC 1-14
%PY% -u tool\align_timings.py --voice nosshy --book ZEC --chapters 1-14 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy MAL 1-4
%PY% -u tool\align_timings.py --voice nosshy --book MAL --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy MAT 1-28
%PY% -u tool\align_timings.py --voice nosshy --book MAT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy MRK 1-16
%PY% -u tool\align_timings.py --voice nosshy --book MRK --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy LUK 1-24
%PY% -u tool\align_timings.py --voice nosshy --book LUK --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JHN 1-20
%PY% -u tool\align_timings.py --voice nosshy --book JHN --chapters 1-20 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ACT 1-28
%PY% -u tool\align_timings.py --voice nosshy --book ACT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy ROM 1-16
%PY% -u tool\align_timings.py --voice nosshy --book ROM --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1CO 1-16
%PY% -u tool\align_timings.py --voice nosshy --book 1CO --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2CO 1-13
%PY% -u tool\align_timings.py --voice nosshy --book 2CO --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy GAL 1-6
%PY% -u tool\align_timings.py --voice nosshy --book GAL --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy EPH 1-6
%PY% -u tool\align_timings.py --voice nosshy --book EPH --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy PHP 1-4
%PY% -u tool\align_timings.py --voice nosshy --book PHP --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy COL 1-4
%PY% -u tool\align_timings.py --voice nosshy --book COL --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1TH 1-5
%PY% -u tool\align_timings.py --voice nosshy --book 1TH --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2TH 1-3
%PY% -u tool\align_timings.py --voice nosshy --book 2TH --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1TI 1-6
%PY% -u tool\align_timings.py --voice nosshy --book 1TI --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2TI 1-4
%PY% -u tool\align_timings.py --voice nosshy --book 2TI --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy TIT 1-3
%PY% -u tool\align_timings.py --voice nosshy --book TIT --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy PHM 1
%PY% -u tool\align_timings.py --voice nosshy --book PHM --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy HEB 1-13
%PY% -u tool\align_timings.py --voice nosshy --book HEB --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JAS 1-5
%PY% -u tool\align_timings.py --voice nosshy --book JAS --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 1PE 1-5
%PY% -u tool\align_timings.py --voice nosshy --book 1PE --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2PE 1-3
%PY% -u tool\align_timings.py --voice nosshy --book 2PE --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 2JN 1
%PY% -u tool\align_timings.py --voice nosshy --book 2JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy 3JN 1
%PY% -u tool\align_timings.py --voice nosshy --book 3JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy JUD 1
%PY% -u tool\align_timings.py --voice nosshy --book JUD --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] nosshy REV 1-22
%PY% -u tool\align_timings.py --voice nosshy --book REV --chapters 1-22 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo. 
echo ---- barsoum : 15 books ----
echo [..] barsoum EPH 1-6
%PY% -u tool\align_timings.py --voice barsoum --book EPH --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 1TH 1-5
%PY% -u tool\align_timings.py --voice barsoum --book 1TH --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 1TI 1-6
%PY% -u tool\align_timings.py --voice barsoum --book 1TI --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum HEB 1-13
%PY% -u tool\align_timings.py --voice barsoum --book HEB --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum JAS 1-5
%PY% -u tool\align_timings.py --voice barsoum --book JAS --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 1PE 1-5
%PY% -u tool\align_timings.py --voice barsoum --book 1PE --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 1JN 1-5
%PY% -u tool\align_timings.py --voice barsoum --book 1JN --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 2JN 1
%PY% -u tool\align_timings.py --voice barsoum --book 2JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 3JN 1
%PY% -u tool\align_timings.py --voice barsoum --book 3JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum JUD 1
%PY% -u tool\align_timings.py --voice barsoum --book JUD --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum REV 1-22
%PY% -u tool\align_timings.py --voice barsoum --book REV --chapters 1-22 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum 1MA 1-16
%PY% -u tool\align_timings.py --voice barsoum --book 1MA --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum SIR 1-21,23-51
%PY% -u tool\align_timings.py --voice barsoum --book SIR --chapters 1-21,23-51 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum TOB 1-14
%PY% -u tool\align_timings.py --voice barsoum --book TOB --chapters 1-14 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] barsoum WIS 1-19
%PY% -u tool\align_timings.py --voice barsoum --book WIS --chapters 1-19 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo. 
echo ---- drama : 56 books ----
echo [..] drama 1KI 1-22
%PY% -u tool\align_timings.py --voice drama --book 1KI --chapters 1-22 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2KI 1-25
%PY% -u tool\align_timings.py --voice drama --book 2KI --chapters 1-25 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1CH 1-29
%PY% -u tool\align_timings.py --voice drama --book 1CH --chapters 1-29 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2CH 1-36
%PY% -u tool\align_timings.py --voice drama --book 2CH --chapters 1-36 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama EZR 1-10
%PY% -u tool\align_timings.py --voice drama --book EZR --chapters 1-10 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama NEH 1-13
%PY% -u tool\align_timings.py --voice drama --book NEH --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama EST 1-10
%PY% -u tool\align_timings.py --voice drama --book EST --chapters 1-10 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JOB 1-42
%PY% -u tool\align_timings.py --voice drama --book JOB --chapters 1-42 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama PSA 1-150
%PY% -u tool\align_timings.py --voice drama --book PSA --chapters 1-150 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama PRO 1-31
%PY% -u tool\align_timings.py --voice drama --book PRO --chapters 1-31 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ECC 1-12
%PY% -u tool\align_timings.py --voice drama --book ECC --chapters 1-12 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama SNG 1-8
%PY% -u tool\align_timings.py --voice drama --book SNG --chapters 1-8 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ISA 1-66
%PY% -u tool\align_timings.py --voice drama --book ISA --chapters 1-66 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JER 1-52
%PY% -u tool\align_timings.py --voice drama --book JER --chapters 1-52 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama LAM 1-5
%PY% -u tool\align_timings.py --voice drama --book LAM --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama EZK 1-48
%PY% -u tool\align_timings.py --voice drama --book EZK --chapters 1-48 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama DAN 1-12
%PY% -u tool\align_timings.py --voice drama --book DAN --chapters 1-12 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama HOS 1-14
%PY% -u tool\align_timings.py --voice drama --book HOS --chapters 1-14 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JOL 1-3
%PY% -u tool\align_timings.py --voice drama --book JOL --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama AMO 1-9
%PY% -u tool\align_timings.py --voice drama --book AMO --chapters 1-9 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama OBA 1
%PY% -u tool\align_timings.py --voice drama --book OBA --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JON 1-4
%PY% -u tool\align_timings.py --voice drama --book JON --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama MIC 1-7
%PY% -u tool\align_timings.py --voice drama --book MIC --chapters 1-7 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama NAM 1-3
%PY% -u tool\align_timings.py --voice drama --book NAM --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama HAB 1-3
%PY% -u tool\align_timings.py --voice drama --book HAB --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ZEP 1-3
%PY% -u tool\align_timings.py --voice drama --book ZEP --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama HAG 1-2
%PY% -u tool\align_timings.py --voice drama --book HAG --chapters 1-2 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ZEC 1-14
%PY% -u tool\align_timings.py --voice drama --book ZEC --chapters 1-14 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama MAL 1-4
%PY% -u tool\align_timings.py --voice drama --book MAL --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama MAT 1-28
%PY% -u tool\align_timings.py --voice drama --book MAT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama MRK 1-16
%PY% -u tool\align_timings.py --voice drama --book MRK --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama LUK 1-24
%PY% -u tool\align_timings.py --voice drama --book LUK --chapters 1-24 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JHN 1-21
%PY% -u tool\align_timings.py --voice drama --book JHN --chapters 1-21 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ACT 1-28
%PY% -u tool\align_timings.py --voice drama --book ACT --chapters 1-28 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama ROM 1-16
%PY% -u tool\align_timings.py --voice drama --book ROM --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1CO 1-16
%PY% -u tool\align_timings.py --voice drama --book 1CO --chapters 1-16 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2CO 1-13
%PY% -u tool\align_timings.py --voice drama --book 2CO --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama GAL 1-6
%PY% -u tool\align_timings.py --voice drama --book GAL --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama EPH 1-6
%PY% -u tool\align_timings.py --voice drama --book EPH --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama PHP 1-4
%PY% -u tool\align_timings.py --voice drama --book PHP --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama COL 1-4
%PY% -u tool\align_timings.py --voice drama --book COL --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1TH 1-5
%PY% -u tool\align_timings.py --voice drama --book 1TH --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2TH 1-3
%PY% -u tool\align_timings.py --voice drama --book 2TH --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1TI 1-6
%PY% -u tool\align_timings.py --voice drama --book 1TI --chapters 1-6 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2TI 1-4
%PY% -u tool\align_timings.py --voice drama --book 2TI --chapters 1-4 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama TIT 1-3
%PY% -u tool\align_timings.py --voice drama --book TIT --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama PHM 1
%PY% -u tool\align_timings.py --voice drama --book PHM --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama HEB 1-13
%PY% -u tool\align_timings.py --voice drama --book HEB --chapters 1-13 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JAS 1-5
%PY% -u tool\align_timings.py --voice drama --book JAS --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1PE 1-5
%PY% -u tool\align_timings.py --voice drama --book 1PE --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2PE 1-3
%PY% -u tool\align_timings.py --voice drama --book 2PE --chapters 1-3 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 1JN 1-5
%PY% -u tool\align_timings.py --voice drama --book 1JN --chapters 1-5 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 2JN 1
%PY% -u tool\align_timings.py --voice drama --book 2JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama 3JN 1
%PY% -u tool\align_timings.py --voice drama --book 3JN --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama JUD 1
%PY% -u tool\align_timings.py --voice drama --book JUD --chapters 1 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"
echo [..] drama REV 1-22
%PY% -u tool\align_timings.py --voice drama --book REV --chapters 1-22 --model %MODEL% --threads %TH% --workdir "%WORKDIR%" --commit 2>&1 | powershell -NoProfile -Command "$input | Tee-Object -FilePath '%~dp0run.log' -Append"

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
echo   خلصت 2.
echo.
echo   الملف اللي محتاجه: assets\timings.json
echo   غير اسمه لـ timings.txt وابعتهولي على واتساب.
goto :report_done

:report_fail
echo   وقف في مشكلة في 2.
echo.
echo   السبب: %FAILMSG%
echo   تفاصيل اكتر في: run.log
echo   ابعتلي run.log او صورة الشاشة.

:report_done
echo ============================================
echo ===== PART 2 ended %DATE% %TIME% ===== >> "%LOG%"
echo.
pause
exit /b 0

