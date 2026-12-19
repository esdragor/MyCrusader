# sleep_loop_check.ps1 : flags wait loops (Start-Sleep / Wait-Process inside a loop) in the tool scripts of Tools\AutoJourney (prio:314, axe 14).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>] [-Dir <folder to scan>] [-AllowFile <file>]   (exit 1 on any flag)
# STUB (red commit): compiles, scans nothing, always PASS. The real check comes in the next commit.
param([string] $Root = '', [string] $Dir = '', [string] $AllowFile = '')
Write-Output 'PASS sleep_loop_check (stub)'
exit 0
