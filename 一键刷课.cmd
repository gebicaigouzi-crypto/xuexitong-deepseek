@echo off
chcp 65001 >nul
title 学习通一键刷课
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-and-copy.ps1"
echo.
pause
