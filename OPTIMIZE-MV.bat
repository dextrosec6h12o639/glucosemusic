@echo off
setlocal
where ffmpeg >nul 2>&1
if errorlevel 1 (
 echo FFmpeg is required. Install from https://ffmpeg.org/download.html
 pause
 exit /b 1
)
if "%~1"=="" (
 echo Drag an MP4 file onto this BAT file.
 pause
 exit /b 1
)
ffmpeg -n -i "%~1" -map 0:v:0 -an -vf "scale=-2:360,fps=24" -c:v libx264 -preset fast -crf 26 -pix_fmt yuv420p -movflags +faststart "%~dpn1-light.mp4"
if errorlevel 1 (echo Conversion failed.) else (echo Done. Use the -light.mp4 file in the game.)
pause
