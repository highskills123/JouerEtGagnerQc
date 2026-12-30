"""Small version-independent regexes for real Android native output."""
import re

def tower_draw(kind):
    # Godot prints the guardian name as the last argument on the line;
    # there is no trailing space after it.
    return rf"SS_NATIVE_DRAFT_TOWER_DRAW {re.escape(kind)}\b"

def current_offer(wave,seed,kind):
    # Deferred layout can change coordinates between waves. Never accept
    # the same guardian's coordinate in an earlier preparation.
    return rf"SS_NATIVE_DRAFT_PHASE build {int(wave)} \d+ {int(seed)}[\s\S]*?SS_NATIVE_TOUCH DRAFT_OFFER_{re.escape(kind.upper())} (\d+) (\d+)"
