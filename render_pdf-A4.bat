@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call quarto render --to typst --profile A4
if errorlevel 1 goto fallo
if not exist "_A4" mkdir "_A4"
move /y "_pdf_tmp\introduccion-tecnologia-quesera-A4.pdf" "_A4\" >nul
if errorlevel 1 goto ocupado
rmdir /s /q "_pdf_tmp"
echo.
echo Listo: _A4\introduccion-tecnologia-quesera-A4.pdf
goto fin

:ocupado
echo.
echo No se ha podido guardar el PDF. Si lo tiene abierto, cierrelo y repita.
goto fin

:fallo
echo.
echo Se ha producido un error.

:fin
pause
