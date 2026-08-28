# AI - Workspace ⚡

Um painel central e moderno em PowerShell projetado para facilitar o diagnóstico, telemetria, limpeza e manutenção do seu sistema Windows diretamente a partir do console.

---

## 🚀 Como Funciona?

O projeto é construído em torno de um painel interativo principal (`ajuda.ps1`) que centraliza a execução de 13 ferramentas utilitárias independentes em português e inglês.

Para tornar a experiência o mais nativa e portátil possível, o projeto inclui um instalador (`instalar-ajuda.ps1`) que:

1. Copia o workspace de ferramentas para o diretório central `C:\AI_Workspace` (na unidade ativa do Windows).
2. Registra o comando `ajuda` (em português) e o comando `help` (em inglês) diretamente no seu perfil do PowerShell (`$PROFILE`).

### 📦 Estrutura do Projeto

* **`scripts/`**: Contém todos os scripts utilitários em PowerShell.
  * **`ajuda.ps1`**: O menu principal interativo localizado (PT/EN).
  * **`instalar-ajuda.ps1`**: Instalador do workspace e dos comandos globais.
  * *Outros 13 scripts especializados* (diagnóstico, limpeza, energia, etc.).
* **`.planning/`**: Histórico detalhado de planejamento, listas de tarefas e logs de validação organizados por etapa de desenvolvimento.

---

## 🛠️ Instalação e Uso

### 1. Requisitos

* Windows 10 ou 11.
* Windows PowerShell 5.1 ou PowerShell Core (pwsh).

### 2. Ativação dos Comandos Globais

Você pode instalar o painel de forma automática e habilitar os comandos globais de duas maneiras:

* **Método Rápido (Dois Cliques)**: Vá na pasta `install/` e dê dois cliques no arquivo `instalar.bat`. Ele tentará executar o instalador moderno em Python e, se você não tiver o Python instalado, fará o fallback automático executando o instalador via PowerShell.
* **Via Terminal**: Execute o seguinte comando no terminal:

  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\instalar-ajuda.ps1
  ```

*Nota: Após a instalação, reinicie a janela do console ou recarregue o perfil do PowerShell executando `. $PROFILE`.*

### 3. Como Executar os Menus

* **Em Português**: Digite apenas `ajuda` em qualquer local do console.
* **Em Inglês**: Digite apenas `help` em qualquer local do console. (Nota: O utilitário preserva a funcionalidade do `help` nativo se você passar parâmetros, ex: `help Get-Service`).

---

## 📊 Ferramentas Inclusas (Menu Central)

As ferramentas estão divididas em três categorias principais de forma organizada e sequencial (1 a 13):

### 1. Diagnóstico & Monitoramento

* **[1] Auditoria de Boot (Iniciando Apps)**: Analisa os programas que iniciam junto com o Windows para diagnosticar lentidões.
* **[2] Diagnóstico de Rede (Ping/Portas)**: Analisa latência, rotas de rede e lista as portas TCP abertas com seus respectivos processos donos.
* **[3] Escanear Redes Wi-Fi (Canal Ideal)**: Examina canais de redes sem fio próximas e sugere os melhores canais livres em 2.4GHz e 5GHz.
* **[4] Monitor de Hardware (CPU/RAM)**: Telemetria em tempo real das principais métricas do processador e memória RAM do notebook.

### 2. Limpeza & Espaço de Disco

* **[5] Caçar Arquivos Duplicados (Unificado)**: Busca por arquivos duplicados por hash SHA-256. Oferece os modos Rápido (normal, pasta de usuário) ou Profundo (avançado, unidade C:).
* **[6] Escanear Espaço Ocupado (Unificado)**: Mapeamento de tamanho e espaço ocupado no disco. Oferece os modos Rápido (limite de profundidade 4 na pasta de usuário) ou Profundo (varredura recursiva completa na unidade C:).
* **[7] Limpar Arquivos Temporários (Prefetch/Temp)**: Limpeza profunda de caches e arquivos órfãos do sistema liberando gigabytes de espaço.
* **[8] Organizar pasta de Downloads**: Classifica arquivos da pasta Downloads em diretórios de Imagens, Vídeos, Documentos, Compactados e Código.

### 3. Manutenção & Otimização

* **[9] Gerenciar Layout de Telas (Workspace)**: Utilitário para salvar e restaurar layouts de janelas e configurações rápidas de workspace.
* **[10] Otimizador de Sistema (Seguro)**: Desativa telemetrias intrusivas de forma segura, remove bloatwares e cria pontos de restauração.
* **[11] Reparo do Sistema (SFC/DISM)**: Executa checagem de saúde e restauração da Component Store do Windows via ferramentas SFC e DISM.
* **[12] Gerenciar Planos de Energia**: Lista e altera os planos de energia ativos do computador com destaque visual dinâmico.
* **[13] Ejetar Armazenamento Externo (SSD/USB)**: Ejeta de forma segura SSDs e pendrives (mesmo em uso), fechando handles de arquivos via API nativa CIM/WMI e controlando o AutoPlay.

---

## 🎨 Design do Console

O painel central de console foi projetado para ser esteticamente premium, durável e limpo:

* **Bordas Dinâmicas**: Utiliza um algoritmo que calcula o preenchimento de espaços (`padding`) de forma dinâmica, garantindo que as bordas de desenho de caixa Unicode (`┌ ─ ┐ │ └ ┘`) e títulos alinhem-se sempre com precisão *pixel-perfect* de 56 caracteres de largura, independente do idioma ou comprimento do texto.
* **Compatibilidade Universal de Fontes**: Os caracteres de caixa e os arquivos foram salvos com codificação **UTF-8 com BOM** e usam símbolos clássicos que evitam quebras de layout e renderização em consoles usando fontes bitmap legado (Raster Fonts).
* **Independência de Execução**: Cada script secundário é iniciado de forma isolada em um processo PowerShell dedicado. Com isso, interromper uma tarefa usando `Ctrl+C` não derruba o menu principal, retornando você de forma limpa ao painel central.

---

## 📄 Licença

Distribuído sob a **Licença MIT** — veja o arquivo [`LICENSE`](LICENSE) para o texto completo.

Na prática: você pode usar, copiar, modificar, mesclar, publicar, distribuir e sublicenciar este
software, inclusive para fins comerciais, desde que mantenha o aviso de copyright e o texto da
licença. O software é fornecido "como está", sem garantias.
