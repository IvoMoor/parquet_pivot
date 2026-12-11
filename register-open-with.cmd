@echo off
rem Adds "Parquet Pivot (native engine)" to the "Open with" list of .parquet files (current user only, no admin needed).
rem   register-open-with.cmd           -> add
rem   register-open-with.cmd remove    -> remove again
rem Afterwards: right-click a .parquet file > Open with > Choose another app > Parquet Pivot (native engine) > Always.
set KEY=HKCU\Software\Classes\ParquetPivot.Native
for /f "delims=" %%P in ('where pythonw 2^>nul') do (set PYW=%%P& goto :gotpy)
:gotpy
if /i "%1"=="remove" (
  reg delete "%KEY%" /f >nul 2>nul
  reg delete "HKCU\Software\Classes\.parquet\OpenWithProgids" /v ParquetPivot.Native /f >nul 2>nul
  echo Removed.
  goto :eof
)
reg add "%KEY%" /ve /d "Parquet Pivot (native engine)" /f >nul
if "%PYW%"=="" (echo pythonw.exe was not found. Install Python first.& exit /b 1)
rem no console window: launch.pyw starts the engine in the background (if needed) and opens the file in an app window
rem name and icon shown in the "Open with" list (otherwise Windows shows the name of pythonw.exe: "Python")
reg add "%KEY%\Application" /v ApplicationName /d "Parquet Pivot" /f >nul
reg add "%KEY%\Application" /v ApplicationIcon /d "%~dp0icon.ico,0" /f >nul
reg add "%KEY%\Application" /v ApplicationDescription /d "Parquet Pivot (native engine)" /f >nul
reg add "%KEY%\DefaultIcon" /ve /d "%~dp0icon.ico" /f >nul
reg add "%KEY%\shell\open\command" /ve /d "\"%PYW%\" \"%~dp0launch.pyw\" \"%%1\"" /f >nul
reg add "HKCU\Software\Classes\.parquet\OpenWithProgids" /v ParquetPivot.Native /t REG_NONE /f >nul
echo Done. Right-click a .parquet file ^> Open with ^> Choose another app ^> Parquet Pivot (native engine) ^> Always.
