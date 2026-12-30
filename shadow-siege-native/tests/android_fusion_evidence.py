"""Parse only complete current actual Fusion build evidence groups."""
import re

def current_build(log, wave, expected=None):
    starts=list(re.finditer(r"SS_NATIVE_FUSION_BUILD_STATE (\d+) (\d+) (\d+) (\d+)",log))
    if not starts:return None
    start=starts[-1];values=tuple(map(int,start.groups()))
    if values[0]!=wave or (expected is not None and values!=expected):return None
    block=log[start.end():]
    end=re.search(r"SS_NATIVE_FUSION_BUILD_END (\d+) (\d+) (\d+) (\d+)",block)
    if not end or tuple(map(int,end.groups()))!=values:return None
    block=block[:end.start()]
    pair=re.search(r"SS_NATIVE_FUSION_PAIR (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)",block)
    touch=re.search(r"SS_NATIVE_TOUCH FUSION_PAIR_ANCHOR (\d+) (\d+)",block)
    if bool(pair)!=bool(touch):return None
    if pair and tuple(map(int,pair.groups()[:4]))!=values:return None
    return {"state":values,"anchor":pair.groups()[4:] if pair else None,"touch":touch.groups() if touch else None}
