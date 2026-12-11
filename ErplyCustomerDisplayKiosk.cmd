@echo off
setlocal

set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME%" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"

set "CUSTOMER_DISPLAY_URL=https://customer-display.erply.com"

rem Client display is below the main monitor.
rem Change Y from 1080 to the height of the main cashier monitor if needed.
set "WINDOW_X=0"
set "WINDOW_Y=1080"
set "WINDOW_WIDTH=1540"
set "WINDOW_HEIGHT=720"

set "PROFILE_DIR=C:\ErplyCustomerDisplayChrome"

start "" "%CHROME%" ^
  --kiosk "%CUSTOMER_DISPLAY_URL%" ^
  --window-position=%WINDOW_X%,%WINDOW_Y% ^
  --window-size=%WINDOW_WIDTH%,%WINDOW_HEIGHT% ^
  --user-data-dir="%PROFILE_DIR%" ^
  --no-first-run ^
  --disable-session-crashed-bubble

endlocal
