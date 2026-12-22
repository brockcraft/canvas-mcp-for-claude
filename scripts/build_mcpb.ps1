# Builds the Claude desktop extension on Windows: dist\canvas-mcp-<version>.mcpb
# Run from the repository root in PowerShell:  powershell -ExecutionPolicy Bypass -File scripts\build_mcpb.ps1
# Needs Node.js (for npx) and Python 3 on PATH.
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Stage = Join-Path $Root "build\mcpb"
$Dist = Join-Path $Root "dist"
$Version = (Get-Content (Join-Path $Root "mcpb\manifest.json") -Raw | ConvertFrom-Json).version
if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $Stage "server"), $Dist | Out-Null
foreach ($f in "manifest.json","icon.png","pyproject.toml",".mcpbignore") { Copy-Item (Join-Path $Root "mcpb\$f") $Stage }
Copy-Item (Join-Path $Root "LICENSE") $Stage
Copy-Item (Join-Path $Root "server\canvas_mcp_server.py") (Join-Path $Stage "server")
npx -y @anthropic-ai/mcpb validate (Join-Path $Stage "manifest.json")
npx -y @anthropic-ai/mcpb pack $Stage (Join-Path $Dist "canvas-mcp-$Version.mcpb")
Copy-Item (Join-Path $Dist "canvas-mcp-$Version.mcpb") (Join-Path $Dist "canvas-mcp.mcpb") -Force
Write-Host "Built dist\canvas-mcp-$Version.mcpb and dist\canvas-mcp.mcpb"
