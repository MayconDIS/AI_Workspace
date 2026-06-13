# Plano de Implementação - Correções e Melhorias no Ejetor de SSD Externo

Este plano descreve as correções de compatibilidade, detecção e usabilidade de ejeção de drives USB/externos (`eject_drive.ps1`) para suportar SSDs modernos e garantir compatibilidade no PowerShell 7.

## Mudanças Propostas

### 1. Detecção de SSDs Externos com UASP

* **Problema**: SSDs externos modernos que utilizam UASP (USB Attached SCSI Protocol) são identificados pelo Windows como barramento `SCSI` em vez de `USB`. A consulta padrão via `Get-Disk` ignorava esses dispositivos.
* **Solução**: Modificar a filtragem de volumes para que, caso a propriedade `BusType` do disco não seja `USB`, consulte a interface física do dispositivo via WMI (`Win32_DiskDrive`). Se o WMI reportar a interface como `USB`, o drive é considerado USB e exibido normalmente.

### 2. Correção de Array Escalar no PowerShell

* **Problema**: Se apenas um único dispositivo USB estivesse conectado, o PowerShell poderia tratá-lo como um escalar (em vez de um array/coleção), fazendo com que `.Count` retornasse `$null` e pulasse o loop de renderização do menu.
* **Solução**: Envolver a busca do pipeline na diretiva `@(...)` para forçar o resultado a ser sempre um array.

### 3. Compatibilidade do Cmdlet `Dismount-Volume` no PowerShell 7

* **Problema**: O cmdlet `Dismount-Volume` faz parte do módulo `Storage` do Windows que por vezes falha ao carregar no PowerShell 7 (Core).
* **Solução**: Implementar um sistema de fallback de 2 níveis:
  1. Se `Dismount-Volume` não for encontrado localmente, o script chama o PowerShell 5.1 (`powershell.exe`) clássico nos bastidores.
  2. Se a compatibilidade falhar, usa o utilitário nativo do Windows `diskpart.exe` para colocar o disco temporariamente offline (forçando o fechamento de arquivos) e depois online novamente.

### 4. Controle do AutoPlay (Explorador de Arquivos abrindo após ejeção)

* **Problema**: Trazer o disco de volta ao estado Online no fallback de desmontagem força o Windows a remontá-lo, o que ativa o AutoPlay e abre a pasta do SSD na tela, dando a falsa sensação de que a ejeção falhou e causando incômodo visual.
* **Solução**: Implementar uma **tripla blindagem de AutoPlay** durante o fallback do Diskpart:
  1. Pausar temporariamente o serviço do sistema de AutoPlay do Windows (`ShellHWDetection`) durante o comando online.
  2. Modificar o registro do usuário (`DisableAutoplay = 1`) para inibir a ativação automática.
  3. Criar um loop ultrarrápido (a cada 20ms por 2 segundos) usando um único objeto COM do shell que busca e encerra silenciosamente qualquer janela do Explorer que tente abrir para a unidade.

### 5. Exclusão de Discos do Sistema e Boot (Segurança)

* **Problema**: A detecção robusta de UASP/SCSI podia erroneamente qualificar o SSD interno principal do sistema (onde o Windows e o próprio repositório rodam, normalmente a unidade C:) como um disco de armazenamento externo removível, listando-o no menu de ejeção.
* **Solução**: Inserir validações explícitas que consultam `$partition.IsSystem`, `$partition.IsBoot`, `$disk.IsSystem` e `$disk.IsBoot`. Se qualquer uma dessas propriedades for verdadeira, o drive é ignorado e nunca listado no painel, impedindo ejeções acidentais e desestabilizações no sistema.
