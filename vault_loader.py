import os
from pathlib import Path
from dotenv import load_dotenv

def init_vault():
    """
    Explicitly loads environment variables from the custom .env.vault file.
    Returns True if successfully loaded, False otherwise.
    """
    vault_path = Path("/home/bleaknarratives/The-Werkz/.env.vault")
    
    if not vault_path.exists():
        print(f"[Vault Warning] Vault file not found at: {vault_path}")
        return False
        
    # Load environment variables from the specified path
    load_dotenv(dotenv_path=vault_path)
    print(f"[Vault] Successfully loaded environment variables from {vault_path.name}")
    return True

if __name__ == "__main__":
    # Quick test execution
    init_vault()
    print("Loaded Groq Key Placeholder:", os.getenv("GROQ_API_KEY"))
