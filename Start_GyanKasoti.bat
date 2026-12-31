@echo off
title Gyan Kasoti - Live Quiz App
echo Starting Gyan Kasoti on http://localhost:5173 ...
start "" "http://localhost:5173"
node "%~dp0preview\server.mjs"
pause
