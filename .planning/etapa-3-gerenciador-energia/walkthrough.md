# Walkthrough - Gerenciador de Energia & Portabilidade

Este documento detalha o que foi realizado para adicionar a opção de gerenciar planos de energia e tornar a estrutura de execução de scripts totalmente dinâmica e portável.

---

## 🛠️ Alterações Efetuadas

### 1. Novo utilitário de energia

* **[NEW] [gerenciar-energia.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/gerenciar-energia.ps1)**:
  * Criado script que invoca `powercfg /list` para buscar esquemas de energia.
  * Filtra e mapeia os resultados usando regex agnóstica a idioma para obter GUID, Nome e Estado Ativo.
  * Renderiza os planos em uma interface simétrica com bordas Unicode e permite mudar o plano ativo utilizando `powercfg /setactive <GUID>`.

### 2. Dinamização de Caminhos (Portabilidade)

* **[MODIFY] [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/ajuda.ps1)**:
  * Adicionada a opção `[14] Gerenciar Planos de Energia` no painel.
  * Substituídos todos os caminhos absolutos hardcoded `"C:\AI_Workspace\scripts\..."` pela variável automática do PowerShell `$PSScriptRoot`.
* **[MODIFY] [instalar-ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/instalar-ajuda.ps1)**:
  * Alterada a injeção do comando wrapper global `ajuda` no perfil `$PROFILE` do PowerShell. O script agora resolve o caminho real do arquivo `ajuda.ps1` usando `$PSScriptRoot` em tempo de instalação.

---

## 🔬 Verificação e Testes

### 1. Validação de Sintaxe

A AST (Abstract Syntax Tree) do PowerShell foi utilizada para validar todos os arquivos modificados e criados. A execução retornou sucesso em todas as verificações:

* `Sintaxe OK: scripts/gerenciar-energia.ps1`
* `Sintaxe OK: scripts/ajuda.ps1`
* `Sintaxe OK: scripts/instalar-ajuda.ps1`

### 2. Validação Funcional e Visual

Foram simuladas entradas interativas automatizadas via redirecionamento de entrada (`stdin`) para testar a renderização do console e a mudança do plano de energia:

* **Exibição do Menu**: A tabela de opções se adaptou ao número de planos disponíveis e manteve a borda alinhada perfeitamente.
* **Plano Ativo**: O plano atualmente ativo foi identificado e estilizado em verde com a marcação `(Ativo)`.
* **Troca de Plano**: Mudar o plano (ex: de "Acer" para "Equilibrado") executou sem problemas de privilégio e atualizou o estado no re-render de tela.
* **Restauração**: O plano padrão original do sistema ("Acer") foi restabelecido e re-verificado com sucesso no encerramento dos testes.
