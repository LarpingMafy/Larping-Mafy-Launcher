@echo off
setlocal
cd /d "%~dp0"
where cl.exe >nul 2>&1 || (echo Run this from an x64 Native Tools Command Prompt for Visual Studio. & exit /b 1)
where rc.exe >nul 2>&1 || (echo Windows SDK resource compiler is required. & exit /b 1)
rc.exe /nologo /fo bootstrap.res bootstrap.rc || exit /b 1
cl.exe /nologo /c /TC /O2 /GS- /Zl /Fo:bootstrap.obj bootstrap.c || exit /b 1
link.exe /nologo /NODEFAULTLIB /MACHINE:X64 /SUBSYSTEM:WINDOWS /ENTRY:entry /OUT:"..\Larping Mafy Launcher.exe" bootstrap.obj bootstrap.res kernel32.lib user32.lib || exit /b 1
echo Built ..\Larping Mafy Launcher.exe
