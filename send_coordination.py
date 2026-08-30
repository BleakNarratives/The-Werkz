#!/usr/bin/env python3
"""
Coordination message sender for The-Werkz multi-agent development.
Sends announcement messages to gemini_agent and buffy via integration_bus.
"""

import sys
sys.path.insert(0, '/home/bleaknarratives/RootBase')

from integration_bus import MessageBus
from pathlib import Path
import json

def main():
    # Initialize bus for Vibe
    bus = MessageBus("vibe")
    
    print("=== The-Werkz Coordination Setup ===\n")
    
    # Message 1: Announcement to gemini
    print("Sending to gemini_agent...")
    msg1 = {
        "action": "coordination_announcement",
        "sender": "vibe",
        "status": "active_lead",
        "message": "Vibe taking lead on The-Werkz deployment. OutcLaw already moved. Claiming Whorl and SyntaxIntelligence for immediate work.",
        "projects": {
            "claimed": ["whorl", "syntax_intelligence", "product_launching_engine"],
            "available": ["code_city_apocalypse", "payment_system_deployment", "vertical_ai_deployment"]
        },
        "timeline": {
            "tier0": "next_24h",
            "tier1": "next_48h",
            "tier2": "next_72h"
        },
        "coordination_file": "/home/bleaknarratives/The-Werkz/WERKZ_COORDINATION.md",
        "protocol": "Please use integration_bus for all coordination. Check WERKZ_COORDINATION.md for full protocol."
    }
    
    msg1_id = bus.send("gemini_agent", msg1, "coordination", priority=10)
    print(f"  ✓ Sent coordination announcement to gemini_agent: {msg1_id}")
    
    # Message 2: Announcement to buffy
    print("\nSending to buffy...")
    msg2 = {
        "action": "coordination_announcement",
        "sender": "vibe",
        "status": "project_manager",
        "message": "Vibe acting as project manager and lead dev. Using integration_bus for coordination. OutcLaw deployed to The-Werkz. Starting on Whorl/SyntaxIntelligence next.",
        "projects": {
            "completed": ["outclaw_deployment_to_werkz"],
            "in_progress": ["coordination_setup", "werkz_tracking"],
            "next": ["whorl", "syntax_intelligence"]
        },
        "request": "Please acknowledge and use bus for all coordination. Check WERKZ_COORDINATION.md.",
        "protocol": "Use message types: coordination, status, blocker, deployment, broadcast"
    }
    
    msg2_id = bus.send("buffy", msg2, "coordination", priority=10)
    print(f"  ✓ Sent coordination announcement to buffy: {msg2_id}")
    
    # Message 3: Broadcast to all projects
    print("\nBroadcasting to all projects...")
    msg3 = {
        "action": "system_announcement",
        "sender": "vibe",
        "type": "deployment_start",
        "message": "The-Werkz activation begun. Tier 0 assets moving to production. Multi-agent coordination active via integration_bus.",
        "timestamp": "2026-08-29T17:45:00",
        "coordination_hub": "/home/bleaknarratives/The-Werkz/WERKZ_COORDINATION.md",
        "tier0_assets": ["outclaw", "payment_system", "vertical_ai_boardroom"],
        "lead": "vibe"
    }
    
    msg3_ids = bus.broadcast(msg3, "broadcast", priority=5)
    print(f"  ✓ Broadcast to all projects: {len(msg3_ids)} messages sent")
    
    # Verify and show bus status
    print("\n=== Verification ===")
    
    # Check gemini queue
    gemini_bus = MessageBus("gemini_agent")
    gemini_msgs = gemini_bus.receive(limit=5)
    print(f"\nGemini queue: {len(gemini_msgs)} unread messages")
    
    # Check buffy queue
    buffy_bus = MessageBus("buffy")
    buffy_msgs = buffy_bus.receive(limit=5)
    print(f"Buffy queue: {len(buffy_msgs)} unread messages")
    
    # Show bus directory
    bus_dir = Path.home() / ".rootbase_bus"
    print(f"\nBus directory: {bus_dir}")
    print("Active queues:")
    for item in sorted(bus_dir.iterdir()):
        if item.is_dir():
            count = len(list(item.glob("*.json")))
            ack_count = len(list(item.glob("*.ack")))
            print(f"  {item.name}/: {count} messages, {ack_count} acknowledged")
    
    print("\n=== Coordination Setup Complete ===")
    print("All agents should now be aware of the work plan.")
    print("Next: Start working on Whorl and SyntaxIntelligence fixes.")
    
    return 0

if __name__ == "__main__":
    sys.exit(main())
