@echo off
setlocal DisableDelayedExpansion

REM git purge: delete local branches whose changes are already in the remote's
REM default branch, including branches with no changes of their own

echo Fetching from origin
git fetch --prune origin
if errorlevel 1 exit /b 1

REM origin/HEAD is missing in some clones, and dangles if the default was renamed
git rev-parse --verify --quiet refs/remotes/origin/HEAD >nul
if not errorlevel 1 goto :findDefault
git remote set-head origin --auto >nul
if errorlevel 1 exit /b 1

:findDefault
set "default="
for /f "delims=" %%D in ('git symbolic-ref refs/remotes/origin/HEAD') do set "default=%%D"
if not defined default exit /b 1
set "defaultName=%default:refs/remotes/origin/=%"

set "tmpBase=%TEMP%\git-purge-%RANDOM%%RANDOM%"
set "branches=%tmpBase%-branches.txt"
set "merged=%tmpBase%-merged.txt"
set "unconfirmed=%tmpBase%-unconfirmed.txt"
set "cherry=%tmpBase%-cherry.txt"
type nul >"%merged%"
type nul >"%unconfirmed%"

REM List "<gone|live> <branch>", leaving out branches checked out in any worktree
git for-each-ref --format="%%(if)%%(worktreepath)%%(then)%%(else)%%(if:equals=[gone])%%(upstream:track)%%(then)gone%%(else)live%%(end) %%(refname:lstrip=2)%%(end)" refs/heads >"%branches%"
if errorlevel 1 (
    call :cleanup
    exit /b 1
)

for /f "usebackq tokens=1,*" %%A in ("%branches%") do (
    set "state=%%A"
    set "branch=%%B"
    call :classify
)

for %%F in ("%unconfirmed%") do if %%~zF GTR 0 (
    echo.
    echo Keeping these branches. They're gone from the remote but may have unmerged work:
    for /f "usebackq delims=" %%B in ("%unconfirmed%") do echo   %%B
)

echo.
for %%F in ("%merged%") do if %%~zF EQU 0 (
    echo No branches to delete
    call :cleanup
    exit /b 0
)

echo These branches have no changes that aren't in origin/%defaultName%:
for /f "usebackq delims=" %%B in ("%merged%") do echo   %%B
echo.
set "answer="
set /P "answer=Delete them? [y/N] "
if /I not "%answer%"=="y" (
    echo Nothing deleted
    call :cleanup
    exit /b 0
)

set "result=0"
for /f "usebackq delims=" %%B in ("%merged%") do (
    git branch -D -- "%%B"
    if errorlevel 1 set "result=1"
)
call :cleanup
exit /b %result%


REM Add %branch% to the merged or unconfirmed list, if it belongs in either
:classify
if "%branch%"=="%defaultName%" exit /b 0
call :isMerged
if not errorlevel 1 (
    for %%B in ("%branch%") do >>"%merged%" echo(%%~B
    exit /b 0
)
if "%state%"=="gone" for %%B in ("%branch%") do >>"%unconfirmed%" echo(%%~B
exit /b 0


REM Exit code 0 if every change on %branch% is already in %default%
:isMerged
set "ref=refs/heads/%branch%"

REM Regular merges, fast-forwards and branches with no commits of their own
git merge-base --is-ancestor "%ref%" "%default%"
if not errorlevel 1 exit /b 0

REM Squash merges: squash the branch into a temporary commit and look for the
REM same patch in the default branch
set "base="
for /f %%H in ('git merge-base "%default%" "%ref%"') do set "base=%%H"
if not defined base exit /b 1
set "squashed="
for /f %%H in ('git -c user.name^=git-purge -c user.email^=git-purge@localhost commit-tree "%ref%^{tree}" -p %base% -m "git purge"') do set "squashed=%%H"
if not defined squashed exit /b 1
git cherry "%default%" %squashed% >"%cherry%"
if errorlevel 1 exit /b 1
findstr /b /c:"-" "%cherry%" >nul
if not errorlevel 1 exit /b 0

REM Rebase merges: look for each commit's patch in the default branch. This
REM check ignores merge commits, so don't trust it if the branch has any.
git rev-list --merges "%default%..%ref%" >"%cherry%"
if errorlevel 1 exit /b 1
for %%F in ("%cherry%") do if %%~zF GTR 0 exit /b 1
git cherry "%default%" "%ref%" >"%cherry%"
if errorlevel 1 exit /b 1
for %%F in ("%cherry%") do if %%~zF EQU 0 exit /b 1
findstr /b /c:"+" "%cherry%" >nul
if errorlevel 1 exit /b 0
exit /b 1


:cleanup
del "%branches%" "%merged%" "%unconfirmed%" "%cherry%" 2>nul
exit /b 0
