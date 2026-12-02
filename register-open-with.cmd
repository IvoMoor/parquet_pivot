@echo off
rem Adds "Parquet Pivot (native engine)" to the "Open with" list of .parquet files (current user only, no admin needed).
rem   register-open-with.cmd           -> add
rem   register-open-with.cmd remove    -> remove again
rem Afterwards: right-click a .parquet file > Open with > Choose another app > Parquet Pivot (native engine) > Always.
set KEY=HKCU\Software\Classes\ParquetPivot.Native
if /i "%1"=="remove" (
  reg delete "%KEY%" /f >nul 2>nul
  reg delete "HKCU\Software\Classes\.parquet\OpenWithProgids" /v ParquetPivot.Native /f >nul 2>nul
  echo Removed.
  goto :eof
)
reg add "%KEY%" /ve /d "Parquet Pivot (native engine)" /f >nul
reg add "%KEY%\shell\open\command" /ve /d "\"%~dp0start-native.cmd\" \"%%1\"" /f >nul
reg add "HKCU\Software\Classes\.parquet\OpenWithProgids" /v ParquetPivot.Native /t REG_NONE /f >nul
echo Done. Right-click a .parquet file ^> Open with ^> Choose another app ^> Parquet Pivot (native engine) ^> Always.
