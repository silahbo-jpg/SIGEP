<#
.SYNOPSIS
    Automatiza verificação do Git, configuração do remote, push do branch atual e criação do Pull Request via GitHub CLI.

.DESCRIPTION
    Script para uso em workstations de desenvolvimento. Faz checagens mínimas, tenta adicionar Git ao PATH
    se encontrado na instalação padrão do Git para Windows, adiciona o remote 'origin' se necessário, realiza
    push do branch atual e cria o PR usando a GitHub CLI (`gh`).

.NOTES
#    - Requer `gh` (GitHub CLI) instalado e autenticado (gh auth login).
#    - Para autenticação HTTPS manual, gere um Personal Access Token em:
#      https://github.com/settings/tokens?type=beta
#      (ou https://github.com/settings/tokens para interface clássica)
#    - Se o repositório remoto não existir ou o usuário não tiver permissões, o push/PR falhará.
#>

param(
    [string]$RemoteUrl = 'https://github.com/silahbo-jpg/SIGEP.git',
    [string]$BaseBranch = 'develop',
    [string]$PrTitle = '',
    [string]$PrBodyFile = '',
    [string]$Labels = 'feature,automation',
    [switch]$ForceRemote,
    [switch]$DryRun
)

function Write-Info($msg){ Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Warn($msg){ Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err($msg){ Write-Host "[ERROR] $msg" -ForegroundColor Red }

Write-Info "Iniciando publicar-pr.ps1"

# 1. Verifica se o Git está acessível
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Warn "Git não está no PATH. Tentando adicionar caminho padrão..."
    $gitPath = 'C:\Program Files\Git\cmd'
    if (Test-Path "$gitPath\git.exe") {
        $env:Path = "$gitPath;$env:Path"
        Write-Info "Git adicionado ao PATH temporariamente."
    } else {
        Write-Err "Git não encontrado em $gitPath. Por favor instale Git antes de continuar."
        exit 2
    }
} else {
    Write-Info "Git disponível."
}

# 1.b Verifica se gh (GitHub CLI) está disponível
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Warn "GitHub CLI (gh) não encontrado. A criação automática de PR falhará. Instale e autentique usando 'gh auth login'."
}

# Confirma que estamos num repositório git
if (-not (Test-Path '.git')) {
    Write-Err "Pasta atual não parece ser um repositório Git (sem .git). Execute na raiz do repositório."
    exit 3
}

# 2. Verifica e configura o remote
$currentRemotes = git remote -v 2>$null
$originExists = $currentRemotes -match '^origin\s'

if ($originExists) {
    Write-Info "Remote 'origin' já configurado:";
    $currentRemotes | ForEach-Object { Write-Host "    $_" }
    if ($ForceRemote) {
        Write-Warn "--ForceRemote especificado: sobrescrevendo remote origin para $RemoteUrl"
        git remote remove origin
        git remote add origin $RemoteUrl
    }
} else {
    Write-Info "Adicionando remote 'origin' -> $RemoteUrl"
    if ($DryRun) { Write-Info "DryRun: não adicionando remote (simulação)." } else { git remote add origin $RemoteUrl }
}

# 3. Descobre branch atual
$branch = git rev-parse --abbrev-ref HEAD
Write-Info "Branch atual: $branch"

if ($DryRun) { Write-Info "DryRun: não será executado o push nem a criação do PR." }

# 4. Push do branch atual
if (-not $DryRun) {
    Write-Info "Fazendo push do branch '$branch' para origin"
    $pushResult = git push -u origin $branch 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Err "Falha no push:"
        Write-Err $pushResult
        exit 4
    }
    Write-Info "Push concluído com sucesso."
} else {
    Write-Info "DryRun: git push -u origin $branch"
}

# 5. Criar Pull Request via gh, se disponível
if (Get-Command gh -ErrorAction SilentlyContinue) {
    if (-not $PrTitle) {
        $PrTitle = "feat(scripts): publicar PR automatizado - $branch"
    }

    $ghArgs = @('--base', $BaseBranch, '--head', $branch, '--title', $PrTitle)

    if ($PrBodyFile -and (Test-Path $PrBodyFile)) {
        $ghArgs += @('--body-file', $PrBodyFile)
    }

    if ($Labels) { $ghArgs += @('--label', $Labels) }

    Write-Info "Criando PR usando gh: gh pr create $($ghArgs -join ' ')"
    if ($DryRun) {
        Write-Info "DryRun: gh pr create $($ghArgs -join ' ')"
    } else {
        gh pr create @ghArgs
        if ($LASTEXITCODE -ne 0) {
            Write-Err "Falha ao criar PR via gh. Verifique login e permissões."
            exit 5
        }
        Write-Info "Pull Request criado com sucesso."
    }
} else {
    Write-Warn "gh não disponível. PR não foi criado automaticamente."
}

Write-Info "Concluído."
