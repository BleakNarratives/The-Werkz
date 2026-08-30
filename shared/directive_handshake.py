import os
import json
import uuid
import shutil
from pathlib import Path
from typing import Optional, Dict, Any

class HandshakeManager:
    """Manages mandatory agent communication via a filesystem handshake."""
    
    def __init__(self, base_dir: str = "/home/bleaknarratives/.rootbase_bus"):
        self.base_dir = Path(base_dir)
        self.pending_dir = self.base_dir / "pending"
        self.active_dir = self.base_dir / "active"
        
        # Ensure the base directories exist on initialization
        self.pending_dir.mkdir(parents=True, exist_ok=True)
        self.active_dir.mkdir(parents=True, exist_ok=True)

    def send_directive(self, target_agent: str, payload: Dict[str, Any]) -> str:
        """Writes a new directive to the target agent's pending queue."""
        target_pending = self.pending_dir / target_agent
        target_pending.mkdir(exist_ok=True)
        
        # Generate a unique ID for the directive
        directive_id = f"dir_{uuid.uuid4().hex[:8]}"
        file_path = target_pending / f"{directive_id}.json"
        
        # Write the payload to the filesystem
        with open(file_path, "w", encoding="utf-8") as f:
            json.dump(payload, f, indent=2)
            
        return directive_id

    def acknowledge_next_directive(self, agent_name: str) -> Optional[Dict[str, Any]]:
        """Claims the oldest pending directive and moves it to the active queue."""
        agent_pending = self.pending_dir / agent_name
        if not agent_pending.exists():
            return None
            
        # Locate all pending JSON files and sort by creation time (oldest first)
        pending_files = sorted(agent_pending.glob("*.json"), key=os.path.getctime)
        
        if not pending_files:
            return None
            
        target_file = pending_files[0]
        # Prefix the active file with the agent name to avoid collisions in the shared active folder
        active_file = self.active_dir / f"{agent_name}_{target_file.name}"
        
        # Atomic move completes the handshake
        shutil.move(str(target_file), str(active_file))
        
        # Load and return the claimed directive
        with open(active_file, "r", encoding="utf-8") as f:
            return json.load(f)
