 # Guia Operacional

 ## Reset do Postgres (compilar script PowerShell para .exe)

 Problema: o comando `Invoke-PS2EXE` falha quando a pasta `tools` não existe no workspace. Para evitar erros ao criar o executável a partir de `scripts\reset-postgres-password.ps1`, há um pequeno utilitário que automatiza a criação da pasta, instalação do módulo `ps2exe` (se necessário) e a compilação.

 Arquivo criado: `scripts/build-reset-postgres.ps1`

 Uso manual (passos que já existem):

 1. Criar a pasta `tools`

 ```powershell
 New-Item -ItemType Directory -Path "C:\Users\Public\Truman\SIGEP\tools"
 ```

 2. Compilar o `.ps1` para `.exe`

 ```powershell
 Invoke-PS2EXE -inputFile "C:\Users\Public\Truman\SIGEP\scripts\reset-postgres-password.ps1" -outputFile "C:\Users\Public\Truman\SIGEP\tools\ResetPostgres.exe"
 ```

 3. Executar o `.exe`

 ```powershell
 Start-Process "C:\Users\Public\Truman\SIGEP\tools\ResetPostgres.exe"
 ```

 4. Aplicar a nova senha na interface e validar com:

 ```powershell
 & "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres
 ```

 Uso automatizado (script novo):

 - O script `scripts/build-reset-postgres.ps1` automatiza:
	 - criação da pasta `tools` quando ausente
	 - tentativa de instalar o módulo `ps2exe` (no escopo do usuário)
	 - compilação do `reset-postgres-password.ps1` para `tools\ResetPostgres.exe`
	 - opção para executar o `.exe` após compilar

 Exemplo de execução:

 ```powershell
 pwsh -ExecutionPolicy Bypass -File .\scripts\build-reset-postgres.ps1 -RunExe
 ```

 Parâmetros úteis:

 - `-SourceScriptPath '<caminho>'`: permite indicar um caminho alternativo para o script fonte quando o repositório não usa o nome padrão `reset-postgres-password.ps1`. Exemplo:

 ```powershell
 pwsh -ExecutionPolicy Bypass -File .\scripts\build-reset-postgres.ps1 -SourceScriptPath .\scripts\meu-reset.ps1 -RunExe
 ```

 - Se o arquivo fonte não for encontrado, o script lista o conteúdo da pasta `scripts` e sugere usar `-SourceScriptPath`.

 Observações e permissões:
 - A instalação do módulo `ps2exe` pode requerer privilégios de administrador, dependendo das políticas do sistema. O script tenta instalar no escopo do usuário por padrão.
 - Se preferir, pode executar manualmente os comandos de instalação:

 ```powershell
 Install-Module -Name ps2exe -Scope CurrentUser
 Import-Module ps2exe
 ```

 Recomenda-se manter essa seção do guia operacional como referência para evitar que colaboradores criem o `.exe` em caminhos inexistentes ou usem nomes diferentes.

## Script de Comandos Consolidados

Arquivo: `scripts/sigep-comandos.ps1`

Script que centraliza comandos comuns do projeto em um índice navegável com modos de execução seguros.

### Índice do Script

1. Instalação de Ferramentas
2. Estrutura de Diretórios
3. Cópia de Templates
4. Compressão de Arquivos
5. Execução de Scripts Analíticos
6. Utilitários Diversos

### Modos de Execução

O script possui três modos de execução controlados pelo parâmetro `-Action`:

- `List`: Lista todas as ações disponíveis sem executá-las (modo padrão)
- `DryRun`: Mostra exatamente quais comandos seriam executados
- `Execute`: Executa as ações (requer confirmação explícita)

Exemplos:

```powershell
# Listar ações disponíveis (seguro, não modifica nada)
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action List

# Mostrar comandos que seriam executados
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action DryRun

# Executar ações (modifica arquivos/sistema)
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute
```

### Flags Opcionais

- `-IncludeVerify`: Executa `verify-trees.ps1` para validar templates
- `-RunPip`: Permite executar `pip install` de dependências Python

Exemplo com flags:

```powershell
# Executar com verificação de templates e instalação de pacotes Python
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute -IncludeVerify -RunPip
```

### ⚠️ Recomendações de Segurança

1. **Sempre comece com `List`**
   - Liste as ações primeiro para entender o que será feito
   - `pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1`

2. **Use `DryRun` antes de `Execute`**
   - Verifique exatamente quais comandos serão executados
   - Confirme se as ações são apropriadas para o contexto

3. **Faça backup/commit antes de `Execute`**
   - Commit alterações pendentes
   - Backup de arquivos importantes se necessário

4. **Verifique resultados após `Execute`**
   - Use `-IncludeVerify` para validar templates
   - Confira logs e outputs gerados

### 🔄 Uso em CI/CD

Para integração contínua, use com `-Action Execute -IncludeVerify`:

```yaml
steps:
  - name: Run SIGEP Commands
    shell: pwsh
    run: |
      pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute -IncludeVerify
```

### 📦 Ações Automatizadas

O script automatiza:

- Verificação/instalação de ferramentas (Git, Node.js, Python)
- Criação de diretórios (`exports/trees/templates`, `archives`)
- Cópia verificada de templates JSON
- Compressão de árvores em `trees.zip`
- Instalação de dependências Python (opcional)
- Verificação de templates contra gerados

### 🔍 Verificando Status

Para ver o estado atual:

```powershell
# Listar arquivos e verificar templates
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute -IncludeVerify
```

Isso mostrará:
- Versões instaladas (Python, etc.)
- Arquivos em `templates/`
- Resultado da verificação de templates

Mantenha esta documentação atualizada conforme novas ações forem adicionadas ao script consolidado.

### 📋 Geração de Inventário

O script inclui uma função para gerar um inventário dos arquivos de código do projeto:

```powershell
# Gerar inventário com modo Execute
pwsh -NoProfile -ExecutionPolicy Bypass -File .\scripts\sigep-comandos.ps1 -Action Execute
```

O inventário é gerado em `scripts/lista-codigo-manual.txt` e contém:
- Arquivos organizados por categoria (Backend, Frontend, Scripts, etc.)
- Tamanho de cada arquivo
- Exclusão automática de arquivos gerados/temporários

Recomendações de uso:
- Gere o inventário após adicionar novos arquivos importantes
- Use para documentar a estrutura do projeto
- Verifique antes de releases para garantir rastreabilidade

O inventário exclui automaticamente:
- Arquivos em `node_modules`, `__pycache__`
- Arquivos temporários e gerados
- Arquivos de IDE (`.vs`, `.vscode`)
- Arquivos de controle (`.git`)
