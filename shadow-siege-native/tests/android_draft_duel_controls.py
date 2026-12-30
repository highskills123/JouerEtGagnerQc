"""Read only a complete, current actual UI control generation."""
import re
MARKER=re.compile(r"SS_NATIVE_DRAFT_DUEL_CONTROLS (\d+) (\d+) (\w+) (\d+)")
END=re.compile(r"SS_NATIVE_DRAFT_DUEL_CONTROLS_END (\d+)")
def complete_controls(log,round_id,phase,after=-1):
    """Never use an older whole record while a newer one is half emitted."""
    markers=list(MARKER.finditer(log))
    if not markers:return None
    m=markers[-1]
    token,round_value,phase_value,scroll=m.groups()
    if int(token)<=after or int(round_value)!=round_id or phase_value!=phase:return None
    body=log[m.end():]
    end=END.search(body)
    if end is None or end.group(1)!=token:return None
    body=body[:end.start()]
    # Both navigation controls and actual selected-state marker are
    # emitted synchronously by the same visible native control generation.
    if not all(re.search(r"SS_NATIVE_TOUCH "+name+r" \d+ \d+",body) for name in ("DUEL_PREV","DUEL_NEXT")):return None
    if not re.search(r"SS_NATIVE_DRAFT_DUEL_SELECTED \w+ -?\d+ -?\d+ (?:true|false)",body):return None
    return int(token),int(scroll),body
