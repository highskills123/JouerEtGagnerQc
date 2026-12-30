"""Parse complete and explicitly current actual Fusion build evidence groups."""
import re

_FIELDS=r"(\d+) (\d+) (\d+) (\d+)"
_SUFFIX=r"(?: ([a-zA-Z0-9_]+) (\d+))?"

def current_build(log, wave, expected=None, choice=None):
    starts=list(re.finditer(r"SS_NATIVE_FUSION_BUILD_STATE "+_FIELDS+_SUFFIX,log))
    if not starts:return None
    start=starts[-1];values=tuple(map(int,start.groups()[:4]));chosen,generation=start.groups()[4:]
    if values[0]!=wave or (expected is not None and values!=expected):return None
    if choice is not None:
        # The exact incoming draft selection changes the arena height even
        # when wave, gold, guardian count and fusion count remain identical.
        # Reject a complete but pre-choice group, including historical logs.
        choices=list(re.finditer(fr"SS_NATIVE_DRAFT_CHOICE {wave+1} ([a-zA-Z0-9_]+)",log))
        if not choices or choices[-1].group(1)!=choice or start.start()<choices[-1].end():return None
        if chosen!=choice or generation is None:return None
    block=log[start.end():]
    end=re.search(r"SS_NATIVE_FUSION_BUILD_END "+_FIELDS+_SUFFIX,block)
    if not end or tuple(map(int,end.groups()[:4]))!=values or end.groups()[4:]!=(chosen,generation):return None
    block=block[:end.start()]
    pair=re.search(r"SS_NATIVE_FUSION_PAIR "+_FIELDS+r" (\d+) (\d+)"+_SUFFIX,block)
    touch=re.search(r"SS_NATIVE_TOUCH FUSION_PAIR_ANCHOR (\d+) (\d+)",block)
    if bool(pair)!=bool(touch):return None
    if pair and (tuple(map(int,pair.groups()[:4]))!=values or pair.groups()[6:]!=(chosen,generation)):return None
    result={"state":values,"anchor":pair.groups()[4:6] if pair else None,"touch":touch.groups() if touch else None}
    if generation is not None:result["generation"]=int(generation)
    return result
