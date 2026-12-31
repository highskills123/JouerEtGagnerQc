from android_launcher_guard import launcher_close_target
xml = '''<hierarchy><node package="android" text="Pixel Launcher isn't responding"
bounds="[96,535][623,781]"/><node package="android" text="Close app"
bounds="[118,630][602,697]"/></hierarchy>'''
assert launcher_close_target(xml) == ("360","663")
assert launcher_close_target(xml.replace("Pixel Launcher", "Shadow Siege")) is None
assert launcher_close_target(xml.replace('package="android"', 'package="com.shadow.siege.game"')) is None
assert launcher_close_target(xml.replace("Close app", "Wait")) is None
assert launcher_close_target(xml.replace("[118,630][602,697]","[118,630][50,10]")) is None
assert launcher_close_target(xml.replace("</hierarchy>",'<node package="android" text="Close app" bounds="[0,0][10,10]"/></hierarchy>')) is None
assert launcher_close_target("not xml") is None
print("ANDROID_LAUNCHER_GUARD PASS exact system-only title and button, unknown/game ANR and invalid/ambiguous XML rejected")
