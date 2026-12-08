# Prepara Claude Code su un PC di Matteo (Windows). Si rilancia senza danni.
#   powershell -ExecutionPolicy Bypass -File personale\installa.ps1
$repo = (Resolve-Path "$PSScriptRoot\..").Path

# claude spesso non e' nel PATH (installato solo con l'estensione di VS Code): lo cerco prima di
# scrivere qualsiasi cosa, cosi' uno script fallito non lascia il CLAUDE.md a meta'.
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
  $local = Join-Path $HOME ".local\bin\claude.exe"
  if (Test-Path $local) { $claude = $local }
}
if (-not $claude) {
  $claude = Get-ChildItem (Join-Path $HOME ".vscode\extensions") -Directory -Filter "anthropic.claude-code-*" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    ForEach-Object { Join-Path $_.FullName "resources\native-binary\claude.exe" } |
    Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $claude) {
  Write-Error "claude non trovato (PATH, ~\.local\bin, estensione VS Code). Installa Claude Code e rilancia. Non ho modificato niente."
  exit 1
}
Write-Output "Uso $claude"

$claudeMd = Join-Path $HOME ".claude\CLAUDE.md"
$import = "@" + (Join-Path $repo "personale\CLAUDE.md").Replace('\', '/')
New-Item -ItemType Directory -Force (Split-Path $claudeMd) | Out-Null
if (-not (Test-Path $claudeMd)) { Set-Content -Encoding utf8 $claudeMd "# Istruzioni di questo PC`n" }
$text = Get-Content -Raw $claudeMd
if ($text -notmatch [regex]::Escape($import)) {
  Set-Content -Encoding utf8 $claudeMd ($import + "`n`n" + $text)
  Write-Output "Aggiunto l'import della parte comune in $claudeMd"
}
& $claude plugin marketplace add $repo
& $claude plugin install metodo@claude-setup --scope user
Write-Output "Fatto. In una sessione: /reload-plugins"
