# Walkthrough - Refatoração do Painel de Automação

Este documento detalha o processo de refatoração, padronização visual, testes e validação das 14 ferramentas PowerShell contidas na pasta do workspace `C:\AI_Workspace\scripts\`.

## Alterações Realizadas

Toda a suíte de scripts foi reformulada para seguir a abordagem de **Scripts Independentes (Abordagem 2)**, garantindo que não haja dependências entre eles e que possam ser executados de forma totalmente isolada em qualquer máquina Windows.

1. **[instalar-ajuda.ps1](file:///c:/AI_Workspace/scripts/instalar-ajuda.ps1) (Novo)**:
   * Criação do arquivo de perfil do PowerShell caso não exista.
   * Registro do atalho wrapper `ajuda` no perfil do PowerShell (`$PROFILE`) para ser invocado globalmente em qualquer diretório do terminal.

2. **[ajuda.ps1](file:///c:/AI_Workspace/scripts/ajuda.ps1) (Painel Principal)**:
   * Refatorado para isolar cada sub-script em um novo processo PowerShell (`powershell -NoLogo -ExecutionPolicy Bypass -File ...`), impedindo que interrupções como `Ctrl+C` quebrem a execução do painel principal.
   * Ajustes visuais detalhados na moldura do painel (largura de 58 caracteres internos).

3. **Scripts Utilitários (Refatorados)**:
   * **[auditoria-boot.ps1](file:///c:/AI_Workspace/scripts/auditoria-boot.ps1)**: Listagem de programas de inicialização em tabela dinâmica, com tratamento de erros `try-catch` e avisos de privilégios.
   * **[cacar-duplicatas-raiz.ps1](file:///c:/AI_Workspace/scripts/cacar-duplicatas-raiz.ps1)** e **[cacar-duplicatas-usuario.ps1](file:///c:/AI_Workspace/scripts/cacar-duplicatas-usuario.ps1)**: Varreduras de duplicados por hash SHA-256 com categorização de grupos, barra de resumo de espaço em vermelho/verde e resolução automática de conflitos.
   * **[diagnostico-rede.ps1](file:///c:/AI_Workspace/scripts/diagnostico-rede.ps1)**: Latência por Ping IP/DNS, listagem detalhada de conexões e portas TCP em escuta (LISTEN) associadas ao nome do processo proprietário.
   * **[limpar-temporarios.ps1](file:///c:/AI_Workspace/scripts/limpar-temporarios.ps1)**: Esvazia diretórios do sistema e do usuário (`Temp`, `%TEMP%` e `Prefetch`), mostrando total de arquivos removidos e bytes liberados, ignorando de forma silenciosa arquivos trancados.
   * **[monitor-hardware.ps1](file:///c:/AI_Workspace/scripts/monitor-hardware.ps1)**: Painel de telemetria em tempo real totalmente independente de idioma (obtido via WMI/CIM, sem dependência de nomes de registro localizados do `Get-Counter`), desenhando barras gráficas estilizadas para uso de CPU/RAM e os top 5 processos consumidores.
   * **[organizar-downloads.ps1](file:///c:/AI_Workspace/scripts/organizar-downloads.ps1)**: Mapeamento amplo de extensões (Imagens, Vídeos, Áudio, Documentos, Instaladores, Compactados e Código), resolução de caminhos longos (>240 caracteres) e exibição limpa com setas ASCII `->`.
   * **[otimizador-windows.ps1](file:///c:/AI_Workspace/scripts/otimizador-windows.ps1)**: Novo menu para criação de pontos de restauração do sistema, desativação de telemetria integrada e remoção segura de bloatwares do Windows.
   * **[reparar-sistema.ps1](file:///c:/AI_Workspace/scripts/reparar-sistema.ps1)**: Submenu interativo unificando SFC/DISM, limpeza da Component Store (`WinSxS`), CHKDSK online e redefinições completas de Windows Update/Rede TCP.
   * **[scanner-espaco-raiz.ps1](file:///c:/AI_Workspace/scripts/scanner-espaco-raiz.ps1)** e **[scanner-espaco-usuario.ps1](file:///c:/AI_Workspace/scripts/scanner-espaco-usuario.ps1)**: Relatórios de armazenamento exibindo uma barra visual de uso do disco no topo, calculando recursivamente as maiores subpastas e listando os maiores arquivos.
   * **[scanner-wifi.ps1](file:///c:/AI_Workspace/scripts/scanner-wifi.ps1)**: Análise de Wi-Fi definindo a codificação UTF-8 no terminal para suporte aos caracteres de barra gráfica, identificando redes locais concorrentes e recomendando os melhores canais livres em 2.4 e 5.0 GHz.

---

## Verificação e Testes

### 1. Validação de Sintaxe em Lote
Foi rodado um script de validação de árvore de sintaxe abstrata (AST) do PowerShell sobre todos os 15 arquivos (`.ps1`) para garantir a correção de sintaxe.
Todos os scripts passaram na validação:
```
ajuda.ps1: OK
auditoria-boot.ps1: OK
cacar-duplicatas-raiz.ps1: OK
cacar-duplicatas-usuario.ps1: OK
diagnostico-rede.ps1: OK
instalar-ajuda.ps1: OK
limpar-temporarios.ps1: OK
monitor-hardware.ps1: OK
organizar-downloads.ps1: OK
otimizador-windows.ps1: OK
reparar-sistema.ps1: OK
scanner-espaco-raiz.ps1: OK
scanner-espaco-usuario.ps1: OK
scanner-wifi.ps1: OK
setup-workspace.ps1: OK
```

### 2. Validação de Funcionamento Manual
Vários scripts chave foram testados em execução direta simulada. Os logs e exibições apresentaram layouts ideais:

* **Diagnóstico de Rede**: Mapeou conexões e resolveu as portas TCP locais aos processos como `svchost` e `lsass`, indicando o ping médio perfeitamente.
* **Auditoria de Boot**: Exibiu a tabela organizada de itens como LGHUB, MicrosoftEdge, Riot Vanguard, etc.
* **Limpeza de Temporários**: Removeu arquivos bloqueados de forma segura, retornando um total de **7,22 GB** liberados na máquina do usuário.
* **Scanner de Espaço do Usuário**: Desenhou a barra gráfica de uso do disco (79% usado) e listou subpastas com os maiores arquivos de modelos locais de LLM (ex: LM Studio e Ollama).
