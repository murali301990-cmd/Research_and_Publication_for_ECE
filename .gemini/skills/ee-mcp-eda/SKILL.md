---
name: ee-mcp-eda
description: Configure and build Model Context Protocol (MCP) servers for KiCad, LTspice, MATLAB/Simulink, and local EE datasheet/BOM tools.
---
# EE MCP Servers Standard

1. **Transport**: Use `stdio` for local desktop EDA tools (KiCad, LTspice, MATLAB) and Streamable HTTP with token auth for remote lab servers.
2. **Intent-Shaped Tools**: Expose high-level engineering tools (`query_datasheet`, `check_rev_lock`, `calc_buck_converter`) rather than raw shell execution.
3. **Security**: Validate all file paths against workspace boundaries and sanitize external datasheet/netlist text against indirect prompt injection.
4. **Implementation Location**: `09_AI_Agents_and_Automation/05_EE_MCP_Servers/`.
