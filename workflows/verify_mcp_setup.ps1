$ErrorActionPreference = "Continue"
$root = $PSScriptRoot  # auto-detect project root from script location
$reportDir = Join-Path $root "verification_reports"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$reportFile = Join-Path $reportDir "mcp_verification_$timestamp.txt"

$results = [System.Collections.Generic.List[string]]::new()
$overallFail = $false

function Add-Result([string]$status, [string]$message) {
    $line = "[$status] $message"
    $results.Add($line)
    if ($status -eq "FAIL") { $script:overallFail = $true }
}

function Check-Path([string]$path) {
    if (Test-Path $path) { Add-Result "PASS" "Exists: $path" }
    else { Add-Result "FAIL" "Missing: $path" }
}

$results.Add("=== MCP + Agent Verification ===")
$results.Add("Timestamp: $(Get-Date -Format o)")
$results.Add("Root: $root")
$results.Add("")

# PRE
$results.Add("=== PRE-VERIFICATION ===")
Check-Path "$root\AGENTS.md"
Check-Path "$root\.vscode\mcp.json"
Check-Path "$root\.vscode\mcp-servers\asset_library_server.py"
Check-Path "$root\.vscode\mcp-servers\knowledge_server.py"
Check-Path "$root\.vscode\mcp-servers\log_server.py"
Check-Path "$root\skills\omega-gdscript-expert\SKILL.md"
Check-Path "$root\skills\mcp-server-index\SKILL.md"
# Verify gopeak npm package is available
try {
    $gopeakVer = & npx -y gopeak --version 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) { Add-Result "PASS" "gopeak npm package available: $($gopeakVer.Trim())" }
    else { Add-Result "FAIL" "gopeak npm package not available" }
} catch {
    Add-Result "FAIL" "gopeak npm package check failed: $($_.Exception.Message)"
}

# JSON syntax
try {
    Get-Content "$root\.vscode\mcp.json" -Raw | ConvertFrom-Json | Out-Null
    Add-Result "PASS" "mcp.json is valid JSON"
} catch {
    Add-Result "FAIL" "mcp.json invalid JSON: $($_.Exception.Message)"
}

# command checks
foreach ($cmd in @("node","npm","npx","python")) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Add-Result "PASS" "Command found: $cmd"
    } else {
        Add-Result "FAIL" "Command missing: $cmd"
    }
}

if (Get-Command uv -ErrorAction SilentlyContinue) {
    Add-Result "PASS" "Command found: uv"
} else {
    Add-Result "WARN" "uv not found (ok if using project venv Python directly)"
}

# Python deps in venv
$py = "$root\.venv\Scripts\python.exe"
if (Test-Path $py) {
    $null = & $py -c "import fastmcp, httpx; print('ok')" 2>$null
    if ($LASTEXITCODE -eq 0) { Add-Result "PASS" "venv imports fastmcp + httpx" }
    else { Add-Result "FAIL" "venv import failed for fastmcp/httpx" }
} else {
    Add-Result "FAIL" "Missing venv python: $py"
}

# check optional doc indexes
foreach ($idx in @("$root\.rag\godot.json","$root\.rag\gdscript.json")) {
    if (Test-Path $idx) { Add-Result "PASS" "Documentation index found: $idx" }
    else { Add-Result "WARN" "Documentation index missing (run kscript index-docs): $idx" }
}

$results.Add("")
$results.Add("=== POST-VERIFICATION (runtime smoke) ===")

# Compile check
if (Test-Path $py) {
    & $py -m py_compile "$root\.vscode\mcp-servers\asset_library_server.py" "$root\.vscode\mcp-servers\knowledge_server.py" "$root\.vscode\mcp-servers\log_server.py" 2>$null
    if ($LASTEXITCODE -eq 0) { Add-Result "PASS" "Python MCP scripts compile" }
    else { Add-Result "FAIL" "Python MCP script compile failed" }

    # attempt a simple import of the new log_server to catch syntax/runtime errors
    & $py -c "import importlib.util, sys;\
spec = importlib.util.spec_from_file_location('log_server', r'$root\\.vscode\\mcp-servers\\log_server.py');\
mod = importlib.util.module_from_spec(spec);\
spec.loader.exec_module(mod);\
print('log_server imported OK')" 2>$null
    if ($LASTEXITCODE -eq 0) { Add-Result "PASS" "log_server.py can be imported" }
    else { Add-Result "FAIL" "log_server.py import failed" }
}

# MCP stdio note
Add-Result "PASS" "Custom MCP servers are stdio-based; compile/import validation is used as readiness check"

# skill list checks
try {
    $skillsOut = npx skills list -g 2>&1 | Out-String
    foreach ($s in @("mcp-builder","fastmcp","godot-best-practices","omega-gdscript-expert","mcp-server-index")) {
        if ($skillsOut -match [regex]::Escape($s)) { Add-Result "PASS" "Global skill listed: $s" }
        else { Add-Result "WARN" "Global skill not listed: $s" }
    }
} catch {
    Add-Result "WARN" "Could not run 'npx skills list -g'"
}

$results.Add("")
if ($overallFail) {
    $results.Add("OVERALL: FAIL")
    $exitCode = 1
} else {
    $results.Add("OVERALL: PASS (with possible WARN items)")
    $exitCode = 0
}

$results | Set-Content -Path $reportFile -Encoding UTF8
$results | ForEach-Object { Write-Host $_ }
Write-Host ""
Write-Host "Report written to: $reportFile"

exit $exitCode
