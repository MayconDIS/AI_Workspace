# Plano de Implementação - Refatoração do Workspace AI

Este plano detalha as alterações necessárias para refatorar, limpar e padronizar todas as ferramentas administrativas de PowerShell no diretório do projeto, garantindo consistência visual e usabilidade aprimorada com integração nativa no Perfil do PowerShell do usuário.

## User Review Required

> [!IMPORTANT]
> A instalação do atalho `ajuda` será feita no perfil do usuário (`$PROFILE`). Sempre que uma nova janela do PowerShell for aberta, o comando estará disponível. Para aplicar o atalho após a execução do instalador, será necessário reiniciar a sessão do terminal ou recarregar o perfil (`. $PROFILE`).

## Open Questions

Sem perguntas pendentes no momento. As seções de design e as abordagens de refatoração já foram alinhadas e aprovadas pelo usuário.

## Proposed Changes

### Mecanismo de Inicialização e Integração

#### [NEW] [instalar-ajuda.ps1](file:///c:/AI_Workspace/scripts/instalar-ajuda.ps1)
* Cria o arquivo de perfil do PowerShell caso não exista.
* Adiciona a função wrapper `ajuda` ao arquivo `$PROFILE`, apontando para a execução limpa de `ajuda.ps1`.

### Menu Principal

#### [MODIFY] [ajuda.ps1](file:///c:/AI_Workspace/scripts/ajuda.ps1)
* Pequenos ajustes de alinhamento estético, formatação do cabeçalho e rodapé.
* Inclusão de um bloco de tratamento padrão caso algum script falhe.

### Scripts Utilitários (Refatoração Sequencial)

Cada script abaixo será revisado para conter:
1. Verificação de permissões administrativas se necessário.
2. Ajuda estruturada no topo (`.SYNOPSIS`).
3. Estilo de caixas, títulos e mensagens consistentes usando o padrão de largura de 58 caracteres.
4. Tratamento de exceções com `try-catch` para evitar erros padrão do console.
5. Pausa antes de fechar a janela (`Read-Host`).

#### [MODIFY] [auditoria-boot.ps1](file:///c:/AI_Workspace/scripts/auditoria-boot.ps1)
#### [MODIFY] [cacar-duplicatas-raiz.ps1](file:///c:/AI_Workspace/scripts/cacar-duplicatas-raiz.ps1)
#### [MODIFY] [cacar-duplicatas-usuario.ps1](file:///c:/AI_Workspace/scripts/cacar-duplicatas-usuario.ps1)
#### [MODIFY] [diagnostico-rede.ps1](file:///c:/AI_Workspace/scripts/diagnostico-rede.ps1)
#### [MODIFY] [limpar-temporarios.ps1](file:///c:/AI_Workspace/scripts/limpar-temporarios.ps1)
#### [MODIFY] [monitor-hardware.ps1](file:///c:/AI_Workspace/scripts/monitor-hardware.ps1)
#### [MODIFY] [organizar-downloads.ps1](file:///c:/AI_Workspace/scripts/organizar-downloads.ps1)
#### [MODIFY] [otimizador-windows.ps1](file:///c:/AI_Workspace/scripts/otimizador-windows.ps1)
#### [MODIFY] [reparar-sistema.ps1](file:///c:/AI_Workspace/scripts/reparar-sistema.ps1)
#### [MODIFY] [scanner-espaco-raiz.ps1](file:///c:/AI_Workspace/scripts/scanner-espaco-raiz.ps1)
#### [MODIFY] [scanner-espaco-usuario.ps1](file:///c:/AI_Workspace/scripts/scanner-espaco-usuario.ps1)
#### [MODIFY] [scanner-wifi.ps1](file:///c:/AI_Workspace/scripts/scanner-wifi.ps1)

---

## Verification Plan

### Automated Tests
* Executar validação de sintaxe estática em lote para todos os arquivos utilizando o parser AST do PowerShell.
  ```powershell
  Get-ChildItem -Path C:\AI_Workspace\scripts\*.ps1 | ForEach-Object {
      $errors = $null
      [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$errors)
      if ($errors) { Write-Error "Erro em $($_.Name): $errors" }
  }
  ```

### Manual Verification
* Instalar o perfil executando `instalar-ajuda.ps1`.
* Abrir um terminal novo, rodar `ajuda` para testar o carregamento.
* Testar individualmente a navegação entre os menus e a execução de scripts chave (ex: Limpar Temporários e Otimizador).
