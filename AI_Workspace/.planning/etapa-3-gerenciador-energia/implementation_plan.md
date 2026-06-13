# Plano de Implementação - Gerenciador de Energia & Portabilidade

Este plano descreve a criação do utilitário de gerenciamento de planos de energia do Windows e a refatoração do menu central e instalador para suportar caminhos dinâmicos.

## User Review Required

> [!NOTE]
> Esta alteração remove o caminho fixo `C:\AI_Workspace` e passa a utilizar caminhos dinâmicos relativos à pasta onde os scripts estão instalados (`$PSScriptRoot`). Isso torna o projeto 100% portável.

---

## Proposed Changes

### 1. Novo Componente: Gerenciador de Energia

#### [NEW] [gerenciar-energia.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/gerenciar-energia.ps1)

* Criação de um script interativo que lista os planos de energia instalados utilizando `powercfg /list`, identifica o plano atualmente ativo de forma agnóstica a idioma, e permite trocar o plano de forma nativa e segura.

---

### 2. Menu Central e Inicializador

#### [MODIFY] [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/ajuda.ps1)

* Adicionar a nova opção `[14] Gerenciar Planos de Energia` sob a categoria **Manutenção & Otimização**.
* Substituir os caminhos absolutos e fixados de `"C:\AI_Workspace\scripts\..."` pela variável dinâmica `$PSScriptRoot`.

#### [MODIFY] [instalar-ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/instalar-ajuda.ps1)

* Alterar o gerador de atalhos para obter o caminho completo do script `ajuda.ps1` dinamicamente utilizando `$PSScriptRoot` e salvá-lo no perfil do usuário (`$PROFILE`), evitando a dependência de um caminho absoluto fixo.

---

## Verification Plan

### Automated/Local Tests

* Validar a sintaxe dos três arquivos modificados usando a AST (Abstract Syntax Tree) do PowerShell para garantir que não há erros de parse:

  ```powershell
  [Language.Parser]::ParseInput((Get-Content -Raw -Path "<caminho>"), [ref]$null, [ref]$null)
  ```

* Executar o menu `ajuda.ps1` de forma não interativa para certificar que a renderização visual está intacta.

### Manual Verification

* Executar o novo script `gerenciar-energia.ps1` e testar a mudança de planos de energia (ex: mudar para "Equilibrado" e voltar).
* Executar o script `instalar-ajuda.ps1` para verificar se ele detecta o diretório de instalação dinâmico e atualiza o `$PROFILE` corretamente.
