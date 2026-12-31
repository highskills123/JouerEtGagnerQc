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

def pad_target_pattern(index:int,width:int,wave:int,own:int,x:int,y:int)->str:
    """Exact current overview build cell, not a reused zoom-local pixel."""
    height={17:13,21:21,27:27}.get(width)
    if any(type(n) is not int for n in (index,width,wave,own,x,y)) or height is None or not (0<=index<5 and 0<=wave<=8 and 0<=own<=12 and 0<=x<width and 0<=y<height):
        raise ValueError("Invalid shared pad expectation")
    return rf"SS_NATIVE_SHARED_PAD_TARGET {index} 0 {width} build {wave} {own} {x} {y} (\d+) (\d+)(?=\s|$)"

def last_after(log:str,pattern:str,offset:int):
    """Return only a match appended since the caller's actual log boundary."""
    if type(offset) is not int or not 0<=offset<=len(log):
        return None
    rows=list(re.finditer(pattern,log[offset:]))
    return rows[-1] if rows else None
