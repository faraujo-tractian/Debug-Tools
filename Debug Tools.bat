@echo off
setlocal ENABLEEXTENSIONS
title Debug Tools - Tractian

REM ===================== CONFIG PADRAO =====================
set "BAUDRATE=3000000"
set "PIO_CMD=py -m platformio"
set "ESPEFUSE_CMD="
set "SCRIPTS_SYS="
set "SCRIPTS_USER="

REM ===================== ENTRADA =====================
:main
goto menu_teste

REM ===================== BANNERS / UTIL =====================
:banner
cls
echo(============================================================
echo(
echo(  _______ _____            _____ _______ _____          _   _
echo( ^|__   __^|  __ \     /\   / ____^|__   __^|_   _^|   /\   ^| \ ^| ^|
echo(    ^| ^|  ^| ^|__) ^|   /  \ ^| ^|       ^| ^|    ^| ^|    /  \  ^|  \^| ^|
echo(    ^| ^|  ^|  _  /   / /\ \^| ^|       ^| ^|    ^| ^|   / /\ \ ^| . ` ^|
echo(    ^| ^|  ^| ^| \ \  / ____ \ ^|____   ^| ^|   _^| ^|_ / ____ \^| ^|\  ^|
echo(    ^|_^|  ^|_^|  \_\/_/    \_\_____^|  ^|_^|  ^|_____/_/    \_\_^| \_^|
echo(
echo(============================================================
echo.
goto :eof


:hr
echo(------------------------------------------------------------
goto :eof

REM ===================== LISTAGEM / INPUT =====================
:listar_portas
call :hr
echo Portas COM disponiveis:
call :hr
mode | findstr /R "COM[0-9][0-9]*:"
echo.
goto :eof

:perguntar_porta
set "port="
set /p "port=Digite a porta (ex.: COM17): "
if not defined port goto perguntar_porta_vazio
mode | findstr /R "COM[0-9][0-9]*:" | findstr /I /C:"%port%:" >nul
if errorlevel 1 goto perguntar_porta_nao_achou
goto :eof

:perguntar_porta_vazio
echo AVISO: Porta nao pode ficar em branco.
echo.
goto perguntar_porta

:perguntar_porta_nao_achou
echo ERRO: Porta %port% nao encontrada. Tente novamente.
echo.
goto perguntar_porta

REM ===================== POS-EXECUCAO =====================
:pos_execucao
echo.
call :hr
echo O que voce deseja fazer agora?
call :hr
echo  [1] Repetir o MESMO teste
echo  [2] Voltar ao MENU PRINCIPAL
echo  [3] Sair
echo.
set "opcaoPos="
set /p "opcaoPos=Escolha (1/2/3): "
if "%opcaoPos%"=="1" set "acao=repeat" & goto after_choice
if "%opcaoPos%"=="2" set "acao=menu"   & goto after_choice
if "%opcaoPos%"=="3" set "acao=exit"   & goto after_choice
echo AVISO: Opcao invalida.
echo.
goto pos_execucao

:after_choice
if "%acao%"=="repeat"  goto executar_teste
if "%acao%"=="menu"    goto menu_teste
if "%acao%"=="exit"    goto fim
goto pos_execucao

REM ===================== RESOLVERS (sem PATH) =====================
:resolve_scripts_dirs
py -c "import sysconfig; print(sysconfig.get_paths().get('scripts',''))" > tmp_sys.txt 2>nul
set /p SCRIPTS_SYS=<tmp_sys.txt
del tmp_sys.txt 2>nul
py -c "import site,os; print(os.path.join(site.getuserbase(),'Scripts'))" > tmp_user.txt 2>nul
set /p SCRIPTS_USER=<tmp_user.txt
del tmp_user.txt 2>nul
goto :eof

:resolve_espefuse
set "ESPEFUSE_CMD="
rem Scripts do sistema
if defined SCRIPTS_SYS (
  if exist "%SCRIPTS_SYS%\espefuse.exe"       set "ESPEFUSE_CMD=%SCRIPTS_SYS%\espefuse.exe"
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_SYS%\espefuse-script.py" set "ESPEFUSE_CMD=py ""%SCRIPTS_SYS%\espefuse-script.py"""
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_SYS%\espefuse.py"        set "ESPEFUSE_CMD=py ""%SCRIPTS_SYS%\espefuse.py"""
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_SYS%\espefuse"           set "ESPEFUSE_CMD=%SCRIPTS_SYS%\espefuse"
)
rem Scripts do usuario
if not defined ESPEFUSE_CMD if defined SCRIPTS_USER (
  if exist "%SCRIPTS_USER%\espefuse.exe"       set "ESPEFUSE_CMD=%SCRIPTS_USER%\espefuse.exe"
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_USER%\espefuse-script.py" set "ESPEFUSE_CMD=py ""%SCRIPTS_USER%\espefuse-script.py"""
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_USER%\espefuse.py"        set "ESPEFUSE_CMD=py ""%SCRIPTS_USER%\espefuse.py"""
  if not defined ESPEFUSE_CMD if exist "%SCRIPTS_USER%\espefuse"           set "ESPEFUSE_CMD=%SCRIPTS_USER%\espefuse"
)
rem Fallback modulo
if not defined ESPEFUSE_CMD (
  py -m espefuse --help >nul 2>nul
  if not errorlevel 1 set "ESPEFUSE_CMD=py -m espefuse"
)
if not defined ESPEFUSE_CMD (
  py -m esptool.espefuse --help >nul 2>nul
  if not errorlevel 1 set "ESPEFUSE_CMD=py -m esptool.espefuse"
)
goto :eof

REM ===================== CONFIGURACOES =====================
:menu_config
call :banner
echo CONFIGURACOES
call :hr
echo  [1] Baudrate
echo  [2] Verificar/instalar dependencias
echo  [3] Voltar ao MENU PRINCIPAL
call :hr
set "CFG="
set /p "CFG=Digite 1, 2 ou 3: "
if "%CFG%"=="1" goto menu_baud
if "%CFG%"=="2" goto check_deps
if "%CFG%"=="3" goto menu_teste
echo AVISO: Opcao invalida.
echo.
goto menu_config

:menu_baud
call :banner
echo BAUDRATE  (atual: %BAUDRATE%)
call :hr
echo  [1] Alterar baudrate (livre)
echo  [2] Perfis predefinidos (115200 / 3000000)
echo  [3] Resetar baudrate (3000000)
echo  [4] Voltar
call :hr
set "BSEL="
set /p "BSEL=Digite 1, 2, 3 ou 4: "
if "%BSEL%"=="1" goto cfg_baud_livre
if "%BSEL%"=="2" goto cfg_baud_profiles
if "%BSEL%"=="3" goto cfg_reset
if "%BSEL%"=="4" goto menu_config
echo AVISO: Opcao invalida.
echo.
goto menu_baud

:cfg_baud_livre
set "NEWB="
set /p "NEWB=Novo baudrate (apenas numeros, ex.: 115200): "
if not defined NEWB (
  echo AVISO: Valor vazio.
  echo.
  goto cfg_baud_livre
)
echo %NEWB%| findstr /R "^[0-9][0-9]*$" >nul
if errorlevel 1 (
  echo ERRO: Valor invalido. Use apenas numeros.
  echo.
  goto cfg_baud_livre
)
set "BAUDRATE=%NEWB%"
echo OK: Baudrate atualizado para %BAUDRATE%.
echo.
goto menu_baud

:cfg_baud_profiles
echo.
call :hr
echo Selecione um perfil de baud:
call :hr
echo  [1] 115200   (comunicacao ESP)
echo  [2] 3000000  (comunicacao firmware)
echo  [3] Voltar
call :hr
set "PSEL="
set /p "PSEL=Escolha (1/2/3): "
if "%PSEL%"=="1" set "BAUDRATE=115200"  & echo OK: Baudrate=115200  & echo. & goto menu_baud
if "%PSEL%"=="2" set "BAUDRATE=3000000" & echo OK: Baudrate=3000000 & echo. & goto menu_baud
if "%PSEL%"=="3" goto menu_baud
echo AVISO: Opcao invalida.
echo.
goto cfg_baud_profiles

:cfg_reset
set "BAUDRATE=3000000"
echo OK: Baudrate resetado para %BAUDRATE%.
echo.
goto menu_baud

:check_deps
call :banner
echo VERIFICAR / INSTALAR DEPENDENCIAS
call :hr

where py >nul 2>nul
if errorlevel 1 (
  echo ERRO: Python launcher 'py' nao encontrado.
  echo Baixe/instale em: https://www.python.org/downloads/
  start "" https://www.python.org/downloads/
  echo.
) else (
  py -V
)

echo.
echo Checando PlatformIO (pip)...
py -m pip show platformio >nul 2>nul
if errorlevel 1 (
  echo PlatformIO nao encontrado. Deseja instalar agora? [S/N]
  set "ans_pio="
  set /p "ans_pio=Escolha: "
  if /I "%ans_pio%"=="S" (
    py -m pip install --user --upgrade pip
    py -m pip install --user platformio
  ) else (
    echo AVISO: sem PlatformIO, a LEITURA SERIAL nao funcionara.
  )
) else (
  echo PlatformIO OK.
)

echo.
echo Checando espefuse (via esptool)...
call :resolve_scripts_dirs
call :resolve_espefuse
if defined ESPEFUSE_CMD (
  echo espefuse OK: %ESPEFUSE_CMD%
) else (
  echo 'espefuse' nao encontrado. Deseja instalar/atualizar 'esptool'? [S/N]
  set "ans_espf="
  set /p "ans_espf=Escolha: "
  if /I "%ans_espf%"=="S" (
    py -m pip install --user --upgrade esptool
    call :resolve_scripts_dirs
    call :resolve_espefuse
    if defined ESPEFUSE_CMD (
      echo espefuse OK: %ESPEFUSE_CMD%
    ) else (
      echo AVISO: espefuse ainda indisponivel.
    )
  ) else (
    echo AVISO: sem espefuse, a verificacao de Acess Key nao funcionara.
  )
)

echo.
pause
goto menu_config

REM ===================== MENU PRINCIPAL =====================
:menu_teste
call :banner
echo Selecione a operacao:
call :hr
echo  [1] LEITURA SERIAL        (py -m platformio device monitor)   (baud: %BAUDRATE%)
echo  [2] VERIFICACAO ACESS KEY (espefuse -- summary)
echo  [3] CONFIGURACOES
echo  [4] SAIR
call :hr
set "TESTE_ATUAL="
set /p "TESTE_ATUAL=Digite 1, 2, 3 ou 4: "
if "%TESTE_ATUAL%"=="1" goto preparar_leitura
if "%TESTE_ATUAL%"=="2" goto preparar_acesskey
if "%TESTE_ATUAL%"=="3" goto menu_config
if "%TESTE_ATUAL%"=="4" goto fim
echo AVISO: Opcao invalida.
echo.
goto menu_teste

REM ===================== PREPARO E EXECUCAO =====================
:preparar_leitura
call :banner
echo LEITURA SERIAL  (baud: %BAUDRATE%)
call :listar_portas
call :perguntar_porta
set "COMANDO_TIPO=SERIAL"
goto executar_teste

:preparar_acesskey
call :banner
echo VERIFICACAO ACESS KEY
call :listar_portas
call :perguntar_porta
set "COMANDO_TIPO=ACESSKEY"
goto executar_teste

:executar_teste
if /I "%COMANDO_TIPO%"=="SERIAL"   goto run_serial
if /I "%COMANDO_TIPO%"=="ACESSKEY" goto run_acesskey
echo AVISO: Tipo desconhecido. Retornando ao menu...
timeout /t 2 >nul
goto menu_teste

:run_serial
py -m pip show platformio >nul 2>nul
if errorlevel 1 (
  echo.
  echo ERRO: PlatformIO nao encontrado. Va em CONFIGURACOES > Verificar/instalar dependencias.
  echo.
  goto pos_execucao
)
echo.
call :hr
echo Executando: %PIO_CMD% device monitor -b %BAUDRATE% -p %port%
call :hr
echo Dica: CTRL+C encerra o monitor e volta ao menu.
echo.
%PIO_CMD% device monitor -b %BAUDRATE% -p %port%
echo.
goto pos_execucao

:run_acesskey
if not defined ESPEFUSE_CMD (
  call :resolve_scripts_dirs
  call :resolve_espefuse
)
if not defined ESPEFUSE_CMD (
  echo.
  echo ERRO: espefuse indisponivel. Va em CONFIGURACOES > Verificar/instalar dependencias.
  echo.
  goto pos_execucao
)
echo.
call :hr
echo Executando: %ESPEFUSE_CMD% --port "%port%" summary
call :hr
%ESPEFUSE_CMD% --port "%port%" summary
echo.
goto pos_execucao

REM ===================== FIM =====================
:fim
echo Encerrando...
timeout /t 1 >nul
endlocal
exit /b 0
