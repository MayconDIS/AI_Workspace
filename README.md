# AI - Workspace ⚡

Um painel central e moderno em PowerShell projetado para facilitar o diagnóstico, telemetria, limpeza e manutenção do seu sistema Windows diretamente a partir do console.

---

## 🚀 Como Funciona?

O projeto é construído em torno de um painel interativo principal (`ajuda.ps1`) que centraliza a execução de 13 ferramentas utilitárias independentes. 

Para tornar a experiência o mais nativa e ágil possível, o projeto inclui um instalador (`instalar-ajuda.ps1`) que registra o comando wrapper global `ajuda` diretamente no seu perfil do PowerShell (`$PROFILE`).

### 📦 Estrutura do Projeto

* **`scripts/`**: Contém todos os scripts utilitários em PowerShell.
  * **`ajuda.ps1`**: O menu principal interativo em caixas.
  * **`instalar-ajuda.ps1`**: Instalador do atalho global no perfil do usuário.
  * *Outros 13 scripts especializados* (diagnóstico, limpeza, auditorias, etc.).
* **`.planning/`**: Histórico detalhado de planejamento, listas de tarefas e logs de validação organizados por etapa de desenvolvimento.
* **`.agents/`**: Skills e ferramentas integradas usadas pelos agentes de IA para manutenção e evolução do repositório.

---

## 🛠️ Instalação e Uso

### 1. Requisitos
* Windows 10/11.
* PowerShell 5.1 ou superior.

### 2. Ativação do Comando Global
Para conseguir digitar apenas `ajuda` em qualquer diretório do seu terminal para abrir o menu, execute o script de instalação:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\mayco\Documents\GitHub\AI_Workspace\scripts\instalar-ajuda.ps1
```

*Nota: Após a instalação, reinicie a janela do console ou recarregue o perfil executando `. $PROFILE`.*

### 3. Execução Direta
Caso prefira rodar sem instalar o atalho:
```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\mayco\Documents\GitHub\AI_Workspace\scripts\ajuda.ps1
```

---

## 📊 Ferramentas Inclusas (Menu Central)

As ferramentas estão divididas em três categorias principais de forma organizada e limpa:

### 1. Diagnóstico & Monitoramento
* **[1] Auditoria de Boot (Iniciando Apps)**: Analisa os programas que iniciam junto com o Windows para diagnosticar lentidões.
* **[4] Diagnóstico de Rede (Ping/Portas)**: Analisa latência, rotas de rede e lista as portas TCP abertas com seus respectivos processos donos.
* **[7] Escanear Redes Wi-Fi (Canal Ideal)**: Examina canais de redes sem fio próximas e sugere os melhores canais livres em 2.4GHz e 5GHz.
* **[10] Monitor de Hardware (CPU/RAM)**: Telemetria em tempo real das principais métricas do processador e memória RAM do notebook.

### 2. Limpeza & Espaço de Disco
* **[2] Caçar Duplicatas na Raiz C:\ (Profundo)**: Varredura de arquivos duplicados em toda a unidade principal utilizando hash SHA-256.
* **[3] Caçar Duplicatas no Usuário (Rápido)**: Varredura ágil de duplicatas limitada à pasta pessoal do usuário (`%USERPROFILE%`).
* **[5] Escanear Espaço da Raiz C:\ (Profundo)**: Lista os maiores diretórios e arquivos que estão consumindo espaço na unidade `C:`.
* **[6] Escanear Espaço do Usuário (Rápido)**: Mapeamento de tamanho e espaço ocupado restrito à pasta do usuário.
* **[9] Limpar Arquivos Temporários (Prefetch/Temp)**: Limpeza profunda de caches e arquivos órfãos do sistema liberando gigabytes de espaço.
* **[11] Organizar pasta de Downloads**: Classifica arquivos da pasta Downloads em diretórios de Imagens, Vídeos, Documentos, Compactados e Código.

### 3. Manutenção & Otimização
* **[8] Gerenciar Layout de Telas (Workspace)**: Utilitário para salvar e restaurar layouts de janelas e configurações rápidas de workspace.
* **[12] Otimizador de Sistema (Seguro)**: Desativa telemetrias intrusivas de forma segura, remove bloatwares e cria pontos de restauração.
* **[13] Reparo do Sistema (SFC/DISM)**: Executa checagem de saúde e restauração da Component Store do Windows via ferramentas SFC e DISM.

---

## 🎨 Design do Console

O painel central de console foi projetado para ser esteticamente premium, durável e limpo:
* **Bordas Dinâmicas**: Utiliza um algoritmo que calcula o preenchimento de espaços (`padding`) de forma dinâmica, garantindo que as bordas de desenho de caixa Unicode (`╭ ─ ╮ │ ╰ ╯`) alinhem-se sempre com precisão pixel-perfect, independentemente da fonte ou tamanho da janela.
* **Codificação Segura**: Força a codificação de saída `UTF-8` nativa do console para evitar erros de renderização de caracteres acentuados ou emojis em terminais legados.
* **Independência de Execução**: Cada script secundário é iniciado de forma isolada em um processo PowerShell dedicado. Com isso, interromper uma tarefa usando `Ctrl+C` não derruba o menu principal, retornando você de forma limpa ao painel central.
