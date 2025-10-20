# SIGEP - Gerador de Inventário de Código Manual
# Gera lista organizada de arquivos de código criados manualmente,
# excluindo arquivos gerados automaticamente.

param(
    [switch]$IncludeGeneratedFiles,
    [string]$OutputFile = "scripts/lista-codigo-manual.txt"
)

# Padrões de exclusão (arquivos gerados automaticamente)
$excludePatterns = @(
    '__pycache__',
    'node_modules',
    '\.git',
    'exports\\trees\\tree-.*\.txt$',
    'exports\\trees\\archives',
    '\.vs',
    '\.vscode'
)

# Extensões de código a incluir
$codeExtensions = @(
    '.ps1',    # Scripts PowerShell
    '.py',     # Python
    '.js',     # JavaScript
    '.ts',     # TypeScript
    '.tsx',    # React TypeScript
    '.json',   # JSON configs/data
    '.md',     # Markdown docs
    '.yml',    # YAML configs
    '.sql'     # SQL scripts
)

# Função para checar se um arquivo deve ser excluído
function Should-Exclude {
    param($file)
    foreach ($pattern in $excludePatterns) {
        if ($file.FullName -match $pattern) { return $true }
    }
    return $false
}

# Função para categorizar arquivo
function Get-FileCategory {
    param($file)
    switch -Regex ($file.FullName) {
        '\\scripts\\'     { return 'Scripts principais' }
        '\\analytics\\'   { return 'Arquivos analíticos' }
        '\\docs\\'        { return 'Documentação' }
        '\\exports\\trees\\templates\\' { return 'Templates e árvores' }
        '\\backend\\'     { return 'Backend' }
        '\\frontend\\'    { return 'Frontend' }
        '\\database\\'    { return 'Banco de dados' }
        '\\infra\\'       { return 'Infraestrutura' }
        default          { return 'Outros' }
    }
}

# Cabeçalho do arquivo
$header = @"
# SIGEP - Inventário de Arquivos de Código Manual
# Última atualização: $(Get-Date -Format "dd/MM/yyyy")
# Gerado por scripts/gerar-inventario.ps1

"@

# Cria dicionário para organizar por categoria
$filesByCategory = @{}

# Lista arquivos, filtra e categoriza
Get-ChildItem -Recurse -File | Where-Object {
    $_.Extension -in $codeExtensions -and
    (-not (Should-Exclude $_)) -and
    ($IncludeGeneratedFiles -or -not ($_.Name -match '\.generated\.|\.auto\.'))
} | ForEach-Object {
    $category = Get-FileCategory $_
    if (-not $filesByCategory.ContainsKey($category)) {
        $filesByCategory[$category] = @()
    }
    # Caminho relativo e tamanho
    $relativePath = $_.FullName.Replace($PWD.Path + '\', '')
    $size = [math]::Round($_.Length/1KB, 2)
    $filesByCategory[$category] += "- $relativePath`t($size KB)"
}

# Gera o conteúdo do arquivo
$content = $header
$filesByCategory.GetEnumerator() | Sort-Object Name | ForEach-Object {
    $content += "`n## $($_.Key)`n"
    $content += $_.Value | Sort-Object | ForEach-Object { "$_`n" }
}

# Cria diretório se não existir
$dir = Split-Path $OutputFile -Parent
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

# Salva o arquivo
$content | Out-File $OutputFile -Encoding utf8
Write-Host "Inventário gerado em: $OutputFile"
Write-Host "Total de categorias: $($filesByCategory.Count)"
Write-Host "Total de arquivos: $($filesByCategory.Values | ForEach-Object { $_.Count } | Measure-Object -Sum | Select-Object -ExpandProperty Sum)"