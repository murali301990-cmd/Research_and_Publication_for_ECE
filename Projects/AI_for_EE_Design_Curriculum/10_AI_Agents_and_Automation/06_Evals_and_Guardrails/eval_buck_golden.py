"""Golden dataset deterministic eval for synchronous buck calculations."""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "05_EE_MCP_Servers"))
from ee_mcp_server import calc_buck_converter


GOLDEN_CASES = [
    {"vin_v": 48.0, "vout_v": 12.0, "iout_a": 20.0, "fsw_hz": 200_000.0, "expected_duty": 0.25, "expected_uh": 7.5},
    {"vin_v": 24.0, "vout_v": 5.0, "iout_a": 10.0, "fsw_hz": 400_000.0, "expected_duty": 0.2083, "expected_uh": 3.299},
]


def run_evals() -> None:
    for case in GOLDEN_CASES:
        res = calc_buck_converter(case["vin_v"], case["vout_v"], case["iout_a"], case["fsw_hz"])
        assert abs(res["duty_cycle"] - case["expected_duty"]) < 1e-3, f"Duty mismatch: {res}"
        assert abs(res["inductance_uh"] - case["expected_uh"]) < 0.05, f"Inductance mismatch: {res}"
    print(f"All {len(GOLDEN_CASES)} golden buck converter eval cases passed.")


if __name__ == "__main__":
    run_evals()
