# Debug Test - System Architecture

**Project:** Debug Test  
**Purpose:** Debugging spawn issue  
**Version:** 1.0.0  
**Last Updated:** 2026-03-26

---

## 1. System Overview

### 1.1 Purpose

Debug Test is a diagnostic tool designed to identify and troubleshoot issues with OpenClaw's subagent spawning functionality. It provides automated checks, configuration validation, and actionable recommendations.

### 1.2 Scope

- Validate OpenClaw CLI availability and version
- Check gateway operational status
- Test subagent spawn command accessibility
- Verify agent configurations
- Generate comprehensive diagnostic reports

### 1.3 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Debug Test System                        │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐   │
│  │ SpawnChecker │  │ConfigValidator│  │ ReportGenerator  │   │
│  │              │→ │              │→ │                  │   │
│  └──────────────┘  └──────────────┘  └──────────────────┘   │
│         │                  │                   │             │
│         ▼                  ▼                   ▼             │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              OpenClaw CLI / Gateway                  │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Components

### 2.1 SpawnChecker (`spawn-check.sh`)

**Responsibility:** Primary diagnostic module for testing spawn capabilities.

| Function | Description |
|----------|-------------|
| `check_cli()` | Verifies `openclaw` command is in PATH |
| `check_gateway()` | Tests gateway operational status |
| `check_spawn_cmd()` | Validates subagent spawn command availability |
| `check_agents()` | Lists configured agents |

**Output:** JSON diagnostic file in `results/` directory

**Exit Codes:**
- `0` - All checks passed, spawning available
- `1` - Spawn capability not available

### 2.2 ConfigValidator (`config-check.sh`)

**Responsibility:** Validates OpenClaw configuration settings.

| Check | Purpose |
|-------|---------|
| `gateway.remote.url` | Remote gateway URL configuration |
| `gateway.port` | Gateway port configuration |
| Agents list | Configured agents and their status |
| Environment vars | `OPENCLAW_STATE_DIR`, `OPENCLAW_CONFIG_PATH` |

### 2.3 ReportGenerator (`report.sh`)

**Responsibility:** Aggregates diagnostic results and generates recommendations.

**Features:**
- Parses latest JSON results
- Identifies issues from check outcomes
- Provides actionable recommendations
- Human-readable report format

---

## 3. Data Models

### 3.1 Diagnostic Result Schema

```json
{
  "timestamp": "2026-03-26T20:50:44+01:00",
  "checks": {
    "cli_available": true,
    "gateway_running": true,
    "spawn_command_available": false,
    "check_complete": true
  }
}
```

### 3.2 Field Definitions

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | ISO 8601 string | When the diagnostic was run |
| `cli_available` | boolean | OpenClaw CLI found in PATH |
| `gateway_running` | boolean | Gateway daemon operational |
| `spawn_command_available` | boolean | `openclaw subagents spawn` accessible |
| `check_complete` | boolean | All checks executed successfully |

### 3.3 Configuration Model

```json
{
  "gateway": {
    "remote": {
      "url": "string | null"
    },
    "port": "number | null"
  },
  "agents": [
    {
      "id": "string",
      "type": "string",
      "status": "active | inactive"
    }
  ],
  "environment": {
    "OPENCLAW_STATE_DIR": "string | null",
    "OPENCLAW_CONFIG_PATH": "string | null"
  }
}
```

---

## 4. API Endpoints

### 4.1 Internal Commands (CLI)

| Command | Description | Output |
|---------|-------------|--------|
| `openclaw --version` | Get CLI version | String |
| `openclaw gateway status` | Check gateway state | String |
| `openclaw subagents spawn --help` | Test spawn availability | Help text / Error |
| `openclaw agents list` | List configured agents | JSON / String |
| `openclaw config get <key>` | Get configuration value | String |

### 4.2 Script Entry Points

| Script | Usage | Arguments |
|--------|-------|-----------|
| `spawn-check.sh` | Run spawn diagnostics | None |
| `config-check.sh` | Validate configuration | None |
| `report.sh` | Generate report | None (reads latest results) |

---

## 5. File Structure

```
debug-test/
├── ARCHITECTURE.md      # This document (system architecture)
├── DESIGN.md            # Original design notes
├── spawn-check.sh       # Main diagnostic script
├── config-check.sh      # Configuration validator
├── report.sh            # Report generator
└── results/             # Diagnostic output directory
    └── spawn-check-YYYYMMDD_HHMMSS.json
```

### 5.1 File Purposes

| File | Purpose |
|------|---------|
| `ARCHITECTURE.md` | Complete system architecture documentation |
| `DESIGN.md` | Initial design notes and decisions |
| `spawn-check.sh` | Executable - runs spawn capability diagnostics |
| `config-check.sh` | Executable - validates OpenClaw config |
| `report.sh` | Executable - generates human-readable reports |
| `results/` | Directory containing JSON diagnostic outputs |

### 5.2 Output File Naming Convention

```
spawn-check-YYYYMMDD_HHMMSS.json

Example: spawn-check-20260326_205044.json
```

---

## 6. Data Flow

### 6.1 Diagnostic Flow

```
┌─────────┐    ┌──────────────┐    ┌──────────────┐    ┌────────────┐
│  User   │───▶│spawn-check.sh│───▶│config-check.sh│───▶│ report.sh  │
└─────────┘    └──────────────┘    └──────────────┘    └────────────┘
                      │                    │                   │
                      ▼                    ▼                   ▼
               ┌─────────────────────────────────────────────────┐
               │              results/*.json                      │
               └─────────────────────────────────────────────────┘
```

### 6.2 Check Execution Order

1. **CLI Check** - Verify `openclaw` command exists
2. **Gateway Check** - Confirm gateway is running
3. **Spawn Check** - Test `subagents spawn` availability
4. **Agents Check** - List configured agents
5. **Config Check** - Validate configuration values
6. **Report Generation** - Aggregate and recommend

---

## 7. Error Handling

### 7.1 Common Issues

| Issue | Detection | Recommendation |
|-------|-----------|----------------|
| CLI not found | `command -v openclaw` fails | Install OpenClaw or fix PATH |
| Gateway not running | Status doesn't contain "running" | Run `openclaw gateway start` |
| Spawn command unavailable | `--help` returns "unknown command" | Verify OpenClaw version supports spawning |
| No results found | `results/` directory empty | Run `spawn-check.sh` first |

### 7.2 Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success / Spawn available |
| 1 | Failure / Spawn not available |

---

## 8. Dependencies

### 8.1 System Requirements

- Bash shell (4.0+)
- OpenClaw CLI installed
- Write permissions to `results/` directory

### 8.2 OpenClaw Requirements

- OpenClaw version with subagent support
- Gateway service (for remote operations)
- Valid agent configurations

---

## 9. Future Enhancements

- [ ] Add verbose/quiet output modes
- [ ] Support multiple result aggregation
- [ ] Add HTML report generation
- [ ] Integrate with OpenClaw webhook notifications
- [ ] Add automatic remediation for common issues

---

## 10. Revision History

| Date | Version | Changes |
|------|---------|---------|
| 2026-03-26 | 1.0.0 | Initial architecture document |
