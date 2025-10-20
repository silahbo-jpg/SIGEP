# feat: integrar script consolidado com verificação e documentação

## 🎯 Objetivo

Integra um script PowerShell centralizado que automatiza e documenta comandos comuns do SIGEP, com modos seguros de execução e verificação de templates.

## 📝 Alterações

### Novos Arquivos

- `scripts/sigep-comandos.ps1`
  - Script centralizado com índice navegável
  - Três modos de execução: List, DryRun, Execute
  - Flags opcionais: -IncludeVerify, -RunPip
  - Verificações de segurança em cada etapa

### Atualizações

- `docs/06_Guia_Operacional.md`
  - Nova seção documentando o script consolidado
  - Exemplos de uso para cada modo
  - Recomendações de segurança
  - Guia de integração CI/CD

- `exports/trees/templates/*.json`
  - Templates atualizados e verificados
  - Inclui novo script na árvore do projeto
  - SHA1 hashes regenerados

- `exports/trees/archives/trees.zip`
  - Arquivo comprimido atualizado
  - Inclui últimas versões dos templates

## ✅ Verificação

Executado `verify-trees.ps1` após mudanças:

```
Running: pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\generate-trees.ps1 -IncludeHashes
Building tree for projecto -> .../tree-projecto.txt / .../tree-projecto.json
Building tree for backend -> .../tree-backend.txt / .../tree-backend.json
Building tree for frontend -> .../tree-frontend.txt / .../tree-frontend.json
Generated trees in: C:\Users\Public\Truman\SIGEP\exports\trees
[OK] backend matches template
[OK] frontend matches template
[OK] projecto matches template
All trees match templates.
```

## 🚀 Como Testar

1. Listar ações disponíveis:
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1
```

2. Verificar comandos (dry-run):
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action DryRun
```

3. Executar com verificação:
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute -IncludeVerify
```

## 📋 Checklist

- [x] Script consolidado testado em List/DryRun/Execute
- [x] Documentação atualizada com exemplos
- [x] Templates JSON atualizados e verificados
- [x] Árvores comprimidas em trees.zip
- [x] Verificação final passou (verify-trees.ps1)

## 🔗 Links

- [Guia Operacional](docs/06_Guia_Operacional.md#script-de-comandos-consolidados)