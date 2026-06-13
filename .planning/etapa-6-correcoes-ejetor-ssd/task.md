# Checklist - Etapa 6 (Correções e Melhorias no Ejetor de SSD Externo)

- [x] Corrigir bug do array de drive único usando `@(...)`
- [x] Implementar busca de UASP/SCSI com interface física USB via WMI
- [x] Implementar fallback do cmdlet `Dismount-Volume` via PowerShell clássico 5.1
- [x] Implementar fallback definitivo via offline/online usando `diskpart.exe`
- [x] Implementar loop de interceptação rápida (50ms) para fechar pasta do Explorer aberta pelo AutoPlay
- [x] Testar e validar o comportamento de ejeção com e sem concorrência de handles abertos
- [x] Excluir explicitamente discos e partições de sistema/boot (como a unidade C:) para segurança do usuário
- [x] Implementar tripla blindagem de AutoPlay no fallback (parada do serviço ShellHWDetection, registro DisableAutoplay e loop COM persistente a cada 20ms)
- [x] Corrigir erro de ordem de instrução executável antes do param em ajuda.ps1, viabilizando o parâmetro de idioma e a diferenciação entre ajuda (PT) e help (EN)
