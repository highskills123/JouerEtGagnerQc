"""Match actual validated integer gate/seat evidence across native JSON logs.

Old Godot JSON logs can print integral numbers as 0.0 or 3.0 even
though the real wire validator rejects nonintegral values. Require
the same precise seat, gate and signal kind; never accept another
gate, fractional value or a merely projected signal state.
"""
import re

def signal_draw_pattern(seat:int,kind:str,gate:int)->str:
    if type(seat) is not int or type(gate) is not int or not 0<=seat<4 or not 0<=gate<4 or kind not in ("help","hold","focus"):
        raise ValueError("Invalid exact shared signal expectation")
    return rf"SS_NATIVE_SHARED_SIGNAL_DRAW {seat}(?:\.0+)? {re.escape(kind)} {gate}(?:\.0+)?(?=\s|$)"
