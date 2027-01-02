"""Capture known synthetic test-app states from the actual Flutter reporter stream."""
import pathlib, re, struct, subprocess, sys
out=pathlib.Path('android-preview');out.mkdir(exist_ok=True)
marker=re.compile(r'PE_WEB_CONSOLE .*?\bPE_CAPTURE_(HOME|GUIDE|OFFERS|GIFTS|PAYOUTS|ACCOUNT)\b')
seen=set()
for line in sys.stdin:
    print(line,end='',flush=True)
    m=marker.search(line)
    if not m or m.group(1) in seen:continue
    key=m.group(1)
    try:
        pic=subprocess.check_output(['adb','-s','emulator-5554','exec-out','screencap','-p'],timeout=5)
        if pic[:8]!=b'\x89PNG\r\n\x1a\n' or len(pic)<1000:raise ValueError('invalid PNG')
        w,h=struct.unpack('>II',pic[16:24])
        if w<320 or h<480:raise ValueError('invalid dimensions')
        path=out/(key.lower()+'.png');path.write_bytes(pic);seen.add(key)
        print(f'PE_SCREENSHOT_CAPTURED {key} {w}x{h} {len(pic)} bytes',flush=True)
    except (OSError,ValueError,subprocess.SubprocessError) as exc:
        print(f'PE_SCREENSHOT_UNAVAILABLE {key}: {exc}',file=sys.stderr,flush=True)
