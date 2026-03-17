<#
.SYNOPSIS
    Godot Kit Installer — Windows PowerShell
.DESCRIPTION
    Installs Godot Kit skills, agents, MCP servers, and configs for your AI coding platform.
.PARAMETER Platform
    Target platform: claude-code, vscode, or antigravity
.PARAMETER GodotPath
    Path to your Godot executable
.PARAMETER ProjectRoot
    Project root directory (default: current directory)
.EXAMPLE
    .\install.ps1 -Platform vscode -GodotPath "C:\Godot\Godot_v4.3-stable_win64.exe"
#>
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("claude-code", "vscode", "antigravity")]
    [string]$Platform,

    [Parameter(Mandatory=$true)]
    [string]$GodotPath,

    [string]$ProjectRoot = "."
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ProjectRoot = (Resolve-Path $ProjectRoot).Path

Write-Host "=== Godot Kit Installer ===" -ForegroundColor Cyan
Write-Host "Platform:     $Platform"
Write-Host "Godot path:   $GodotPath"
Write-Host "Project root: $ProjectRoot"
Write-Host ""

# Determine paths by platform
switch ($Platform) {
    "claude-code" {
        $SkillDir = "$env:USERPROFILE\.claude\skills"
        $AgentDir = "$env:USERPROFILE\.claude\agents"
        $McpConfigSrc = "$ScriptDir\platforms\claude-code\.mcp.json"
        $McpConfigDst = "$ProjectRoot\.mcp.json"
        $PromptDir = "$ProjectRoot\.claude\prompts"
    }
    "vscode" {
        $SkillDir = "$env:USERPROFILE\.copilot\skills"
        $AgentDir = "$env:USERPROFILE\.copilot\agents"
        $McpConfigSrc = "$ScriptDir\platforms\vscode\mcp.json"
        $McpConfigDst = "$ProjectRoot\.vscode\mcp.json"
        $PromptDir = "$ProjectRoot\.github\prompts"
    }
    "antigravity" {
        $SkillDir = "$ProjectRoot\.antigravity\skills"
        $AgentDir = $null
        $McpConfigSrc = $null
        $McpConfigDst = $null
        $PromptDir = "$ProjectRoot\.antigravity\prompts"
    }
}

# 1. Install skills
Write-Host "[1/7] Installing skills..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $SkillDir -Force | Out-Null
if ($Platform -eq "antigravity") {
    Get-ChildItem -Path "$ScriptDir\skills" -Directory | ForEach-Object {
        Copy-Item "$($_.FullName)\SKILL.md" "$SkillDir\$($_.Name).md" -Force
    }
} else {
    Get-ChildItem -Path "$ScriptDir\skills" -Directory | ForEach-Object {
        Copy-Item $_.FullName "$SkillDir\$($_.Name)" -Recurse -Force
    }
}
Write-Host "  -> Skills installed to $SkillDir" -ForegroundColor Green

# 2. Install agents
Write-Host "[2/7] Installing agents..." -ForegroundColor Yellow
Copy-Item "$ScriptDir\agents\AGENTS.md" "$ProjectRoot\AGENTS.md" -Force
if ($AgentDir) {
    New-Item -ItemType Directory -Path $AgentDir -Force | Out-Null
    Copy-Item "$ScriptDir\agents\*.agent.md" $AgentDir -Force
    Write-Host "  -> Agents installed to $AgentDir" -ForegroundColor Green
} else {
    Write-Host "  -> AGENTS.md copied to project root" -ForegroundColor Green
}

# 3. Install MCP servers
Write-Host "[3/7] Installing MCP servers..." -ForegroundColor Yellow
$McpServerDir = "$ProjectRoot\.vscode\mcp-servers"
New-Item -ItemType Directory -Path $McpServerDir -Force | Out-Null
Copy-Item "$ScriptDir\mcp-servers\*.py" $McpServerDir -Force
Write-Host "  -> MCP servers installed to $McpServerDir" -ForegroundColor Green

# 4. Create Python venv
Write-Host "[4/7] Setting up Python virtual environment..." -ForegroundColor Yellow
$VenvDir = "$ProjectRoot\.venv"
if (-not (Test-Path $VenvDir)) {
    python -m venv $VenvDir
}
& "$VenvDir\Scripts\pip.exe" install -q fastmcp httpx
Write-Host "  -> venv ready at $VenvDir" -ForegroundColor Green

# 5. Install MCP config
Write-Host "[5/7] Installing MCP configuration..." -ForegroundColor Yellow
if ($McpConfigSrc) {
    $configDir = Split-Path -Parent $McpConfigDst
    if ($configDir -and -not (Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }
    $config = Get-Content $McpConfigSrc -Raw
    $config = $config -replace "/path/to/godot", ($GodotPath -replace "\\", "/")
    $config = $config -replace "\.venv/bin/python", ".venv/Scripts/python.exe"
    $config | Set-Content $McpConfigDst -Encoding UTF8
    Write-Host "  -> MCP config installed to $McpConfigDst" -ForegroundColor Green
} else {
    Write-Host "  -> Skipped (configure MCP manually — see platforms\$Platform\install-instructions.md)" -ForegroundColor DarkYellow
}

# 6. Install prompts and knowledge
Write-Host "[6/7] Installing prompts and knowledge index..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $PromptDir -Force | Out-Null
Copy-Item "$ScriptDir\prompts\*" $PromptDir -Force -ErrorAction SilentlyContinue
if (Test-Path "$ScriptDir\mcp-knowledge") {
    Copy-Item "$ScriptDir\mcp-knowledge" "$ProjectRoot\mcp-knowledge" -Recurse -Force
}
if ($Platform -eq "vscode") {
    New-Item -ItemType Directory -Path "$ProjectRoot\.github" -Force | Out-Null
    Copy-Item "$ScriptDir\docs\copilot-instructions.md" "$ProjectRoot\.github\copilot-instructions.md" -Force
}
Write-Host "  -> Prompts and knowledge installed" -ForegroundColor Green

# 7. Verify
Write-Host "[7/7] Verifying installation..." -ForegroundColor Yellow
$Errors = 0
if (-not (Test-Path $SkillDir)) { Write-Host "  FAIL: Skills directory missing" -ForegroundColor Red; $Errors++ }
if ($McpConfigDst -and -not (Test-Path $McpConfigDst)) { Write-Host "  FAIL: MCP config missing" -ForegroundColor Red; $Errors++ }

if ($Errors -eq 0) {
    $SkillCount = (Get-ChildItem $SkillDir -Directory -ErrorAction SilentlyContinue).Count
    if ($Platform -eq "antigravity") {
        $SkillCount = (Get-ChildItem $SkillDir -File -Filter "*.md" -ErrorAction SilentlyContinue).Count
    }
    Write-Host ""
    Write-Host "=== Installation Complete ===" -ForegroundColor Green
    Write-Host "  Skills:      $SkillCount installed"
    Write-Host "  MCP servers: 3 Python + gopeak (via npx)"
    Write-Host "  Godot path:  $GodotPath"
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Open your project in your AI coding tool"
    Write-Host "  2. Ask about Godot patterns - the skills will activate automatically"
    Write-Host "  3. MCP servers provide runtime tools (asset search, knowledge lookup, log tailing)"
} else {
    Write-Host ""
    Write-Host "=== Installation had $Errors error(s) - check output above ===" -ForegroundColor Red
    exit 1
}
