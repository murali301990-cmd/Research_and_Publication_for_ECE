"""Custom Electrical Engineering MCP Server (stdio) for Research_and_Publication_for_ECE."""

from pathlib import Path

try:
    try:  # MCP Python SDK 2.x
        from mcp.server.mcpserver import MCPServer as FastMCP
    except ImportError:  # MCP Python SDK 1.x
        from mcp.server.fastmcp import FastMCP
    mcp = FastMCP("ee-workbench")
    tool = mcp.tool()
except ImportError:  # Allow standalone calculation/eval imports without mcp installed
    mcp = None
    def tool(fn):
        return fn

REPO_ROOT = Path(__file__).resolve().parents[2]


@tool
def list_datasheets(subfolder: str = "") -> list[str]:
    """List PDFs in 01_Datasheets_and_References/ (optionally filtered by subfolder)."""
    base = REPO_ROOT / "01_Datasheets_and_References"
    if subfolder:
        base = base / subfolder
    if not base.exists():
        return []
    return sorted(str(p.relative_to(REPO_ROOT)) for p in base.rglob("*.pdf"))


@tool
def check_mfg_rev_lock(rev: str = "RevA") -> dict:
    """Inspect locked manufacturing outputs inside 04_Manufacturing_Outputs/<rev>/."""
    rev_dir = REPO_ROOT / "04_Manufacturing_Outputs" / rev
    if not rev_dir.exists():
        return {"rev": rev, "exists": False, "locked": False, "files": []}
    files = sorted(str(p.relative_to(REPO_ROOT)) for p in rev_dir.rglob("*") if p.is_file())
    return {"rev": rev, "exists": True, "locked": True, "file_count": len(files), "files": files}


@tool
def calc_buck_converter(vin_v: float, vout_v: float, iout_a: float, fsw_hz: float, ripple_ratio: float = 0.3) -> dict:
    """Compute ideal synchronous buck duty cycle, inductor ripple current, and minimum inductance."""
    if vin_v <= 0 or vout_v <= 0 or vout_v >= vin_v or iout_a <= 0 or fsw_hz <= 0:
        raise ValueError("Invalid buck converter parameters: require 0 < vout_v < vin_v, iout_a > 0, fsw_hz > 0.")
    duty = vout_v / vin_v
    delta_il = iout_a * ripple_ratio
    inductance_h = (vout_v * (1.0 - duty)) / (fsw_hz * delta_il)
    return {
        "duty_cycle": round(duty, 4),
        "ripple_current_a": round(delta_il, 4),
        "inductance_uh": round(inductance_h * 1e6, 3),
    }


if __name__ == "__main__":
    if mcp is None:
        raise SystemExit("Install dependencies first: pip install -r 09_AI_Agents_and_Automation/01_Python_Backend_FastAPI/requirements.txt")
    mcp.run()
