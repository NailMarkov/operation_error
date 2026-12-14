@echo off
chcp 1251 >nul
Setlocal EnableExtensions
Setlocal EnableDelayedExpansion

:: Формирование текущей даты (ДД.ММ.ГГГГ -> ГГГГММДД)
::set "DATE_MASK=%date:~6,4%%date:~3,2%%date:~0,2%"
set "DATE_MASK=20260703"

:: Настройка масок и выходных файлов
set "FILE_MASK=*_%DATE_MASK%.PRJ"

:: Перемещение файлов во временную папку и переход в неё
call "%DIR_UTILS%\logger.cmd" "INFO" "Перемещаю файлы во временную директорию."
move "%DIR_FILES%\cash_in_error\%FILE_MASK%" "%DIR_TEMP%\" >nul
pushd "%DIR_TEMP%"

:: Главный цикл перебора PRJ-файлов
for %%a in (%FILE_MASK%) do (

  :: Фильтрация мусорных символов во временный файл
  findstr /v "%EXCLUDE_CHARS%" "%%a" > "%FILE_TEMP_TRN%"

  :: Поиск номера строки прекращения операции
  for /f "tokens=1 delims=[]" %%b in ('find /n "%STR_OP_ABORTED%" ^< "%FILE_TEMP_TRN%"') do set "END_LINE=%%b"

  :: Поиск ближайшей строки старта транзакции до момента сбоя
  for /f "tokens=1 delims=[]" %%c in ('find /n "%STR_CLIENT_NDC%" ^< "%FILE_TEMP_TRN%"') do (
    if %%c LSS !END_LINE! set /a "START_LINE=%%c - 1"
  )
  
  :: Получение номера терминала и формирование пути к .ndc файлу
  set "NUMBER_DEVICE="
  for /f "tokens=2 delims=: " %%d in ('find "%STR_TERMINAL%" ^< "%FILE_TEMP_TRN%"') do set "NUMBER_DEVICE=%%d"
  set "FILE_NDC=%DIR_FILES%\cash_in_error\!NUMBER_DEVICE!_%DATE_MASK%.ndc"
  
  :: Поиск номера строки с PAN
  for /f "tokens=1 delims=[]" %%e in ('find /n "%STR_PAN_PREFIX%" ^< "%FILE_TEMP_TRN%"') do set "PAN_LINE=%%e"

  :: Обработка сбоя и вызов внешнего скрипта
  call :ProcessError
  call :ProcessWriteToCsv
  
  @REM  if exit "%FILE_CMD_CASHIN_TRN%" call "%FILE_CMD_CASHIN_TRN%"
  
  if exist "%FILE_TEMP_ERR%" del /q "%FILE_TEMP_ERR%"
)

:: Перенос обработанных файлов в архив и очистка временных данных
move /y "%DIR_TEMP%\%FILE_MASK%" "%DIR_FILES%\" >nul
if exist "%FILE_TEMP_TRN%" del /Q "%FILE_TEMP_TRN%"
exit /b

:ProcessError

:: Запись блока сбойной транзакции во временный файл ошибок
echo %STR_SEPARATOR% >> "%FILE_TEMP_ERR%"
for /f "skip=%START_LINE% tokens=*" %%z in (%FILE_TEMP_TRN%) do (
  echo %%z >> "%FILE_TEMP_ERR%"
)

:: Если PAN найден после начала транзакции — ищем ID платежа в NDC-логе
set "CURRENT_PARAMETR="
@REM  if %START_LINE% LSS %PAN_LINE% call :FindPaymentID

:: Вычисление границ записи в итоговый лог ошибок
for /f "tokens=1 delims=[]" %%k in ('find /n "%STR_OP_ABORTED%" ^< "%FILE_TEMP_ERR%"') do set /a "ERROR_END_LINE=%%k + 4"
for /f "tokens=1 delims=[]" %%l in ('find /n "%STR_PAN_PAYMENT%" ^< "%FILE_TEMP_ERR%"') do set "PAYMENT_LINE=%%l"

:: Запись финального отчета в общий файл с подстановкой ID платежа
set "COUNT=0"
FOR /f "delims=" %%m IN (%FILE_TEMP_ERR%) DO (
  SET /a "COUNT+=1"
  ECHO %%m >> "%FILE_ALL_OPERATIONS%"
  if !COUNT! EQU !PAYMENT_LINE! echo %STR_PAY_ID_PREFIX%!CURRENT_PARAMETR! >> "%FILE_ALL_OPERATIONS%"
  if !COUNT! EQU !ERROR_END_LINE! exit /b
)

EXIT /b

:FindPaymentID
if not exist "%FILE_NDC%" exit /b

rem Получаем время транзакции из файла ошибки
SET "trnzTime="
FOR /f "tokens=*" %%g IN ('FIND "%year%." ^< "%FILE_TEMP_ERR%"') DO SET "timeStr=%%g"
IF DEFINED timeStr SET "trnzTime=!timeStr:~0,-9!"

rem Находим номер строки с этим временем в файле .ndc
SET "numberTime=0"
FOR /f "tokens=1 delims=[]" %%h IN ('FIND /N "!trnzTime!" ^< "!ndcFile!"') DO SET /a "numberTime=%%h - 1"

IF !numberTime! LEQ 0 EXIT /b

rem Извлекаем строку перед временем и парсим ID платежа в памяти (без создания временных файлов)
SET "iterat=0"
FOR /f "usebackq delims=" %%i IN ("!ndcFile!") DO (
  SET /a "iterat+=1"
  IF !iterat! EQU !numberTime! (
    SET "rawVar=%%i"
    SET "rawVar=!rawVar:~0,-10!"
    FOR /f "tokens=2 delims=p" %%k IN ("!rawVar!") DO (
        FOR /f "tokens=1 delims=[" %%j IN ("%%k") DO SET "currentParametr=%%j"
    )
    EXIT /b
  )
)
EXIT /b

:: Запись в csv файл данных по операциям
:ProcessWriteToCsv
if not exist "%FILE_CSV%" echo Дата;Банкомат;Pan/Карта;Сумма;Тип Сбоя;Тип Операции > "%FILE_CSV%"

for /f "tokens=2 delims= " %%a in ('find "%STR_TERMINAL%" ^< "%FILE_TEMP_ERR%"') do set "NUMBER_TERMINAL=%%a"
for /f "tokens=2 delims=:" %%b in ('find "%STR_SUMM%" ^< "%FILE_TEMP_ERR%"') do set "CASH_RECEIVED=%%b"
for /f "tokens=2 delims=: " %%c in ('find "%STR_PAN_PREFIX%" ^< "%FILE_TEMP_ERR%"') do set "NUMBER_PAN=%%c"

set "NUMBER_STR="
for /f "tokens=1 delims=[]" %%d in ('find /n "%STR_START%" ^< "%FILE_TEMP_ERR%"') do (
  set "NUMBER_STR=%%d"
  goto :get_next
)

:get_next
if defined NUMBER_STR (
  set "TYPE_OPERATION=Внесение наличных"
  for /f "usebackq delims=" %%e in (`more +%NUMBER_STR% "%FILE_TEMP_ERR%"`) do (
    set "DATE_LINE=%%e"
    set "DATE_TRN=!DATE_LINE:~0,19!"
    goto :write_csv
  )
)

:write_csv
echo %DATE_TRN%;%NUMBER_TERMINAL%;%NUMBER_PAN%;%CASH_RECEIVED%;;%TYPE_OPERATION% >> "%FILE_CSV%"
exit /b

exit /b
