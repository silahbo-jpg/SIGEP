<#
Helper: publicar-pr-exec.ps1
Executa um fluxo automatizado (opcional DryRun) para atualizar remote, push do branch atual e criação de PR via gh.
#>

param(
    [string]$RemoteUrl = 'https://github.com/truman-project/sigep.git',
    [string]$BaseBranch = 'develop',
    [string]$PrTitle = '',
    [string]$PrBodyFile = '.github/pull_request_template/feat_sigep_comandos.md',
    [string]$Labels = 'feature,automation,docs-update',
    [switch]$ForceRemote,
    [switch]$Execute
)

function Info($m){ Write-Host "[INFO] $m" -ForegroundColor Cyan }
function Warn($m){ Write-Host "[WARN] $m" -ForegroundColor Yellow }
function Err($m){ Write-Host "[ERROR] $m" -ForegroundColor Red }

Info "Criando/Executando publicar-pr-exec.ps1 (Execute=$Execute)"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $gitPath = 'C:\Program Files\Git\cmd'
    if (Test-Path "$gitPath\git.exe") {
        $env:Path = "$gitPath;$env:Path"
        Info "Git adicionado ao PATH temporariamente."
    } else {
        Err "Git não encontrado. Instale Git antes de prosseguir."
        exit 1
    }
}

if (-not (Test-Path '.git')) { Err "Este não é um repositório Git (sem .git)."; exit 2 }

$branch = git rev-parse --abbrev-ref HEAD
Info "Branch atual: $branch"

$current = git remote get-url origin 2>$null
if ($?) {
    Info "Remote origin atual: $current"
    if ($current -ne $RemoteUrl) {
        if ($ForceRemote -or $Execute) {
            Info "Atualizando remote origin para $RemoteUrl"
            if ($Execute) { git remote set-url origin $RemoteUrl } else { Info "DryRun: git remote set-url origin $RemoteUrl" }
        } else { Info "Remote difere; use -ForceRemote para sobrescrever." }
    } else { Info "Remote origin já corresponde ao desejado." }
} else {
    Info "Remote origin não existe. Adicionando origin -> $RemoteUrl"
    if ($Execute) { git remote add origin $RemoteUrl } else { Info "DryRun: git remote add origin $RemoteUrl" }
}

git remote -v | ForEach-Object { Write-Host "    $_" }

if ($Execute) {
    Info "Executando push: git push -u origin $branch"
    $out = git push -u origin $branch 2>&1
    if ($LASTEXITCODE -ne 0) { Err "Falha no push:"; Err $out; exit 3 }
    Info "Push concluído."
} else {
    Info "DryRun: git push --dry-run -u origin $branch"
    git push --dry-run -u origin $branch | ForEach-Object { Write-Host "    $_" }
}

if (Get-Command gh -ErrorAction SilentlyContinue) {
    if (-not $PrTitle) { $PrTitle = "feat(scripts): publicar PR automatizado - $branch" }
    $args = @('pr','create','--base',$BaseBranch,'--head',$branch,'--title',$PrTitle)
    if ($PrBodyFile -and (Test-Path $PrBodyFile)) { $args += @('--body-file',$PrBodyFile) } else { Warn "PrBodyFile '$PrBodyFile' não encontrado." }
    if ($Labels) { $args += @('--label',$Labels) }

    $cmd = "gh $($args -join ' ')"
    Info "PR command: $cmd"

    if ($Execute) {
        Info "Criando PR via gh..."
        & gh @($args) 2>&1 | ForEach-Object { Write-Host "    $_" }
        if ($LASTEXITCODE -ne 0) { Err "Falha ao criar PR via gh."; exit 4 }
        Info "PR criado com sucesso."
    } else { Info "DryRun: PR não será criado (use -Execute)." }
} else { Warn "gh não instalado; PR não será criado automaticamente." }

Info "Concluído (Execute=$Execute)"
