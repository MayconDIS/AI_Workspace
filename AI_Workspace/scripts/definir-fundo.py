import os
import sys
import re
import json

def strip_comments(text):
    # Strip C-style comments from JSON
    pattern = re.compile(
        r'//.*?$|/\*.*?\*/|\'(?:\\.|[^\\\'])*\'|"(?:\\.|[^\\"])*"',
        re.DOTALL | re.MULTILINE
    )
    def replacer(match):
        s = match.group(0)
        if s.startswith('/'):
            return ""
        else:
            return s
    return pattern.sub(replacer, text)

def main():
    if len(sys.argv) < 2:
        print("Usage: python definir-fundo.py <image_path>")
        sys.exit(1)
        
    image_path = sys.argv[1].replace('/', '\\')
    if not os.path.exists(image_path):
        print(f"Error: Image path does not exist: {image_path}")
        sys.exit(1)
        
    local_app_data = os.environ.get('LOCALAPPDATA')
    if not local_app_data:
        print("Error: LOCALAPPDATA environment variable not set.")
        sys.exit(1)
        
    paths = [
        os.path.join(local_app_data, 'Packages', 'Microsoft.WindowsTerminal_8wekyb3d8bbwe', 'LocalState', 'settings.json'),
        os.path.join(local_app_data, 'Packages', 'Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe', 'LocalState', 'settings.json'),
        os.path.join(local_app_data, 'Microsoft', 'WindowsTerminal', 'settings.json')
    ]
    
    updated_any = False
    
    for path in paths:
        if not os.path.exists(path):
            continue
            
        print(f"Configuring terminal settings at: {path}")
        
        try:
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            clean_content = strip_comments(content)
            data = json.loads(clean_content)
            
            # Ensure profiles and defaults exist
            if 'profiles' not in data:
                data['profiles'] = {}
            if 'defaults' not in data['profiles'] or not isinstance(data['profiles']['defaults'], dict):
                data['profiles']['defaults'] = {}
                
            defaults = data['profiles']['defaults']
            defaults['backgroundImage'] = image_path
            defaults['backgroundImageOpacity'] = 0.50
            defaults['backgroundImageStretchMode'] = 'uniformToFill'



            defaults['backgroundImageTile'] = False
            
            # Write back updated settings.json
            with open(path, 'w', encoding='utf-8') as f:
                json.dump(data, f, indent=4, ensure_ascii=False)
                
            print(f"Successfully configured background image in: {path}")
            updated_any = True
        except Exception as e:
            print(f"Error configuring {path}: {str(e)}")
            
    if not updated_any:
        print("No active Windows Terminal configurations were found or modified.")

if __name__ == '__main__':
    main()
