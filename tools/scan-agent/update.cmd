@echo off
setlocal
cd /d "%~dp0"
title YoMama Scan Agent update
echo Updating the Scan Agent (your key and settings are kept)...
call stop-agent.cmd quiet
set "BASE=https://raw.githubusercontent.com/yomamacollects/yomama-photos/claude/project-thread-upeos2/tools/scan-agent"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; foreach($f in 'scan_agent.py','start-agent.cmd','stop-agent.cmd','uninstall.cmd','README.md','requirements.txt'){ Invoke-WebRequest -UseBasicParsing ($env:BASE+'/'+$f) -OutFile ($f+'.new'); Move-Item -Force ($f+'.new') $f }; $c=Get-Content config.json -Raw | ConvertFrom-Json; $c | Add-Member -Force NoteProperty auto_crop $false; $c | Add-Member -Force NoteProperty move_after_upload $false; $c | ConvertTo-Json | Set-Content -Encoding UTF8 config.json"
if errorlevel 1 ( echo Update failed. Send Claude a photo of this window. & pause & exit /b 1 )
call start-agent.cmd
echo.
echo Updated. Scans are now uploaded uncropped and stay in the scan folder.
pause
