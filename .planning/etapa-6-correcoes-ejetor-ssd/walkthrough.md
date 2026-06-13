# Walkthrough - Correções e Melhorias no Ejetor de SSD Externo

Nesta etapa, corrigimos problemas de detecção de hardware (UASP), compatibilidade de comandos no PowerShell 7 e comportamento visual (AutoPlay) ao ejetar com sucesso dispositivos de armazenamento externo.

## Mudanças Realizadas

### 1. Atualização do Script de Ejeção

* **Arquivos modificados**:
  * [eject_drive.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/eject_drive.ps1) (origem do repositório)
  * [eject_drive.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/AI_Workspace/scripts/eject_drive.ps1) (cópia aninhada no repositório)
  * [eject_drive.ps1](file:///C:/AI_Workspace/scripts/eject_drive.ps1) (caminho instalado do sistema)

### 2. Codificação do Console e Correção de Parâmetros

* **Arquivos modificados**:
  * [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/scripts/ajuda.ps1)
  * [ajuda.ps1](file:///c:/Users/mayco/Documents/GitHub/AI_Workspace/AI_Workspace/scripts/ajuda.ps1)
  * [ajuda.ps1](file:///C:/AI_Workspace/scripts/ajuda.ps1)
* **Ajuste**: 
  * Adicionada a instrução `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` para garantir que caracteres especiais e acentuações não fiquem corrompidos no console do Windows.
  * **Correção de Ordem de Instruções**: O comando executável `[Console]::OutputEncoding` estava posicionado **antes** do bloco `param(...)` de parâmetros do script `ajuda.ps1`. No PowerShell, qualquer declaração executável ativa antes do bloco `param(...)` invalida a leitura de parâmetros passados externamente. Corrigimos isso movendo a configuração de codificação para baixo do bloco `param(...)`. Agora, o script recebe o parâmetro de idioma perfeitamente, permitindo que a função `help` abra o menu em inglês e a função `ajuda` abra em português de forma 100% nativa.

---

## Resultados dos Testes

1. **Detecção UASP e Segurança do Sistema**: SSD externo plugado e reconhecido sob barramento SCSI é detectado com sucesso devido à verificação estendida via WMI `Win32_DiskDrive`, PNPDeviceID e Driver Service (`UASPstor` / `USBSTOR`). Ao mesmo tempo, discos e partições de sistema e boot (como a unidade `C:`) são **explicitamente excluídos** (`IsSystem` ou `IsBoot`), impedindo que o drive principal do sistema seja listado para ejeção acidental.
2. **Métodos de Desmontagem via CIM/WMI (Primários)**: O script utiliza o método `Dismount` forçado nas classes nativas `Win32_Volume` (WMI clássico) e `MSFT_Volume` (WMI modernizado). Isso realiza a ejeção diretamente a nível de sistema operacional, mantendo o disco online mas liberado das travas, impedindo por completo a abertura de qualquer janela do Explorer.
3. **Fallback Automático com Tripla Proteção de AutoPlay**: Caso as APIs nativas falhem (por travas profundas do sistema de arquivos), o script executa o fallback do `diskpart` (ciclo offline/online) aplicando 3 camadas de blindagem contra o AutoPlay:
   - **Camada 1**: Pausa temporariamente o serviço de AutoPlay do Windows (`ShellHWDetection`).
   - **Camada 2**: Modifica o registro do usuário (`DisableAutoplay = 1`) temporariamente para desativar a reação do Explorer.
   - **Camada 3**: Inicia um loop ultrarrápido (a cada 20ms) usando uma instância única de objeto COM `Shell.Application` para fechar imediatamente qualquer janela residual do Explorer que tente abrir para a unidade correspondente.
