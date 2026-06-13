import os
import sys
import shutil
import ctypes

def is_admin():
    try:
        return ctypes.windll.shell32.IsUserAnAdmin()
    except:
        return False

def print_banner():
    # Premium ANSI colors
    cyan = "\033[96m"
    white = "\033[97m"
    reset = "\033[0m"
    
    print(cyan + "  ┌────────────────────────────────────────────────────────┐")
    print("  │              " + white + "INSTALADOR DO AI - WORKSPACE" + cyan + "              │")
    print("  └────────────────────────────────────────────────────────┘" + reset)

def install():
    print_banner()
    
    green = "\033[92m"
    red = "\033[91m"
    yellow = "\033[93m"
    gray = "\033[90m"
    reset = "\033[0m"
    
    system_drive = os.environ.get('SystemDrive', 'C:')
    if not system_drive.endswith('\\'):
        system_drive += '\\'
    install_dir = os.path.join(system_drive, 'AI_Workspace')
    
    # Find current project root directory (parent of 'install')
    current_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    
    print(f"\n{gray}[*] Diretorios identificados:{reset}")
    print(f"    Origem:  {current_dir}")
    print(f"    Destino: {install_dir}")
    
    # 2. Copy workspace
    if current_dir != install_dir:
        print(f"\n{gray}[*] Copiando arquivos do workspace...{reset}")
        try:
            # Remove a versão antiga completamente para garantir uma instalação limpa
            if os.path.exists(install_dir):
                print(f"      -> Removendo versao antiga em {install_dir}...")
                shutil.rmtree(install_dir)
            
            os.makedirs(install_dir)
            
            # Copy items ignoring .git and install folder
            ignored = shutil.ignore_patterns('.git', 'install', '__pycache__')
            for item in os.listdir(current_dir):
                s = os.path.join(current_dir, item)
                d = os.path.join(install_dir, item)
                if item in ['.git', 'install', '__pycache__', 'AI_Workspace']:
                    continue
                if os.path.isdir(s):
                    shutil.copytree(s, d, ignore=ignored)
                else:
                    shutil.copy2(s, d)
            print(f"      {green}-> Workspace salvo com sucesso em {install_dir}{reset}")
        except Exception as e:
            print(f"  {red}[!] ERRO ao copiar arquivos: {e}{reset}")
            input("\nPressione Enter para sair...")
            sys.exit(1)
            
    # 3. Configure PowerShell Profiles
    user_profile = os.environ.get('USERPROFILE')
    documents_dir = os.path.join(user_profile, 'Documents')
    
    profile_paths = [
        os.path.join(documents_dir, 'WindowsPowerShell', 'Microsoft.PowerShell_profile.ps1'),
        os.path.join(documents_dir, 'PowerShell', 'Microsoft.PowerShell_profile.ps1')
    ]
    
    ajuda_path = os.path.join(install_dir, 'scripts', 'ajuda.ps1')
    
    # Code to insert into profiles
    profile_code = f"""
# region AI-WORKSPACE
function ajuda {{
    powershell -NoLogo -ExecutionPolicy Bypass -File "{ajuda_path}" -Language "pt"
}}

function help {{
    if ($args.Count -gt 0) {{
        Get-Help @args
    }} else {{
        powershell -NoLogo -ExecutionPolicy Bypass -File "{ajuda_path}" -Language "en"
    }}
}}
# endregion AI-WORKSPACE
"""
    
    for profile_path in profile_paths:
        profile_dir = os.path.dirname(profile_path)
        print(f"\n{yellow}[*] Configurando perfil: {profile_path}{reset}")
        
        try:
            if not os.path.exists(profile_dir):
                os.makedirs(profile_dir)
                print(f"      -> Diretorio de perfil criado.")
            
            if not os.path.exists(profile_path):
                with open(profile_path, 'w', encoding='utf-8-sig') as f:
                    f.write("")
                print(f"      -> Arquivo de perfil criado.")
                
            # Read current profile content
            with open(profile_path, 'r', encoding='utf-8-sig', errors='ignore') as f:
                content = f.read()
                
            # Clean old registration if exists
            import re
            if "# region AI-WORKSPACE" in content or "function ajuda" in content or "function help" in content:
                print(f"      -> Registro antigo detectado. Limpando...")
                content = re.sub(r'(?s)# region AI-WORKSPACE.*?# endregion AI-WORKSPACE', '', content)
                content = re.sub(r'(?s)function ajuda\s*\{.*?\}', '', content)
                content = re.sub(r'(?s)function help\s*\{.*?\}', '', content)
                content = content.strip()
                
            # Append new registration
            content = content + "\n" + profile_code.strip() + "\n"
            
            # Save profile as UTF-8 with BOM (utf-8-sig in Python)
            with open(profile_path, 'w', encoding='utf-8-sig') as f:
                f.write(content)
                
            print(f"      {green}[OK] Atalhos 'ajuda' e 'help' registrados com sucesso!{reset}")
        except Exception as e:
            print(f"      {red}[!] ERRO ao escrever no perfil: {e}{reset}")

    print(f"\n{yellow}Importante: Feche e abra o PowerShell novamente, ou execute o comando abaixo:")
    print(f"  . $PROFILE{reset}")
    input(f"\n{gray}Instalacao concluida! Pressione Enter para fechar...{reset}")

if __name__ == '__main__':
    # Enable ANSI escape sequences on Windows Console
    os.system("")
    install()
