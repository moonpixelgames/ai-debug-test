# Debug Test - Spawn Diagnostic Tool

## Installation

```bash
cd /home/openclawbot/debug-test
chmod +x *.sh
```

## Usage

### Run full diagnostic
```bash
./spawn-check.sh
./report.sh
```

### Run config check only
```bash
./config-check.sh
```

## Output

Results are saved to `results/spawn-check-YYYYMMDD_HHMMSS.json`

## Findings

**Issue Identified:** The `openclaw subagents` CLI command does not exist. Subagent spawning (`sessions_spawn`) is only available within the agent runtime, not as a CLI command.

**Workaround:** Use the existing `openclaw agents` commands to manage isolated agents, or invoke spawning through the gateway/runtime directly.

## Files

- `DESIGN.md` - System design document
- `spawn-check.sh` - Main diagnostic script
- `config-check.sh` - Configuration validator
- `report.sh` - Report generator with recommendations
- `results/` - Diagnostic output directory
