# Agent Configuration

## Subagent Behavior
- Orchestrator may spawn subagents for parallel or sequential subtasks
- Each subagent operates only on its explicitly assigned files
- Subagents commit after completing their layer before the next layer begins
