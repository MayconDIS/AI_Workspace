# Plano de Implementação - Redesign do Layout do Painel Central

Este plano descreve o redesign do menu principal do script `ajuda.ps1` para um layout moderno, em caixas com bordas arredondadas e divisores categorizados. O alinhamento das bordas é calculado dinamicamente para garantir uma exibição pixel-perfect independente do comprimento do texto ou do tamanho/fonte do console do usuário.

## User Review Required

> [!NOTE]
> O novo layout utilizará caracteres Unicode de desenho de caixa (`╭`, `─`, `╮`, `│`, `├`, `┤`, `╰`, `╯`) e emojis. Para garantir que esses caracteres e emojis sejam exibidos corretamente, configuraremos explicitamente a codificação de saída do console para UTF-8 (`[Console]::OutputEncoding = [System.Text.Encoding]::UTF8`).

## Open Questions

Sem perguntas abertas. O layout foi desenvolvido para ser uma melhoria estética direta sobre a versão anterior.

## Proposed Changes

### Menu Principal

#### [MODIFY] [ajuda.ps1](file:///c:/AI_Workspace/scripts/ajuda.ps1)

* Adição das funções auxiliares de desenho dinâmico:
  * `Write-MenuLine`: Desenha um item de menu com numeração e texto alinhados e preenchimento automático de espaços.
  * `Write-BoxText`: Imprime textos ou linhas vazias centralizados ou alinhados dentro da caixa.
  * `Write-BoxDivider`: Cria linhas divisórias horizontais com títulos integrados para organizar as categorias.
  * `Write-BoxHeader` e `Write-BoxFooter`: Desenham as bordas superior e inferior arredondadas do painel.
* Substituição do bloco estático de escrita por chamadas limpas às funções de desenho.
* Configuração de codificação UTF-8 ativa durante a exibição do menu.
* Ajuste do prompt de comando do usuário para ser exibido em cores utilizando `Write-Host -NoNewline`.

---

## Verification Plan

### Automated Tests
- Validação da sintaxe estática do script `ajuda.ps1` utilizando o parser AST do PowerShell.
  ```powershell
  $errors = $null
  [System.Management.Automation.Language.Parser]::ParseFile("C:\AI_Workspace\scripts\ajuda.ps1", [ref]$null, [ref]$errors)
  if ($errors) { Write-Error $errors } else { "Sintaxe OK" }
  ```

### Manual Verification
- Executar `ajuda.ps1` localmente no terminal PowerShell e verificar visualmente:
  1. A simetria das bordas direita e esquerda (alinhamento vertical perfeito).
  2. A correta renderização dos emojis e caracteres especiais.
  3. A funcionalidade da seleção de opções e tratamento de opções inválidas.
