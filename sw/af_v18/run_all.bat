@echo off
rem ===========================================================================
rem run_all.bat - AFib accelerator + NEORV32 on Basys 3 (bundle af_v18)
rem   1. scripts\run_cosim.tcl : full-SoC co-simulation in xsim (must PASS)
rem   2. scripts\build.tcl     : synthesis, implementation, bitstream
rem Run from a normal Command Prompt (cmd.exe). Vivado is taken from PATH, or
rem from %XILINX_VIVADO%, or from the newest C:\Xilinx\Vivado\<version>.
rem Optional argument: "full" (32 windows) or "uart115k" (1 window at 115200).
rem Each stage is accepted only if Vivado returned 0 AND its status file
rem (reports\cosim_status.txt / reports\build_status.txt) says PASS.
rem ===========================================================================
setlocal EnableExtensions
cd /d "%~dp0"

set "VIV="
where vivado.bat >nul 2>nul && set "VIV=vivado.bat"
if not defined VIV if defined XILINX_VIVADO if exist "%XILINX_VIVADO%\bin\vivado.bat" set "VIV=%XILINX_VIVADO%\bin\vivado.bat"
if not defined VIV for /d %%D in (C:\Xilinx\Vivado\*) do if exist "%%D\bin\vivado.bat" set "VIV=%%D\bin\vivado.bat"
if not defined VIV (
  echo ERROR: Vivado not found. Run C:\Xilinx\Vivado\^<version^>\settings64.bat first.
  exit /b 2
)
echo Using Vivado: %VIV%

if not exist reports mkdir reports
if exist reports\cosim_status.txt del /q reports\cosim_status.txt
if exist reports\build_status.txt del /q reports\build_status.txt
if exist build\impl\soc_top.bit del /q build\impl\soc_top.bit
set "MODE=quick"
if /i "%~1"=="full" set "MODE=full"
if /i "%~1"=="uart115k" set "MODE=uart115k"
echo Co-simulation mode: %MODE%

echo.
echo ===== [1/2] Co-simulation (xsim) =====
call "%VIV%" -mode batch -nojournal -log reports\vivado_cosim.log -source scripts\run_cosim.tcl -tclargs %MODE%
set "RC=%ERRORLEVEL%"
findstr /b /c:"PASS" reports\cosim_status.txt >nul 2>nul || set "RC=1"
if not "%RC%"=="0" (
  echo.
  echo *** CO-SIMULATION FAILED - build NOT started. See reports\cosim_simulate_%MODE%.log and reports\cosim_uart0_%MODE%.log
  exit /b 1
)
echo Co-simulation PASS.

echo.
echo ===== [2/2] Build (synthesis, implementation, bitstream) =====
call "%VIV%" -mode batch -nojournal -log reports\vivado_build.log -source scripts\build.tcl
set "RC=%ERRORLEVEL%"
findstr /b /c:"PASS" reports\build_status.txt >nul 2>nul || set "RC=1"
if not exist build\impl\soc_top.bit set "RC=1"
if not "%RC%"=="0" (
  echo.
  echo *** BUILD FAILED. See reports\vivado_build.log and reports\timing_summary.rpt
  exit /b 1
)

echo.
echo ===== DONE: build\impl\soc_top.bit =====
echo Program the board with:  "%VIV%" -mode batch -source scripts\program.tcl
exit /b 0
