# Vibe Distributed Systems & Cross-Device Management Skill
*Concept Document - Multi-Device Workspace Synchronization*

---

## EXECUTIVE SUMMARY

**Problem:** Developers work across multiple devices (laptop, desktop, server, Raspberry Pi, cloud instances) but Vibe currently treats each as an isolated environment. API keys, skills, configurations, and workspace state don't sync across devices.

**Solution:** A Vibe skill that enables:
- Unified identity across devices
- Shared API key management
- Skill synchronization
- Workspace state sharing
- Distributed task orchestration

**Value Proposition:** 
- Seamless multi-device development
- Efficient API key usage (shared rate limits)
- Consistent skill sets everywhere
- Work from anywhere, resume anywhere

---

## USE CASES

### 1. The Multi-Device Developer
```
Scenario: You start a project on your laptop at a coffee shop,
then want to continue on your desktop at home with more compute.

Current: Manual copy/paste of files, re-install skills, re-configure API keys
Future: Everything syncs automatically. Open Vibe on desktop, project ready
```

### 2. The API Key Manager
```
Scenario: You have $100/month Groq budget. Your laptop uses 50%, 
desktop uses 50%, but they don't share the limit.

Current: Wasted budget, or manual key rotation
Future: Shared key pool, intelligent rate limiting across devices
```

### 3. The Team Lead with Multiple Machines
```
Scenario: You have a powerful server for training, laptop for coding,
Raspberry Pi for monitoring.

Current: Three separate Vibe environments to maintain
Future: One unified workspace, tasks auto-routed to right device
```

### 4. The Cloud Instance User
```
Scenario: Spin up a cloud VM for heavy computation, but want
to keep your local environment clean.

Current: Manual setup each time
Future: Clone your workspace to cloud, run task, sync results back
```

---

## PROPOSED SKILL: `vibe-sync`

### Core Features

#### 1. **Unified Identity System**
```yaml
# ~/.vibe/config/identity.yaml
user_id: "user-abc123"
device_name: "laptop-main"
device_id: "dev-xyz789"
association_token: "shared-secret-hash"
```

**How it works:**
- First Vibe login on any device generates a user_id
- Subsequent logins on new devices can associate via token
- All devices share the same user_id but have unique device_id

#### 2. **API Key Vault (Shared or Per-Device)**
```yaml
# ~/.vibe/vault/api_keys.yaml
# Shared keys (accessible by all devices)
shared:
  groq:
    key: "gsk_..."
    rate_limit: 30/rpm
    usage_this_month: 15000
    shared_across: ["laptop-main", "desktop-home", "server-cloud"]
  
  stripe:
    key: "sk_test_..."
    environment: "production"
    shared_across: ["laptop-main", "desktop-home"]

# Per-device keys (only on this device)
local:
  github:
    token: "ghp_..."
    device_only: true
```

**Features:**
- Mark keys as `shared` or `local`
- Automatic rate limit tracking across devices
- Revoke access per-device
- Encrypted at rest

#### 3. **Skill Synchronization**
```bash
# Install a skill on all your devices
vibe skill install vibe-sync
vibe sync skills --install my-custom-skill --all-devices

# Sync skill configurations
vibe sync skills --push  # Push local skill configs to cloud
vibe sync skills --pull  # Pull latest skill configs
```

**How it works:**
- Central skill registry in `~/.vibe/sync/skills/`
- Each device has a manifest of installed skills
- Changes on one device can push to others
- Version tracking prevents conflicts

#### 4. **Workspace State Sharing**
```bash
# Sync entire workspace
vibe sync workspace --push
vibe sync workspace --pull

# Sync specific project
cd ~/projects/my-app
vibe sync project --push

# Sync only configurations (not code)
vibe sync config --push --no-code
```

**What syncs:**
- Vibe session history (optional)
- Project metadata (skills used, last modified)
- Environment configurations
- Open files / cursor positions (optional)

**What doesn't sync by default:**
- Large files (>10MB)
- Node modules, virtual environments
- Cache directories
- Local overrides (marked with `.local` suffix)

#### 5. **Distributed Task Orchestration**
```bash
# Run a task on a specific device
vibe run --on desktop-home --script heavy_compute.py

# Run on device with most available resources
vibe run --best-device --script training.py

# List available devices and their capabilities
vibe devices list

# Output:
# Device             | Status    | CPU  | RAM   | GPU     | Last Seen
# laptop-main       | online    | 8    | 16GB  | None    | 2m ago
# desktop-home      | online    | 16   | 64GB  | RTX4090 | 5m ago
# server-cloud      | online    | 32   | 128GB | A100    | 1h ago
# raspberry-pi      | offline   | 4    | 4GB   | None    | 12h ago
```

**Capabilities:**
- Device capability detection
- Online/offline status tracking
- Task routing based on requirements
- Result synchronization back to requesting device

#### 6. **Cross-Device Session Resumption**
```bash
# On laptop: Start working on a project
vibe session start my-project

# Later, on desktop: Resume same session
vibe session resume my-project

# Shows:
# "Resuming session 'my-project' from laptop-main (2 hours ago)"
# "Syncing 3 open files..."
# "Restoring cursor positions..."
```

**What gets resumed:**
- Open files and tabs
- Cursor positions
- Scroll positions
- Undo history (if enabled)
- Terminal sessions (optional)

---

## ARCHITECTURE

### Option A: Peer-to-Peer (Recommended)
```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Laptop    │    │  Desktop    │    │   Server    │
│             │    │             │    │             │
│  Vibe +     │◄──►│  Vibe +     │◄──►│  Vibe +     │
│  vibe-sync  │    │  vibe-sync  │    │  vibe-sync  │
└──────┬──────┘    └──────┬──────┘    └──────┬──────┘
       │                  │                  │
       ▼                  ▼                  ▼
┌─────────────────────────────────────────────────────────┐
│                    Shared Sync Layer                        │
│  ┌─────────────────┐  ┌─────────────────┐               │
│  │  Encrypted       │  │   Capability     │               │
│  │  Key-Value      │  │   Directory      │               │
│  │  Store          │  │   (Device Info)  │               │
│  └─────────────────┘  └─────────────────┘               │
│  ┌─────────────────────────────────────────────────────┐ │
│  │                   Message Bus                         │ │
│  │  Device Discovery, Task Routing, State Sync           │ │
│  └─────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

### Option B: Central Server (Simpler)
```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Laptop    │    │  Desktop    │    │   Server    │
│             │    │             │    │             │
│  Vibe +     │───►│             │───►│             │
│  vibe-sync  │    │  Vibe +     │    │  Vibe +     │
└─────────────┘    │  vibe-sync  │    │  vibe-sync  │
                    └──────┬──────┘    └──────┬──────┘
                           │                  │
                           ▼                  ▼
                    ┌──────────────────────────┐
                    │      Sync Server           │
                    │  (Self-hosted or Vibe      │
                    │   Cloud Service)          │
                    └──────────────────────────┘
```

### Option C: Hybrid (Best of Both)
- Peer-to-peer for local network devices
- Central server for remote/offline devices
- Automatic fallback based on connectivity

---

## IMPLEMENTATION COMPONENTS

### 1. `vibe-sync` Skill Structure
```
vibe-sync/
├── SKILL.md                    # Skill metadata
├── sync_core.py               # Core synchronization logic
├── identity_manager.py        # Device/user identity
├── key_vault.py               # API key management
├── skill_sync.py              # Skill synchronization
├── workspace_sync.py          # Workspace synchronization
├── task_orchestrator.py       # Distributed task routing
├── session_manager.py         # Session resumption
├── devices/
│   ├── scanner.py             # Device capability detection
│   └── directory.py           # Device directory
└── config/
    ├── settings.yaml          # User preferences
    └── encryption.yaml         # Encryption keys
```

### 2. SKILL.md
```yaml
name: vibe-sync
version: 1.0.0
description: Multi-device workspace synchronization for Vibe
author: Mistral AI / Community
tags: [distributed, sync, multi-device, productivity]
requirements: [pyyaml, cryptography, requests]
permissions:
  - filesystem:read
  - filesystem:write
  - network:access
  - process:spawn
```

### 3. Core Sync Engine
```python
class SyncEngine:
    def __init__(self):
        self.identity = IdentityManager()
        self.vault = KeyVault()
        self.discovery = DeviceDiscovery()
        self.transport = SyncTransport()
        
    def sync_skills(self, direction='push'):
        """Sync skill configurations across devices."""
        
    def sync_workspace(self, project_path, direction='push'):
        """Sync workspace state."""
        
    def route_task(self, task, requirements):
        """Route task to best available device."""
        
    def get_shared_key(self, service_name):
        """Get a shared API key with rate limit tracking."""
```

---

## SECURITY CONSIDERATIONS

### Encryption
- All synced data encrypted with device-specific keys
- Shared keys encrypted with user's master key
- End-to-end encryption for P2P mode
- TLS for central server mode

### Authentication
- Device association requires manual approval (first time)
- Biometric or PIN confirmation for sensitive operations
- Rate limiting on key access
- Audit logging of all sync operations

### Data Classification
```yaml
sync_policies:
  api_keys:
    sync: encrypted
    share: explicit_opt_in
    
  project_code:
    sync: always
    share: explicit_devices
    
  session_history:
    sync: opt_in
    share: never
    
  environment_vars:
    sync: encrypted
    share: same_as_api_keys
```

---

## INSTALLATION & SETUP

### Step 1: Install the Skill
```bash
vibe skill search vibe-sync
vibe skill install vibe-sync
vibe skill enable vibe-sync
```

### Step 2: Initialize Identity
```bash
vibe sync init

# Output:
# ✅ Generated user_id: user-abc123
# ✅ Generated device_id: dev-laptop-001
# ✅ Created ~/.vibe/sync/
# 
# To associate another device, run:
#   vibe sync associate DEVICE_NAME
# 
# Your association token: xy789-kjh234-mn567
```

### Step 3: Add API Keys
```bash
vibe sync keys add groq gsk_xxxxxx --shared
vibe sync keys add stripe sk_test_xxxx --shared --environment production
vibe sync keys add github ghp_xxxxxx --local
```

### Step 4: Start Syncing
```bash
# Auto-sync every 5 minutes
vibe sync start --interval 5m

# Manual sync
vibe sync now

# Sync on demand when changing networks
vibe sync when-network-changes
```

---

## COMMANDS REFERENCE

### Device Management
```bash
# List all associated devices
vibe sync devices list

# Add a new device (run on new device)
vibe sync devices associate

# Remove a device
vibe sync devices remove DEVICE_ID

# Show device capabilities
vibe sync devices show DEVICE_ID
```

### API Key Management
```bash
# List all keys
vibe sync keys list

# Add a shared key
vibe sync keys add SERVICE KEY --shared

# Add a local key
vibe sync keys add SERVICE KEY --local

# Remove a key
vibe sync keys remove SERVICE

# Show usage statistics
vibe sync keys usage --service groq --period this-month
```

### Skill Synchronization
```bash
# Push local skills to all devices
vibe sync skills push

# Pull latest skills from all devices
vibe sync skills pull

# Install a skill on all devices
vibe sync skills install SKILL_NAME --all

# List synced skills
vibe sync skills list
```

### Workspace Synchronization
```bash
# Push current workspace
vibe sync workspace push

# Pull latest workspace
vibe sync workspace pull

# Sync a specific project
vibe sync project /path/to/project

# Exclude patterns
vibe sync workspace push --exclude "*.log" --exclude "node_modules/"
```

### Task Orchestration
```bash
# Run on specific device
vibe run --on desktop --script train.py

# Run on best available device
vibe run --best --script heavy_task.py

# Run and get results
vibe run --on server --script analysis.py --wait --return-results

# Check task status
vibe tasks list
vibe tasks show TASK_ID
```

---

## COMPARISON WITH ALTERNATIVES

| Feature | vibe-sync | git + dotfiles | Cloud IDE | Manual |
|---------|-----------|----------------|-----------|--------|
| API Key Sharing | ✅ Yes | ❌ No | ✅ Yes | ❌ No |
| Skill Sync | ✅ Yes | ❌ No | ⚠️ Partial | ❌ No |
| Workspace State | ✅ Yes | ❌ No | ✅ Yes | ❌ No |
| Device Awareness | ✅ Yes | ❌ No | ✅ Yes | ❌ No |
| Offline Support | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes |
| Encryption | ✅ E2E | ✅ Yes | ✅ Yes | ❌ No |
| Self-Hostable | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes |
| Cross-Platform | ✅ Yes | ✅ Yes | ✅ Yes | ✅ Yes |

---

## POTENTIAL CHALLENGES

### 1. Conflict Resolution
**Problem:** Two devices modify the same file simultaneously
**Solution:** 
- Last-write-wins with timestamps
- Manual merge prompt for conflicts
- Version history for rollback

### 2. Large File Sync
**Problem:** Syncing large datasets, models, or caches
**Solution:**
- Configurable size limits
- Exclusion patterns
- On-demand sync for large files
- Compression and delta sync

### 3. Network Connectivity
**Problem:** Devices on different networks, offline usage
**Solution:**
- Queue sync operations when offline
- Auto-sync when network available
- Peer-to-peer for local network
- Central server fallback

### 4. Security Boundaries
**Problem:** Some data shouldn't leave a device
**Solution:**
- Explicit opt-in for sharing
- Per-key sharing controls
- Device-specific exclusions
- Audit logging

---

## ROADMAP

### Phase 1: Core Sync (MVP)
- Device identity and association
- Basic file synchronization
- API key sharing
- Simple conflict resolution

### Phase 2: Intelligence
- Smart task routing
- Session resumption
- Rate limit tracking across devices
- Capability-based routing

### Phase 3: Advanced Features
- End-to-end encryption
- Version history
- Collaborative editing
- Cross-device clipboard
- Voice/chat integration

### Phase 4: Ecosystem Integration
- GitHub/GitLab integration
- CI/CD pipeline sync
- Docker container sync
- Kubernetes cluster awareness

---

## COMMUNITY & EXTENSIBILITY

### Plugins
```python
# Example: Sync to Dropbox
from vibe_sync.plugins import BaseStorage

class DropboxStorage(BaseStorage):
    def push(self, path, data):
        # Upload to Dropbox
        
    def pull(self, path):
        # Download from Dropbox

# Register
vibe.sync.register_storage('dropbox', DropboxStorage)
vibe sync config set storage dropbox
```

### Custom Sync Rules
```yaml
# ~/.vibe/sync/rules.yaml
rules:
  - pattern: "*.py"
    sync: true
    compress: true
    
  - pattern: "venv/"
    sync: false
    
  - pattern: ".env"
    sync: true
    encrypt: true
    
  - pattern: "data/cache/"
    sync: false
```

---

## MARKET FIT ANALYSIS

### Who Would Use This?

| User Type | Pain Level | Willingness to Pay |
|-----------|------------|---------------------|
| Professional developers | High | Yes |
| DevOps engineers | High | Yes |
| Data scientists | Medium | Yes |
| Students | Low | Maybe (free tier) |
| Hobbyists | Low | Maybe (free tier) |

### Use Case Frequency

| Use Case | Frequency | Value |
|----------|-----------|-------|
| API key sharing | Daily | High |
| Skill sync | Weekly | Medium |
| Workspace sync | Daily | High |
| Task orchestration | Occasional | High |
| Session resumption | Daily | Medium |

### Business Model Options

1. **Free with Paid Tier**
   - Free: Basic sync, 1 device, limited storage
   - Paid: Unlimited devices, advanced features

2. **Enterprise**
   - Team collaboration features
   - Central management dashboard
   - Audit logging
   - Priority support

3. **Open Core**
   - Core sync free and open source
   - Advanced features paid
   - Self-hosting option

---

## CONCLUSION

**Yes, absolutely people would want this.**

The use case is real and the pain is significant. Developers already try to solve this problem manually with:
- Dotfiles repos
- Sync scripts
- Cloud IDEs (but lose local flexibility)
- Multiple API keys (wasting rate limits)

A well-designed `vibe-sync` skill would:
1. **Save time** - No more manual setup on new devices
2. **Save money** - Efficient API key usage
3. **Improve productivity** - Seamless workflow across devices
4. **Enable new workflows** - Distributed computation, device specialization

**Recommendation:** Build an MVP with:
- Device identity and association
- API key sharing with rate limit tracking
- Basic workspace sync
- Simple conflict resolution

Then iterate based on user feedback.

---

## NEXT STEPS

1. **Validate demand** - Survey Vibe users
2. **Design security model** - End-to-end encryption, user control
3. **Build MVP** - Core sync functionality first
4. **Test with early adopters** - Get feedback
5. **Iterate** - Add advanced features based on usage

---

**Generated:** 2026-08-29  
**Concept By:** BleakNarratives + Mistral Vibe  
**Status:** Concept Document  
**Next:** Community feedback, MVP development
