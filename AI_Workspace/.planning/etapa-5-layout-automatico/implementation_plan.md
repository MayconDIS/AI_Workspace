# Plano de Implementação - Organização Automática de Janelas (Auto-Tile)

Este plano descreve as modificações necessárias para adicionar a opção de organização automática de janelas (Auto-Tile) no gerenciador de layout de telas (`setup-workspace.ps1`), sem a necessidade de o usuário carregar um perfil pré-existente ou salvar um específico. Também inclui suporte a múltiplos monitores (organizando as janelas na tela em que já estão localizadas) e tradução dinâmica PT/EN integrada ao menu `ajuda.ps1`.

## Proposed Changes

### 1. Gerenciador de Workspace

#### [MODIFY] [setup-workspace.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/setup-workspace.ps1)
* **Extração de Argumentos**: Adicionar lógica para parsear `-Language <pt/en>` ou `--Language <pt/en>` dos argumentos, mantendo a compatibilidade com a passagem direta de comandos e nomes de perfis no restante do script.
* **Sistema de Localização**: Implementar um dicionário `$Localized` mapeando as strings para `pt` e `en`.
* **Algoritmo Auto-Tile**:
  * Adicionar a função `Invoke-AutoTile`.
  * Obter as janelas visíveis usando `Get-VisibleWindows` (ignorando os processos do sistema e janelas invisíveis/minimizadas/menores de 80x80).
  * Agrupar as janelas por monitor baseado na coordenada inicial utilizando a função existente `Get-DisplayForPoint`.
  * Para cada monitor, calcular as dimensões do grid com base no número de janelas mapeadas a ele.
  * Mover as janelas sequencialmente usando as chamadas Win32 `ShowWindow` (restaurar), `SetForegroundWindow` e `MoveWindow`.
* **Menu Interativo**:
  * Adicionar a opção `1) Organizar janelas abertas automaticamente (Auto-Tile)` no início do menu `Show-InteractiveMenu`.
  * Deslocar as opções de carregar e gravar perfis para as posições subsequentes.
  * Ajustar a leitura de entrada no switch-case para direcionar à função `Invoke-AutoTile` quando a opção `1` for escolhida.
* **Interface CLI**:
  * Adicionar suporte à flag `--auto` ou `-a` para executar a organização automática diretamente via linha de comando.
  * Atualizar o menu de ajuda do console (`--help`) em ambas as línguas.

---

### 2. Menu Central

#### [MODIFY] [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/ajuda.ps1)
* Alterar a chamada do script `setup-workspace.ps1` na opção `9` para incluir o argumento `-Language $Language`.

---

## Verification Plan

### Automated Tests
* Validar a sintaxe dos scripts modificados através do PowerShell AST compiler para garantir que não haja erros de chaves, aspas ou nomes de variáveis.

### Manual Verification
1. Abrir várias janelas (ex: Bloco de Notas, Explorador de Arquivos, Terminal) em um ou mais monitores.
2. Executar o menu `ajuda` ou `help` e selecionar a opção `9` (Manage Screen Layouts / Gerenciar Layout de Telas).
3. Selecionar a opção de organização automática e verificar se as janelas são posicionadas em formato lado a lado ou grade, conforme a quantidade de janelas ativas.
4. Executar diretamente via CLI: `.\setup-workspace.ps1 --auto` e testar seu comportamento.
