# Registers the "AlbaTracker" scheduled task: start server.js when the current user logs on.
# Run once per PC (task settings live in Windows, not in git). Preview only: add -WhatIf
# Remove: Unregister-ScheduledTask -TaskName AlbaTracker
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'node not found. Install Node.js, then open a new terminal.' }
# fnm puts a temporary per-terminal path on PATH, so resolve the permanent node.exe
$node = & node -p "require('fs').realpathSync(process.execPath)"
if (-not $node -or -not (Test-Path -LiteralPath $node)) { throw "Could not resolve node.exe: $node" }

if ($PSCmdlet.ShouldProcess("$node server.js in $PSScriptRoot", 'Register scheduled task AlbaTracker')) {
    $user = "$env:USERDOMAIN\$env:USERNAME"
    Register-ScheduledTask -TaskName 'AlbaTracker' -Force `
        -Trigger (New-ScheduledTaskTrigger -AtLogOn -User $user) `
        -Action (New-ScheduledTaskAction -Execute $node -Argument 'server.js' -WorkingDirectory $PSScriptRoot) `
        -Settings (New-ScheduledTaskSettingsSet -ExecutionTimeLimit 0 -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)) | Out-Null
    'AlbaTracker registered. Start now: Start-ScheduledTask -TaskName AlbaTracker'
}
