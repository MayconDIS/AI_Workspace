# Plano de Implementação - Consolidação de Redundâncias

Este plano detalha a mesclagem dos scripts de "Limpeza & Espaço de Disco" redundantes (Rápido vs Profundo) em utilitários unificados que oferecem opções no console de forma dinâmica e limpa.

## User Review Required

> [!WARNING]
> Os seguintes scripts redundantes serão deletados:
> * `cacar-duplicatas-raiz.ps1`
> * `cacar-duplicatas-usuario.ps1`
> * `scanner-espaco-raiz.ps1`
> * `scanner-espaco-usuario.ps1`
>
> Em seus lugares, serão introduzidos dois scripts unificados:
> * `cacar-duplicatas.ps1`
> * `scanner-espaco.ps1`

---

## Proposed Changes

### 1. Scripts Unificados (Componente de Disco)

#### [NEW] [cacar-duplicatas.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/cacar-duplicatas.ps1)
* Criação do script unificado de busca de duplicatas.
* Apresenta um menu interno para selecionar o modo:
  * **[1] Rápido**: Pasta do usuário (`%USERPROFILE%`), tamanho mínimo 1KB, ignora pasta AppData.
  * **[2] Profundo**: Unidade `C:\`, tamanho mínimo 1MB, ignora pastas do sistema e requer confirmação de privilégios de Admin.

#### [NEW] [scanner-espaco.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/scanner-espaco.ps1)
* Criação do script unificado de análise de espaço.
* Apresenta um menu interno para selecionar o modo:
  * **[1] Rápido**: Pasta do usuário, profundidade máxima de arquivos de 4 níveis.
  * **[2] Profundo**: Unidade `C:\`, varredura recursiva completa de arquivos e pastas na raiz.

#### [DELETE] [cacar-duplicatas-raiz.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/cacar-duplicatas-raiz.ps1)
* Remoção por obsolescência.

#### [DELETE] [cacar-duplicatas-usuario.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/cacar-duplicatas-usuario.ps1)
* Remoção por obsolescência.

#### [DELETE] [scanner-espaco-raiz.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/scanner-espaco-raiz.ps1)
* Remoção por obsolescência.

#### [DELETE] [scanner-espaco-usuario.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/scanner-espaco-usuario.ps1)
* Remoção por obsolescência.

---

### 2. Menu Central

#### [MODIFY] [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/ajuda.ps1)
* Consolidar os quatro itens sob a categoria **LIMPEZA & ESPAÇO DE DISCO** em apenas dois itens:
  * `[2] Caçar Arquivos Duplicados`
  * `[3] Escanear Espaço Ocupado`
* Reorganizar a numeração subsequente de opções para manter a ordem numérica sequencial no painel central.
* Atualizar o bloco `switch` para chamar os novos scripts com caminhos dinâmicos baseados em `$PSScriptRoot`.

---

## Verification Plan

### Automated/Local Tests
* Validar a sintaxe dos novos scripts `cacar-duplicatas.ps1`, `scanner-espaco.ps1` e do menu `ajuda.ps1` atualizado usando a AST do PowerShell.

### Manual Verification
* Abrir o menu central `ajuda.ps1` e selecionar as opções `2` e `3`.
* Testar a modalidade rápida (usuário) e profunda (C:\) em ambos os submenus para verificar a correta passagem de parâmetros e execução sem erros.
