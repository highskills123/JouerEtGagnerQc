"""Actual touch login: fill the stable form before opening the bounded connection."""

def login(adb, wait, tap, name):
    tap("MODES")
    tap("RANKED_PVP")
    tap("PVP_NAME")
    adb("shell", "input", "text", name.replace(" ", "%s"))
    adb("shell", "input", "keyevent", "KEYCODE_ENTER")
    # The keyboard submission must report the actual entered length and
    # settled position of the enabled Connect button, not an old log target.
    info = wait(r"SS_NATIVE_PVP_LOGIN_FORM disconnected " + str(len(name)) + r" (\d+) (\d+)")
    adb("shell", "input", "tap", *info.groups())
    ready = wait(r"SS_NATIVE_PVP_LOGIN_FORM connected " + str(len(name)) + r" (\d+) (\d+)")
    adb("shell", "input", "tap", *ready.groups())
    wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
