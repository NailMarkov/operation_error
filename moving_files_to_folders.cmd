@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

@REM  call "%~dp0config\settings.cmd"   Раскомментировать, если файл запускается отдельно.

:: Задаем имя главной папки с датой и имена подпапок
set "DIR_TODAY=%date:~6,4%%date:~3,2%%date:~0,2%"

:: Цикл для создания вложенных папок внутри главной
for %%i in (%FOLDERS%) do (
  md "%DIR_FILES%\%DIR_TODAY%\%%i"
)

set "DEST_DIR=%DIR_FOLDERS%\%DIR_TODAY%"
for %%a in ("PRJ:PRJ" "NDC:ndc") do (
  rem Разделяем пару на папку (%%~f) и расширение (%%~x)
  for /f "tokens=1,2 delims=:" %%f in (%%a) do (
    
    rem Переносим все файлы этого расширения одной командой (оптом)
    move "%DIR_FOLDERS%\*.%%g" "%DEST_DIR%\%%f\" >nul 2>&1
  )
)
