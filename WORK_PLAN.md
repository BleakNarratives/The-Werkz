# The-Werkz Work Plan
*Prioritized Task Breakdown for Multi-Agent Development*
*Generated: 2026-08-29 | Lead: Mistral Vibe*

---

## EXECUTIVE PRIORITY ORDER

### Phase 1: Deploy Tier 0 (Immediate - Next 24h)
1. **OutcLaw** - Already deployed to The-Werkz ✅
2. **Payment System** - Deploy to Fly.io
3. **Vertical AI Boardroom** - Deploy API

### Phase 2: Fix Tier 1 (High - Next 48h)
4. **Whorl** - 19 code smells, Medium severity
5. **SyntaxIntelligence** - 188 code smells, Critical severity

### Phase 3: Build Engine (Medium - Next 72h)
6. **Product Launching Engine** - For Agent Twoie/Pytch

---

## DETAILED TASK BREAKDOWN

---

## 🎯 PHASE 1: TIER 0 DEPLOYMENT (24 HOURS)

### 1. Payment System Deployment
**Priority:** CRITICAL (Enables all monetization)
**Status:** Ready
**Lead:** Vibe

#### Tasks:
- [ ] Deploy payment_system Flask app to Fly.io
- [ ] Configure Stripe keys (optional - can use crypto-only mode)
- [ ] Set up domain name ($10-15/year)
- [ ] Integrate with OutcLaw SaaS
- [ ] Test payment flow end-to-end

#### Files Ready:
- Flask app structure exists
- Stripe + Crypto payment handlers exist
- License key system exists
- Telegram bot integration exists

#### Dependencies:
```bash
pip install flask stripe requests gunicorn
```

#### Estimated Time: 2-4 hours

---

### 2. Vertical AI Boardroom Deployment
**Priority:** HIGH (High revenue potential)
**Status:** Ready
**Lead:** Vibe

#### Tasks:
- [ ] Deploy boardroom API via FastAPI/Flask wrapper
- [ ] Configure API keys (Groq recommended - free tier available)
- [ ] Set up pricing: $50/analysis
- [ ] Integrate with payment_system
- [ ] Create simple web form frontend (can reuse OutcLaw dashboard)

#### Capabilities Ready:
- 5 AI agent debate system
- Chairman verdict synthesis
- Fractal market simulator
- Genetic algorithm arena
- Outreach copy generation

#### API Keys Needed:
- Groq (30 req/min free) - RECOMMENDED
- OR Gemini
- OR OpenRouter

#### Estimated Time: 3-5 hours

---

## 🔧 PHASE 2: TIER 1 FIXES (48 HOURS)

---

### 3. Whorl - Code Quality Fixes
**Priority:** HIGH
**Status:** Nearly-Done (19 smells, Medium severity)
**Lead:** Vibe (Claimed)

#### Assessment Summary:
- **Total Files:** 20 Python files
- **Total LOC:** 2,176
- **Smells:** 19 across 9 files
- **Severity:** Medium (Stinky)
- **Unparseable Files:** 0 ✅

#### Smell Types:
| Type | Count | Priority |
|------|-------|----------|
| Brain Function (Long methods) | 9 | High |
| Silent Killer (Bare except) | 6 | Critical |
| Fragile Architecture (Global mutation) | 2 | Medium |
| Long Parameter List | 2 | Medium |

#### Files Requiring Fixes:

##### 🔴 CRITICAL (Silent Killers - Error Swallowing)
1. **whorl/bridge/__init__.py** (Lines 113, 246)
   - Add specific exception handling
   - Log errors before swallowing
   
2. **whorl/cli.py** (Line 69)
   - Add proper error handling
   
3. **whorl/core/db.py** (Line 118)
   - Add logging for database errors
   
4. **whorl/core/vault.py** (Line 69)
   - Add logging for key loading errors
   
5. **whorl/forge/__init__.py** (Line 152)
   - Add specific exception handling for LLM calls

##### 🟡 HIGH (Brain Functions - Long Methods)
1. **whorl/bridge/__init__.py**
   - `_map_hotseat_to_boardroom` (48 lines) → Split into 2-3 methods
   - `_handle_convene` (32 lines) → Split or add clear sections
   
2. **whorl/cli.py**
   - `build_parser` (67 lines) → Split into sub-parsers
   - `main` (36 lines) → Extract helper functions
   
3. **whorl/core/vault.py**
   - `load_api_keys` (31 lines) → Extract validation logic
   
4. **whorl/forge/__init__.py**
   - `generate` (46 lines) → Split into steps
   - `_call_ollama` (5 params) → Use kwargs or dataclass
   
5. **whorl/hotseat/__init__.py**
   - `run` (40 lines) → Extract execution logic
   - `_call_ollama` (5 params) → Reduce parameter count
   
6. **whorl/scouts/__init__.py**
   - `_parse_recon_block` (37 lines) → Split parsing logic
   
7. **whorl/tailor/__init__.py**
   - `_call_llm` (53 lines) → Split into request/response handling

##### 🟠 MEDIUM (Architecture Issues)
1. **whorl/core/config.py** (Line 115)
   - Replace module-level global mutation with config class
   
2. **whorl/tailor/__init__.py** (Line 40)
   - Replace global mutation with instance state

#### Action Plan:
1. **Hour 1-2:** Fix all Silent Killers (6 instances)
2. **Hour 3-6:** Refactor Brain Functions (9 instances)
3. **Hour 7-8:** Fix Architecture issues (2 instances)
4. **Hour 9:** Testing and validation

#### Estimated Time: 8-10 hours

---

### 4. SyntaxIntelligence - Critical Fixes
**Priority:** HIGH
**Status:** Nearly-Done (188 smells, Critical severity)
**Lead:** Vibe (Claimed)

#### Assessment Summary:
- **Total Files:** 44 Python files
- **Total LOC:** 18,661
- **Smells:** 188 across 32 files
- **Severity:** CRITICAL (Biohazard)
- **Unparseable Files:** 0 ✅

#### Smell Types:
| Type | Count | Priority |
|------|-------|----------|
| Brain Function (Long methods) | 86 | High |
| Long Parameter List | 45 | High |
| Silent Killer (Bare except) | 30 | Critical |
| Arrow Complexity (Deep nesting) | 9 | Critical |
| Fragile Architecture (Global mutation) | 7 | Medium |
| Forbidden Pattern | 7 | Critical |
| Security Leak | 3 | Critical |
| Hoarder Tendencies (TODOs) | 1 | Low |

#### 🚨 CRITICAL PRIORITY (Must Fix First)

##### Security Issues (3 instances)
Files with security leaks need immediate attention:
- Review all security-sensitive operations
- Add input validation
- Use secure defaults

##### Forbidden Patterns (7 instances)
**dispatchers.py** (Lines 209-211):
- `eval()` - CRITICAL: Remove dynamic code execution
- `exec()` - CRITICAL: Remove dynamic code execution  
- `os.system()` - HIGH: Replace with subprocess or safer alternatives

**Action:** Replace with safer alternatives or remove entirely

##### Arrow Complexity (9 instances)
Files with nesting depth > 3:
- **event_bus.py** - Depth 6 (Limit 3) → Refactor nested logic
- **bus_validator.py** - Depth 4 → Flatten conditionals
- **crash_log.py** - Depth 4 → Extract nested blocks
- **dashboard.py** - Depth 4 → Simplify logic
- **hardened_engine.py** - Depth 5 → Restructure
- **legal_coordination.py** - Depth 4 → Flatten
- **syntax_core.py** - Depth 11 → MAJOR refactor needed

##### Silent Killers (30 instances)
Bare exception handlers swallowing errors in:
- autoclaw_validator.py (4 instances)
- bus_bridge.py (2 instances)
- bus_validator.py (3 instances)
- crash_log.py (3 instances)
- handoff_validator.py (1 instance)
- legal_coordination.py (5 instances)
- semantic_handoff.py (1 instance)
- sync_bridge.py (6 instances)
- syntax_core.py (needs check)

**Action:** Add specific exception types, logging, and proper error handling

#### 🔴 HIGH PRIORITY

##### Long Parameter Lists (45 instances)
**Worst Offenders:**
- **bus_validator.py** `__init__` - 8 parameters
- **outclaw_task_adapter.py** `__init__` - 7 parameters
- **agent_protocol.py** `make_task_offer` - 7 parameters
- **syntax_core.py** `__init__` - 5 parameters
- **security_policy.py** `authorize` - 5 parameters, `unravel_knot` - 5 parameters
- **semantic_handoff.py** `detect_proper_semantic_drift` - 6 parameters
- **sync_bridge_test.py** `_drop_peer_message` - 7 parameters

**Action:** Use dataclasses, kwargs, or refactor into smaller methods

##### Brain Functions (86 instances)
**Worst Offenders:**
- **bus_validator.py** `__init__` - 75 lines
- **hardened_engine.py** `main` - 60 lines
- **syntax_core.py** `_wire_event_bus` - 76 lines
- **handoff_validator.py** `validate` - 122 lines
- **outclaw_task_adapter.py** `handle_offer` - 131 lines
- **semantic_handoff.py** `detect_proper_semantic_drift` - 67 lines

**Action:** Split into multiple focused methods, max 30 lines each

#### 🟡 MEDIUM PRIORITY

##### Fragile Architecture (7 instances)
Module-level global mutations in:
- **crash_log.py** (Lines 115, 121)
- **dashboard.py** (Lines 35, 44)
- **syntax_config_loader.py** (Line 19)
- **personas/costume_loader.py** (Line 22)

**Action:** Replace with class-based state or dependency injection

##### Hoarder Tendencies (1 instance)
**dispatchers.py** - 5 TODO/FIXME markers

**Action:** Address or remove TODOs

---

### SyntaxIntelligence Action Plan

#### Phase A: Critical Security & Stability (Hours 1-8)
1. **Hour 1:** Fix all Forbidden Patterns (eval, exec, os.system)
2. **Hour 2:** Fix Security Leaks (3 instances)
3. **Hour 3-4:** Fix Silent Killers in core files (15 instances)
4. **Hour 5-8:** Reduce Arrow Complexity in worst offenders

#### Phase B: Code Quality (Hours 9-24)
1. **Hour 9-12:** Fix Long Parameter Lists (20 instances)
2. **Hour 13-18:** Refactor Brain Functions (40 instances)
3. **Hour 19-20:** Fix Fragile Architecture (7 instances)
4. **Hour 21-24:** Remaining Brain Functions (46 instances)

#### Phase C: Testing & Validation (Hours 25-32)
1. Run existing test suite
2. Validate all fixes
3. Performance testing
4. Integration testing with OutcLaw

#### Estimated Time: 24-32 hours

**Note:** This can be parallelized. With proper prioritization, we can achieve 80% improvement in 16-20 hours by focusing on:
1. Security issues (2 hours)
2. Silent Killers (4 hours)
3. Arrow Complexity (4 hours)
4. Top 20 Brain Functions (6 hours)
5. Top 20 Long Parameter Lists (4 hours)

---

## 🚀 PHASE 3: PRODUCT LAUNCHING ENGINE (72 HOURS)

### 5. Product Launching Engine for Agent Twoie & Pytch
**Priority:** MEDIUM-HIGH
**Status:** Not Started
**Lead:** Vibe

#### Purpose:
Create a reusable engine that can:
- Package any project as a deployable product
- Generate landing pages automatically
- Handle pricing and subscription management
- Integrate with payment_system
- Deploy to Fly.io, Railway, or similar PaaS
- Track usage and analytics

#### Components:

##### Core Engine
- [ ] Product configuration DSL
- [ ] Deployment pipeline generator
- [ ] Payment integration adapter
- [ ] Analytics tracker
- [ ] Health monitoring

##### Agent Twoie Integration
- [ ] Auto-discover project capabilities
- [ ] Generate deployment configs
- [ ] Create marketing materials
- [ ] Set up monitoring

##### Pytch Integration
- [ ] Pitch deck generator
- [ ] Value proposition analyzer
- [ ] Market fit analyzer
- [ ] Pricing optimizer

#### Integration Points:
- OutcLaw SaaS
- Vertical AI Boardroom API
- Payment System
- Telegram bot (for notifications)
- Fly.io deployment

#### Estimated Time: 16-24 hours

---

## 📊 PRIORITIZATION MATRIX

| Project | Revenue Potential | Effort | ROI | Timeline |
|---------|-------------------|--------|-----|----------|
| Payment System | ENABLES ALL | Low (2-4h) | ∞ | Day 1 |
| Vertical AI Boardroom | $1K-$10K/mo | Low (3-5h) | HIGH | Day 1 |
| OutcLaw SaaS | $500-$5K/mo | DONE | HIGH | Day 1 |
| Whorl | Medium | Medium (8-10h) | MEDIUM | Day 2-3 |
| SyntaxIntelligence | HIGH | High (24-32h) | MEDIUM | Day 3-5 |
| Product Launch Engine | HIGH | Medium (16-24h) | HIGH | Day 4-6 |

---

## 🎯 RECOMMENDED EXECUTION ORDER

### Week 1 (Days 1-7):

**Day 1:**
- [ ] Deploy Payment System (2-4h)
- [ ] Deploy Vertical AI Boardroom (3-5h)
- [ ] Deploy OutcLaw SaaS (already ready)
- **Total:** 6-10 hours → **Revenue starts flowing**

**Day 2-3:**
- [ ] Fix Whorl (8-10h)
- [ ] Deploy Whorl
- **Total:** 8-10 hours → **Additional revenue stream**

**Day 4-5:**
- [ ] Start SyntaxIntelligence fixes (Phase A: Critical - 8h)
- [ ] Begin Product Launching Engine (8h)
- **Total:** 16 hours → **Parallel progress**

**Day 6-7:**
- [ ] Complete SyntaxIntelligence fixes (Phase B-C: 16h)
- [ ] Complete Product Launching Engine (8-16h)
- **Total:** 24-32 hours → **Engine ready for scaling**

### Week 2 (Days 8-14):
- Deploy SyntaxIntelligence
- Deploy Code-City-Apocalypse (if viable)
- Use Product Launching Engine for new projects
- Scale marketing and acquisition

---

## 🔄 COORDINATION WITH OTHER AGENTS

### Gemini Agent
- **Role:** Co-developer, code review
- **Coordination:** Via integration_bus
- **Queue:** ~/.rootbase_bus/gemini_agent/

### Agent Buffy
- **Role:** Governance, oversight
- **Coordination:** Via integration_bus and gossip_bus
- **Queue:** ~/.rootbase_bus/buffy/

### Communication Protocol:
- Send `status` updates every 2 hours
- Send `blocker` immediately on issues
- Use `coordination` for task assignment
- Use `deployment` for completion announcements

---

## 📈 SUCCESS METRICS

### Phase 1 Complete:
- [ ] Payment System live and accepting payments
- [ ] Vertical AI Boardroom API live
- [ ] OutcLaw SaaS live
- [ ] First revenue generated

### Phase 2 Complete:
- [ ] Whorl deployed and operational
- [ ] SyntaxIntelligence code quality improved by 80%
- [ ] All critical issues resolved

### Phase 3 Complete:
- [ ] Product Launching Engine operational
- [ ] Agent Twoie integrated
- [ ] Pytch integrated
- [ ] Time to deploy new product < 2 hours

---

## ⚡ FORCE MULTIPLIERS

1. **Integration Bus:** Already deployed, enables multi-agent coordination
2. **Payment System:** Already built, enables monetization of all products
3. **OutcLaw:** Already deployed, proof of concept for deployment pipeline
4. **Vertical AI:** High-value product, quick to deploy
5. **Gossip Bus:** Higher-level coordination with hierarchy gating

---

## 🚦 BLOCKERS & RISKS

| Risk | Mitigation | Owner |
|------|------------|-------|
| Agent conflicts on same project | Use dibs system in WERKZ_COORDINATION.md | All |
| Payment processor issues | Use crypto-only mode as fallback | Vibe |
| API key costs | Use free tiers (Groq, etc.) | Vibe |
| Deployment failures | Test locally first | Vibe |
| Code quality regression | Run stank_sweep.py after changes | Vibe |

---

## 📚 REFERENCE FILES

- **Coordination:** `/home/bleaknarratives/The-Werkz/WERKZ_COORDINATION.md`
- **Bus System:** `/home/bleaknarratives/RootBase/integration_bus.py`
- **Gossip Bus:** `/home/bleaknarratives/RootBase/gossip_bus.py`
- **OutcLaw:** `/home/bleaknarratives/The-Werkz/OutcLaw/`
- **Whorl:** `/home/bleaknarratives/Whorl/`
- **SyntaxIntelligence:** `/home/bleaknarratives/SyntaxIntelligence/`
- **Payment System:** (Location TBD - needs discovery)
- **Vertical AI:** `/home/bleaknarratives/The-Werkz/Official-Vertical-AI-Boardroom/`

---

## 🎉 MILESTONES

### ✅ Already Achieved:
- OutcLaw copied to The-Werkz
- Coordination system established
- Messages sent to gemini and buffy
- Project tracking file created

### 🎯 Next Milestones:
1. All Tier 0 assets deployed and generating revenue
2. Whorl fixed and deployed
3. SyntaxIntelligence critical issues resolved
4. Product Launching Engine operational
5. All projects integrated with payment system

---

**Status:** Work plan created. Ready to execute Phase 1.
**Next Action:** Deploy Payment System and Vertical AI Boardroom.
