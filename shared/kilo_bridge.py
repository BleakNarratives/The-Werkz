import os
import json
import subprocess
import time
from datetime import datetime
from pathlib import Path

# Path to the centralized system events log
LOG_FILE = Path("/home/bleaknarratives/The-Werkz/Higgins/system_events.log")

def log_event(event):
    """Logs events to the central Higgins system events log."""
    with open(LOG_FILE, "a") as f:
        timestamp = datetime.now().isoformat(timespec='seconds')
        f.write(f"[{timestamp}] [KILO_BRIDGE] {event}\n")

def run_kilo_directive(directive_payload):
    """
    Bridge function to pass directives from Higgins/DirectiveHandshake
    to Kilo's CLI, with activity logging.
    """
    log_event(f"Executing directive: {directive_payload.get('directive_id', 'unknown')}")
    
    cmd = ["kilo", "run", json.dumps(directive_payload)]
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    log_event(f"Directive result code: {result.returncode}")
    if result.stderr:
        log_event(f"Directive error: {result.stderr.strip()}")
        
    return {"stdout": result.stdout, "stderr": result.stderr, "returncode": result.returncode}

if __name__ == "__main__":
    # Test connection
    print("Kilo bridge active and logging enabled.")
    log_event("Kilo bridge initiated.")
