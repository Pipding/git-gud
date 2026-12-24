
  

# git-gud
Hey. Welcome to my collection of scripts and git aliases to make day-to-day git operations a little simpler.

All of the commands work on Windows. On Linux and macOS, only `git admit`, `git purge` and `git web` are available so far.
# Installation
Clone the repository or download [a release](https://github.com/Pipding/git-gud/releases).

**Windows:** Inside you'll find a "windows" folder containing an install file. Run this from your command line of choice or by double-clicking the file.

**Linux and macOS:** Run `./unix/install.sh`.

***Note: This install script uses git so make sure you have git available from wherever it runs. If you're want to double click the file, this means having git in your PATH variable.***

# Commands

## git admit
A combination of `git add .` and `git commit -am ""`
This command adds all untracked files and commits them.

Example:

    git admit "Initial commit"

## git purge
Deletes local branches that have nothing left to merge. It fetches from `origin`, lists the branches it would delete, and only deletes them if you answer `y`.

A branch is deleted if all of its changes are already in the remote's default branch (e.g. `main` or `master`). That includes:

 - Branches that were merged, squash merged or rebase merged
 - Branches with no changes of their own, **even if you never pushed them**

It never deletes the default branch, or any branch that's currently checked out (including in another worktree).

If a branch has been deleted from the remote but its changes can't be found in the default branch, it's kept and listed so you can check it yourself. This can happen when a PR was closed without merging, when you have unpushed commits, or when the changes were altered during the merge.

## git switch
A combination of `git branch` and `git checkout`
This command creates a new branch and checks it out.
Example:

    git switch add_linux_support

  

## git switchup
This is the git switch command but it also runs `git push --set-upstream origin branch_name` because let's be honest who bothers to remember that syntax?

Example:

    git switchup add_linux_support

## git web
Opens the remote of your current repo in your default web browser.
