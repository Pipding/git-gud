@echo off

git --version

if not errorlevel 1 (
    rem Clean up the switch command installed by older versions
    if exist c:\git-gud\switch.bat del c:\git-gud\switch.bat
    git config --global --unset alias.switch git-gud

    echo Copying commands to install directory

    xcopy /s .\commands c:\git-gud\

    echo Creating git aliases

    for /f %%f in ('dir /b c:\git-gud') do (
        git config --global alias.%%~nf !'C:\git-gud\%%~nf.bat'
        @echo Added git %%~nf
    )
    pause
) else (
    echo Git doesn't appear to be available
    echo Try adding git to your PATH variable or running this command from the location where you normally use git
    pause
)