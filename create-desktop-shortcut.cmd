@echo off
rem Puts a "Parquet Pivot" icon on your desktop. Double-click it: the engine starts in the background
rem (only when it is not running yet, no console window) and the tool opens as an app window.
cd /d "%~dp0"
for /f "delims=" %%P in ('where pythonw 2^>nul') do (set PYW=%%P& goto :found)
echo pythonw.exe was not found. Install Python first.& pause & exit /b 1
:found
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Parquet Pivot.lnk');$s.TargetPath='%PYW%';$s.Arguments='\"%~dp0launch.pyw\"';$s.WorkingDirectory='%~dp0';$s.IconLocation='%~dp0icon.ico';$s.Description='Parquet Pivot';$s.Save()"
echo Done: "Parquet Pivot" is on your desktop.
