@REM  rem ******************************************
@REM  rem ***  Версия: 1.0.1                     ***
@REM  rem ***  Дата изменения: 23.05.2022        ***
@REM  rem ***  Автор: Наиль Марков               ***
@REM  rem ***  Почта: NMarkov@mtsbank.ru         ***
@REM  rem ***  Описание: Поиск и запись          ***
@REM  rem ***   информации о сбое в файл         ***
@REM  rem ******************************************

@REM  @ECHO OFF

@REM  Setlocal EnableExtensions
@REM  SetLocal EnableDelayedExpansion
@REM  CHCP 1251

@REM  rem "Переход в директорию с файлом"

@REM  CD "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\In"

@REM  rem "Создание переменной с текущей датой"

@REM  SET year=%date:~-4%
@REM  SET month=%date:~3,2%
@REM  SET day=%date:~0,2%
@REM  SET currentDate=%year%%month%%day%

@REM  @rem set currentDate=20231011
@REM  rem "Создание переменных и путей для файлов"

@REM  SET allFiles=*_%currentDate%.PRJ
@REM  SET tmpFile=trn_file.txt
@REM  SET allOperations="C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\TXT\%date%_all_error.txt"
@REM  SET tmpFileErrors=error.txt
@REM  SET tmpVar=tmp_variable.txt
@REM  SET tmpStr=tmp_sting.txt

@REM  rem  "Перемещение файлов и переход во временную директорию для анализа"

@REM  MOVE "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\In\%allFiles%" "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\In\Tmp"
@REM  CD "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\In\Tmp"

@REM  rem "Перебор файлов."

@REM  FOR %%a IN (%allFiles%) DO (

@REM      rem "Запись в файл нужной информации"

@REM      FINDSTR /v "[ TOTAL * \n" %%a > %tmpFile%
@REM      FOR /f "tokens=*" %%b IN (' FIND /n "О П Е Р А Ц И Я     П Р Е К Р А Щ Е Н А " %tmpFile%') DO SET endTrnz=%%b
@REM      SET endLine=!endTrnz:~1,-41!
@REM      FOR /f "tokens=*" %%c IN (' FIND /n "      К Л И Е Н Т     <   N D C > " %tmpFile%') DO (
@REM          SET startLine=%%c
@REM          SET currentLine=!startLine:~1,-35!
@REM              IF !currentLine! LSS !endLine! SET newLine=!startLine!
@REM              SET /a start=!newLine:~1,-35!-1
@REM      )
@REM      FOR /f "tokens=*" %%d IN (' FIND "ТЕРМИНАЛ:" ^<%tmpFile%') DO SET numDevice=%%d
@REM      SET numDevice=!numDevice:~22,-10!
@REM      SET ndc="C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\!numDevice!_!currentDate!.ndc"
@REM      SET cashPay=0
@REM      FOR /f "tokens=*" %%e IN (' FIND /n "PAN: " ^<%tmpFile%') DO SET cashPay=%%e
@REM      SET finish=!cashPay:~1,-22!
    
@REM      call:A1
@REM      call "C:\ProgramData\Wincor Nixdorf\Proview\Download\__markov\Bat_files\in_tran.bat"
@REM      DEL %tmpFileErrors%
@REM  )

@REM  COPY "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs\In\Tmp\%allFiles%" "C:\ProgramData\Wincor Nixdorf\Proview\Upload\LOGS\Logs"
@REM  DEL %allFiles% %tmpFile%
@REM  EXIT /b

@REM  :A1
@REM  rem "Запись сбойной операции в общий файл"

@REM  ECHO ++++++++++++++++++++++++++++++++++++++++ >> %tmpFileErrors%
@REM  FOR /f "skip=%start% tokens=*" %%f IN (%tmpFile%) DO ECHO %%f >> %tmpFileErrors%

@REM  rem "Поиск идентификатора платежа в файле .NDC"

@REM  IF %start% LSS %finish% (
@REM  	call:A2
@REM  )

@REM  SET count=0
@REM  FOR /f "tokens=*" %%k IN (' FIND /n "О П Е Р А Ц И Я     П Р Е К Р А Щ Е Н А " %tmpFileErrors%') DO SET endTrnz=%%k
@REM  SET endLine=!endTrnz:~1,-42!
@REM  SET /a endLine=!endLine!+4
@REM  FOR /f "tokens=*" %%l IN (' FIND /n "PAN: 995000######0000" ^<%tmpFileErrors%') DO SET payment=%%l
@REM  SET payment=!payment:~1,-23!
@REM  SET card1=Платеж ID: !currentParametr!
@REM  FOR /f "delims=" %%m IN (%tmpFileErrors%) DO (
@REM      SET /a count=!count!+1
@REM      ECHO %%m >> %allOperations%
@REM      IF !count! == !payment! ECHO !card1! >> %allOperations%
@REM      IF !count! == !endLine! EXIT /b
@REM  )

@REM  :A2

@REM  FOR /f "tokens=*" %%g IN (' FIND "!year!." ^<%tmpFileErrors%') DO SET time=%%g
@REM  SET trnzTime=!time:~0,-9!
@REM  FOR /f "tokens=*" %%h IN (' FIND /n "!trnzTime!" ^<!ndc!') DO SET time=%%h
@REM  SET /a numberTime=!time:~1,-442!-1
@REM  SET iterat=0
@REM  FOR /f "usebackq delims=" %%i IN (!ndc!) DO (
@REM      SET /a iterat+=1
@REM      IF !iterat! == !numberTime! (
@REM          SET Var=%%i
@REM          SET currentVar=!Var:~0,-10!
@REM          ECHO !currentVar! > !tmpStr!
@REM          FOR /f "delims=p tokens=2" %%k IN (!tmpStr!) do set current1=%%k
@REM          ECHO !current1! >!tmpVar!
@REM          FOR /f "delims=[ tokens=1" %%j IN (!tmpVar!) DO SET currentParametr=%%j
@REM          EXIT /b
@REM      )
@REM  )