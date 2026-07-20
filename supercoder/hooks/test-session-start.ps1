$ErrorActionPreference = 'Stop'

$pluginRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$hooksPath = Join-Path $pluginRoot 'hooks\hooks.json'
$hooks = Get-Content -LiteralPath $hooksPath -Raw -Encoding utf8 | ConvertFrom-Json

$actualCommand = $hooks.hooks.SessionStart[0].hooks[0].commandWindows
$expectedCommand = 'cmd.exe /d /c node "%PLUGIN_ROOT%\hooks\session-start.js"'

if ($actualCommand -ne $expectedCommand) {
    throw "Unexpected commandWindows: $actualCommand"
}

$previousPluginRoot = $env:PLUGIN_ROOT

try {
    $env:PLUGIN_ROOT = $pluginRoot
    $output = cmd.exe /d /c node "%PLUGIN_ROOT%\hooks\session-start.js"

    if ($LASTEXITCODE -ne 0) {
        throw "SessionStart hook exited with code $LASTEXITCODE"
    }

    $payload = $output | ConvertFrom-Json

    if ($payload.hookSpecificOutput.hookEventName -ne 'SessionStart') {
        throw 'SessionStart hook returned an unexpected event name.'
    }

    if (-not $payload.hookSpecificOutput.additionalContext.Contains('using-supercoder')) {
        throw 'SessionStart hook output does not reference the Supercoder entry skill.'
    }

    Write-Output 'SESSION_START_WINDOWS=PASS'
}
finally {
    if ($null -eq $previousPluginRoot) {
        Remove-Item Env:PLUGIN_ROOT -ErrorAction SilentlyContinue
    }
    else {
        $env:PLUGIN_ROOT = $previousPluginRoot
    }
}
