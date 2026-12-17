---
name: ee-langgraph-agent
description: Design single-agent and multi-agent LangGraph workflows for iterative circuit sizing, simulation verification, and human-in-the-loop PCB sign-off.
---
# EE Design Agents (LangGraph) Standard

1. **Pattern Ladder**: Prefer deterministic workflows or bounded tool loops (`max_steps <= 10`) before multi-agent handoffs.
2. **Human-in-the-Loop**: Require explicit human approval before any mutation to `03_Hardware_Design_ECAD/` or `04_Manufacturing_Outputs/Rev*/`.
3. **Checkpointing**: Persist graph state with step logging so long simulation/sizing runs can resume cleanly.
4. **Implementation Location**: `09_AI_Agents_and_Automation/04_EE_Design_Agents_LangGraph/`.
