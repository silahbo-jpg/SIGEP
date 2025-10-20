<# ============================================================
SIGEP - Comandos Consolidados
Autor: Agente Automático
Última atualização: 2025-10-20
Descrição: Este script reúne comandos úteis para manutenção e desenvolvimento
do repositório SIGEP. Ele foi projetado para operar em modos seguros e
interativos (List, DryRun, Execute).
============================================================ #>

param(
    [ValidateSet('List','DryRun','Execute')]
    [string]$Action = 'List',
    [switch]$IncludeVerify,
    [switch]$RunPip
)

function Write-Header($text){
    Write-Host "\n=== $text ===" -ForegroundColor Cyan
}

function Run-IfExecute([scriptblock]$sb, [string]$msg){
    switch($Action){
        'List' { Write-Host "[LIST] $msg" -ForegroundColor Yellow }
        'DryRun' { Write-Host "[DRY ] $msg" -ForegroundColor Yellow }
        'Execute' { Write-Host "[EXEC] $msg" -ForegroundColor Green; & $sb }
    }
}

<# ===================== ÍNDICE =====================
1. Instalação de Ferramentas
2. Estrutura de Diretórios
3. Cópia de Templates
4. Compressão de Arquivos
5. Execução de Scripts Analíticos
6. Utilitários Diversos
=================================================== #>

Write-Header 'ÍNDICE'
@(
    '1. Instalação de Ferramentas',
    '2. Estrutura de Diretórios',
    '3. Cópia de Templates',
    '4. Compressão de Arquivos',
    '5. Execução de Scripts Analíticos',
    '6. Utilitários Diversos',
    '7. Geração de Inventário'
) | ForEach-Object { Write-Host $_ }

<# ========== 1. Instalação de Ferramentas ========== #>
Write-Header '1. Instalação de Ferramentas'
$installGit = { Write-Host 'winget install --id Git.Git -e --source winget' }
$installNode = { Write-Host 'winget install --id OpenJS.NodeJS.LTS -e --source winget' }
$installPython = {
    Write-Host 'winget install Python'
    # verify python is available after install attempt
    Start-Sleep -Milliseconds 200
    $ver = (& python --version 2>&1) -join ''
    if ($ver -match 'Python') { Write-Host "Detected: $ver" } else { Write-Host 'Python not detected. Please install manually from https://www.python.org/downloads/' -ForegroundColor Yellow }
}

Run-IfExecute $installGit 'Instalar Git (winget)'
Run-IfExecute $installNode 'Instalar Node.js LTS (winget)'
Run-IfExecute $installPython 'Instalar Python (winget) e verificar versão'

<# ========== 2. Estrutura de Diretórios ========== #>
Write-Header '2. Estrutura de Diretórios'
$makeDirs = {
    if (-not (Test-Path 'exports/trees/templates')) { New-Item -ItemType Directory -Path 'exports/trees/templates' -Force | Out-Null; Write-Host 'Created exports/trees/templates' }
    else { Write-Host 'Directory exists: exports/trees/templates' }
    if (-not (Test-Path 'exports/trees/archives')) { New-Item -ItemType Directory -Path 'exports/trees/archives' -Force | Out-Null; Write-Host 'Created exports/trees/archives' }
    else { Write-Host 'Directory exists: exports/trees/archives' }
}
Run-IfExecute $makeDirs 'Criar/verificar diretórios exports/trees/templates e exports/trees/archives'

<# ========== 3. Cópia de Templates ========== #>
Write-Header '3. Cópia de Templates'
$copyTemplates = {
    $files = Get-ChildItem -Path 'exports/trees' -Filter 'tree-*.json' -File -ErrorAction SilentlyContinue
    if (-not $files -or $files.Count -eq 0) { Write-Host 'No tree-*.json files found in exports/trees' -ForegroundColor Yellow; return }
    foreach ($f in $files) {
        $dst = Join-Path 'exports/trees/templates' $f.Name
        Copy-Item -Path $f.FullName -Destination $dst -Force
        Write-Host "Copied $($f.Name) -> exports/trees/templates/"
    }
}
Run-IfExecute $copyTemplates 'Copiar arquivos tree-*.json para exports/trees/templates (verificado)'

<# ========== 4. Compressão de Arquivos ========== #>
Write-Header '4. Compressão de Arquivos'
$compress = {
    $src = Get-ChildItem -Path 'exports/trees' -Filter 'tree-*' -File -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    if (-not $src) { Write-Host 'No exports/trees/tree-* files found to compress' -ForegroundColor Yellow; return }
    Compress-Archive -Path $src -DestinationPath 'exports/trees/archives/trees.zip' -Force
    if (Test-Path 'exports/trees/archives/trees.zip') { Write-Host 'Created exports/trees/archives/trees.zip'; Get-ChildItem 'exports/trees/archives/trees.zip' | ForEach-Object { Write-Host "  -> $_.FullName ($($_.Length) bytes)" } }
    else { Write-Host 'Compression failed or zip not found' -ForegroundColor Red }
}
Run-IfExecute $compress 'Compactar exports/trees/tree-* em exports/trees/archives/trees.zip (verificado)'

<# ========== 5. Execução de Scripts Analíticos ========== #>
Write-Header '5. Execução de Scripts Analíticos'
$installPyDeps = {
    if ($RunPip) {
        Write-Host 'Installing Python packages: pandas numpy matplotlib'
        pip install pandas numpy matplotlib
    } else { Write-Host 'pip install pandas numpy matplotlib (use -RunPip to actually run)'}
}
$runAnalytics = {
    if (Test-Path 'analytics/processar.py') { Write-Host 'Would execute analytics/processar.py'; if ($Action -eq 'Execute') { python analytics/processar.py } }
    else { Write-Host 'No analytics/processar.py found' }
}
Run-IfExecute $installPyDeps 'Instalar dependências Python para análises (opcional com -RunPip)'
Run-IfExecute $runAnalytics 'Executar script analítico (se existir)'

<# ========== 6. Utilitários Diversos ========== #>
Write-Header '6. Utilitários Diversos'
$lsTemplates = { Get-ChildItem 'exports/trees/templates' -File -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_.FullName } }
$pyVersion = { Write-Host "python --version: $((& python --version 2>&1) -join '')" }
$verifyTrees = {
    if ($IncludeVerify) { pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\verify-trees.ps1 -IncludeHashes }
    else { Write-Host 'verify-trees.ps1 skipped (use -IncludeVerify to enable)' }
}
Run-IfExecute $lsTemplates 'Listar arquivos em exports/trees/templates'
Run-IfExecute $pyVersion 'Mostrar versão do Python'
Run-IfExecute $verifyTrees 'Executar verificação de árvores (gera e compara com templates) (opcional com -IncludeVerify)'

<# ========== 7. Geração de Inventário ========== #>
Write-Header '7. Geração de Inventário'
$generateInventory = { 
    Write-Host "Gerando inventário de código..."
    & .\scripts\gerar-inventario.ps1
}
Run-IfExecute $generateInventory 'Gerar lista-codigo-manual.txt com inventário de arquivos'

Write-Host "\nModo atual: $Action"
Write-Host "Terminado. Use -Action Execute para executar as ações." -ForegroundColor Cyan
