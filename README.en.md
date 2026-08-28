# AI - Workspace ⚡

A central, modern PowerShell dashboard designed to make diagnostics, telemetry, cleanup, and maintenance of your Windows system easy directly from the console.

---

## 🚀 How It Works

The project is built around a main interactive dashboard (`ajuda.ps1`) that centralizes the execution of 13 independent utility tools in both Portuguese and English.

To make the experience as native and portable as possible, the project includes an installer (`instalar-ajuda.ps1`) that:

1. Copies the tools workspace to the central directory `C:\AI_Workspace` (on the active Windows drive).
2. Registers the `ajuda` command (for Portuguese) and the `help` command (for English) directly in your PowerShell profile (`$PROFILE`).

### 📦 Project Structure

* **`scripts/`**: Contains all PowerShell utility scripts.
  * **`ajuda.ps1`**: The main localized interactive menu (PT/EN).
  * **`instalar-ajuda.ps1`**: Global commands and workspace installer.
  * *13 other specialized scripts* (diagnostics, cleanup, energy, etc.).
* **`.planning/`**: Detailed planning history, checklists, and validation logs organized by development stage.

---

## 🛠️ Installation and Usage

### 1. Requirements

* Windows 10 or 11.
* Windows PowerShell 5.1 or PowerShell Core (pwsh).

### 2. Enabling Global Commands

You can automatically install the dashboard and enable global commands in two ways:

* **Quick Method (Double-Click)**: Go to the `install/` folder and double-click the `instalar.bat` file. It will try to run the modern Python installer, and if Python is not installed, it will automatically fall back to the PowerShell installer.
* **Via Terminal**: Run the following command in your terminal:

  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\instalar-ajuda.ps1
  ```

*Note: After installation, restart your console window or reload the PowerShell profile by running `. $PROFILE`.*

### 3. How to Launch the Menus

* **In Portuguese**: Simply type `ajuda` anywhere in the console.
* **In English**: Simply type `help` anywhere in the console. (Note: The utility preserves native `help` functionality if you pass arguments, e.g., `help Get-Service`).

---

## 📊 Included Tools (Central Menu)

The tools are divided into three main categories organized sequentially (1 to 13):

### 1. Diagnostics & Monitoring

* **[1] Boot Audit (Startup Apps)**: Analyzes programs that launch with Windows to diagnose boot slowdowns.
* **[2] Network Diagnostics (Ping/Ports)**: Analyzes network latency, routes, and lists open TCP ports along with their owning processes.
* **[3] Scan Wi-Fi Networks (Ideal Channel)**: Scans nearby wireless networks and suggests the best free channels in 2.4GHz and 5GHz.
* **[4] Hardware Monitor (CPU/RAM)**: Real-time telemetry of major processor and RAM memory metrics.

### 2. Cleanup & Disk Space

* **[5] Find Duplicate Files (Unified)**: Searches for duplicate files using SHA-256 hash. Offers Fast (normal, user folder) or Deep (advanced, C: drive) modes.
* **[6] Scan Used Space (Unified)**: Maps disk space and folder sizes. Offers Fast (limit depth to 4 in user folder) or Deep (full recursive scan on C: drive) modes.
* **[7] Clean Temporary Files (Prefetch/Temp)**: Deep cleans system caches and orphaned files to reclaim gigabytes of space.
* **[8] Organize Downloads Folder**: Automatically organizes files in the Downloads folder into Images, Videos, Documents, Archives, and Code directories.

### 3. Maintenance & Optimization

* **[9] Manage Screen Layouts (Workspace)**: Utility to save and restore window layouts and quick workspace setups.
* **[10] System Optimizer (Safe)**: Safely disables intrusive telemetries, removes bloatware, and creates system restore points.
* **[11] System Repair (SFC/DISM)**: Performs health checks and restores the Windows Component Store using SFC and DISM tools.
* **[12] Manage Power Plans**: Lists and changes active power plans with dynamic visual highlight.
* **[13] Eject External Storage (SSD/USB)**: Safely ejects external SSDs and flash drives (even when in use), closing file handles using native CIM/WMI API and handling AutoPlay.

---

## 🎨 Console Design

The central console panel was designed to be aesthetically premium, durable, and clean:

* **Dynamic Borders**: Uses a padding calculation algorithm to dynamically align Unicode box-drawing borders (`┌ ─ ┐ │ └ ┘`) and titles to a precise 56-character width, regardless of text length or selected language.
* **Universal Font Compatibility**: Box characters and files were saved with **UTF-8 with BOM** encoding and use classic symbols that prevent rendering issues on legacy consoles using bitmap fonts (Raster Fonts).
* **Execution Independence**: Each child script is launched isolated in a dedicated PowerShell process. This way, pressing `Ctrl+C` in a tool will not crash the main menu, returning you cleanly to the dashboard.

---

## 📄 License

Released under the **MIT License** — see the [`LICENSE`](LICENSE) file for the full text.

In practice: you may use, copy, modify, merge, publish, distribute and sublicense this software,
including for commercial purposes, as long as you keep the copyright notice and the license text.
The software is provided "as is", without warranty of any kind.
