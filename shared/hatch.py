import sys
import os
import json
import importlib

REGISTRY_PATH = "/home/bleaknarratives/The-Werkz/Higgins/semantic_registry.json"

def load_registry():
    """Loads the Whorl registry map."""
    try:
        with open(REGISTRY_PATH, 'r') as f:
            return json.load(f)
    except FileNotFoundError:
        return {}

def hatch_import(module_name, dna_tag):
    """
    Self-healing import shim.
    Tries standard import first. If it fails, looks up the DNA tag in the Whorl registry.
    """
    try:
        # Step 1: Try the standard Python import behavior first
        return importlib.import_module(module_name)
    except ModuleNotFoundError:
        print(f"[Floor Hatch] Standard import failed for '{module_name}'. Accessing Whorl registry...")
        
        # Step 2: Look up the DNA tag in the registry
        registry = load_registry()
        if dna_tag not in registry:
            raise ImportError(f"[Floor Hatch] Critical Failure: DNA Tag {dna_tag} not found in registry.")
            
        file_path = registry[dna_tag]
        
        if not os.path.exists(file_path):
            raise ImportError(f"[Floor Hatch] File associated with {dna_tag} no longer exists at recorded path: {file_path}. Please re-run the backtagger.")
            
        # Step 3: Extract the directory and dynamically add it to sys.path
        module_dir = os.path.dirname(file_path)
        if module_dir not in sys.path:
            sys.path.append(module_dir)
            
        # Step 4: Extract the actual file name without the .py extension to import it
        actual_module_name = os.path.basename(file_path).replace('.py', '')
        
        print(f"[Floor Hatch] Semantic link established. Importing from {module_dir}")
        return importlib.import_module(actual_module_name)
