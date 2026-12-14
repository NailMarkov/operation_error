@echo off

:: ========================================================================
::
:: НАЗВАНИЕ:    settings.cmd
:: ОПИСАНИЕ:    Создание переменных для дальнейшего использования в скриптах.
:: АВТОР:       Наиль Марков
:: ВЕРСИЯ:      2.0 (07.07.2026)
:: 
:: ОПИСАНИЕ:    Основной файл конфигурации. Применяется на всем этапе запуска 
::              скриптов.
::
:: ========================================================================

:: ==== Пути ===
set "DIR_CURRENT=D:\cmd\operation_error"
set "DIR_ARCHIVE=%DIR_CURRENT%\archive"
set "DIR_CONFIG=%DIR_CURRENT%\config"
set "DIR_DATA=%DIR_CURRENT%\data"
set "DIR_FILES=%DIR_CURRENT%\files"
set "DIR_LOGS=%DIR_CURRENT%\logs"
set "DIR_SCRIPTS=%DIR_CURRENT%\scripts"
set "DIR_TEMP=%DIR_DATA%\temp"
set "DIR_UTILS=%DIR_CURRENT%\utils"
set "DIR_TO_CHECK=%DIR_FILES%"

:: ==== ФАЙЛЫ ====
:: ==== cmd ====
set "FILE_CMD_CONFIG=%DIR_CONFIG%\settings.cmd"
set "FILE_CMD_CASHIN_TRN=%DIR_SCRIPTS%\cash_in_trn.cmd"

:: ==== txt ====
set "FILE_CONCLUSIONS=%DIR_DATA%\conclusions.txt"
set "FILE_CONCLUSIONS_OLD=%DIR_ARCHIVE%\conclusions_old.txt"
set "FILE_CONCLUSIONS_TEMP=%DIR_TEMP%\conclusions_temp.txt"
set "FILE_ALL_OPERATIONS=%DIR_DATA%\all_operations.txt"
set "FILE_TEMP_TRN=%DIR_TEMP%\trn_file.txt"
set "FILE_TEMP_ERR=%DIR_TEMP%\error.txt"

:: ==== csv ====
set "FILE_CSV=%DIR_DATA%\data_operations.csv"

:: ==== Шаблоны ====
set "DIR_FOLDER_MAP=cash_in_error=cash_in_error.cmd"
set "FOLDERS=PRJ NDC"
set "STR_START== START DEPOSIT TRN = "
set "STR_SUMM=ПРИНЯТО НАЛИЧНЫМИ:"

:: ==== Строки ====
set "STR_TERMINAL=ТЕРМИНАЛ:             "
set "EXCLUDE_CHARS=[ TOTAL * \n"
set "STR_OP_ABORTED=О П Е Р А Ц И Я     П Р Е К Р А Щ Е Н А "
set "STR_CLIENT_NDC=      К Л И Е Н Т     <   N D C > "
SET "STR_PAN_PREFIX=PAN: "
SET "STR_PAN_PAYMENT=PAN: 995000######0000"
SET "STR_PAY_ID_PREFIX=Платеж ID: "
SET "STR_SEPARATOR=++++++++++++++++++++++++++++++++++++++++"
