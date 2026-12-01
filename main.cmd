:: ====================================================================
::
:: НАЗВАНИЕ:    main.cmd
:: ОПИСАНИЕ:    Главный скрипт-диспетчер.
:: АВТОР:       Наиль Марков
:: ВЕРСИЯ:      2.0 (08.07.2026)
::
:: ОПИСАНИЕ:    Проверяет заданные директории на наличие файлов.
::              Считает общее количество найденных файлов и их суммарный размер. 
::              Если файлы найдены — запускает целевой скрипт обработки. 
::              Ведет логирование всех действий в отдельный файл.
::
:: ====================================================================

@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

:: Подключение зависимостей
if exist "%~dp0config\settings.cmd" (
  call "%~dp0config\settings.cmd"
) else (
  echo %DATE%_%TIME% [КРИТИЧЕСКАЯ ОШИБКА] Файл конфигурации config\settings.cmd не найден! > logs\error_start.txt
  exit
)

:: Форматирование даты для имени файла логирования (ДД-ММ-ГГГГ)
set "FILE_LOG=%DIR_LOGS%\process_log_%date:~0,2%-%date:~3,2%-%date:~6,4%.log"
set "CURRENT_DATE=%date:~6,4%.%date:~3,2%.%date:~0,2%"

:: Проверяет наличие лог файла
if NOT EXIST %FILE_LOG% call :function_write_start

call "%~dp0utils\logger.cmd" "INFO" "Запускаю процесс обработки."

call "%~dp0utils\logger.cmd" "INFO" "Проверяю наличие файлов в директории %DIR_TO_CHECK%."

:: Цикл FOR /R находит абсолютно все подпапки (включая вложенные)
for /r "%DIR_TO_CHECK%" %%D in (.) do (
  set "CURRENT_DIR=%%~fD"
  set "FOLDER_NAME=%%~nxD"
    
  if /i not "!CURRENT_DIR!"=="%DIR_TO_CHECK%" (  
    :: Сбрасываем счетчики для каждой папки
    set "FILE_COUNT=0"
    set "TOTAL_SIZE=0"

    :: Цикл FOR /F считает файлы только в ТЕКУЩЕЙ подпапке (без ухода глубже)
    for /f "delims=" %%F in ('dir "!CURRENT_DIR!" /b /a-d 2^>nul') do (
      set /a FILE_COUNT+=1

      :: Получаем размер конкретного файла
      for %%I in ("!CURRENT_DIR!\%%F") do (
        set /a TOTAL_SIZE+=%%~zI
      )
    )

    :: Если в текущей папке есть файлы, выводим данные и запускаем скрипт
    if !FILE_COUNT! gtr 0 (
      call "%~dp0utils\logger.cmd" "INFO" "Найдена папка с файлами: !CURRENT_DIR!."
      call "%~dp0utils\logger.cmd" "INFO" "Количество файлов в папке: !FILE_COUNT!."
      call "%~dp0utils\logger.cmd" "INFO" "Размер файлов: !TOTAL_SIZE! байт."

      :: ЦИКЛ ПРОВЕРКИ И ЗАПУСКА СКРИПТА
      set "SCRIPT_FOUND="

      for %%A in (%DIR_FOLDER_MAP%) do (
        for /f "tokens=1,2 delims=" %%B in ("%%A") do (
          :: Разделяем пару имя_папки=имя_скрипта
          for /f "tokens=1 delims==" %%C in ("%%B") do (
            if /i "!FOLDER_NAME!" == "%%C" (
              set "SCRIPT_FOUND=1"
              call "%~dp0utils\logger.cmd" "INFO" "Запускаю скрипт %%C.cmd для обработки файлов."
              call %~dp0scripts\%%C.cmd
            )
          )
        )
      )
    ) else (
      call "%~dp0utils\logger.cmd" "WARNING" "В папке !CURRENT_DIR! файлы отсутствуют."
    )
  )
)

:: Проверяем начало периода для обрезки файла conclusions.txt
if "%CURRENT_DATE%"=="01.%date:~3,2%.%date:~6,4%" (
  call "%~dp0utils\conclusions.cmd"
) else (
  call "%~dp0utils\logger.cmd" "INFO" "Обрезка файла не требуется."
)

call "%~dp0utils\conclusions.cmd"
call "%~dp0utils\logger.cmd" "INFO" "Запуск процесса обработки завершен."
goto :eof

:: Создает файл логирования
:function_write_start

echo :: ===================================== > "%FILE_LOG%"
echo :: Старт логирования в файл >> "%FILE_LOG%"
echo :: Путь к файлу - "%FILE_LOG%" >> "%FILE_LOG%"
echo :: Дата создания - %DATE% >> "%FILE_LOG%"
echo :: ===================================== >> "%FILE_LOG%"
echo. >> "%FILE_LOG%"

goto :eof