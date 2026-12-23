"""Build the original Shadow Siege guardian silhouettes and two action poses."""
from pathlib import Path

# Standalone silhouettes and accessories rather than palette swaps.
guardians = {
 'blade': ('#a14f41','#ffba79',
  'M12 43 16 23 25 24 37 20 45 27 48 44 35 49 22 48Z',
  'M20 23 19 13 26 8 33 9 40 16 38 25 34 33 25 33Z',
  'M22 18 33 15 40 18 37 23 25 24Z',
  'M42 36 54 12 59 7 60 14 46 39Z M39 34l9 5-2 3-9-5Z'),
 'frost': ('#4a6c9e','#a5ebff',
  'M14 48 18 33 23 24 36 24 43 33 49 48 38 52 19 52Z',
  'M16 24 20 15 29 7 38 14 44 25 38 31 23 31Z',
  'M22 24 27 17 32 17 38 24 34 31 25 30Z',
  'M47 52l3-33h4l-3 33Z M46 15l6-11 7 10-7 8Z'),
 'spirit': ('#5b3e80','#fda5d9',
  'M11 45 19 27 30 25 39 26 43 43 36 47 23 47 9 52Z',
  'M20 22 22 12 30 9 40 12 42 20 37 32 28 32Z',
  'M20 20l-7-5 2 8 9 4 16-8-2-6-9 3Z',
  'M44 13Q58 14 59 29Q58 45 44 47L45 43Q54 39 55 29Q55 20 45 17Z M44 15l-4 14 4 16m-4-16h16'),
 'nova': ('#5b497e','#d8bdff',
  'M10 42 17 29H46L53 42 48 52H15Z',
  'M19 37 18 20 24 11H38L46 20 44 37 33 43Z',
  'M25 24l7-11 7 11-7 12Z',
  'M11 27l4-6 4 6-4 6Z M46 27l4-6 4 6-4 6Z M26 9l6-5 6 5-6 2Z'),
 'thunder': ('#725544','#ffe47c',
  'M9 37 16 26 26 24 37 25 48 29 54 39 47 49H17Z',
  'M20 21 22 12 30 8 36 10 42 18 40 25 34 34H25Z',
  'M20 21l9-4 12 2-3 5H22Z M29 39l5-7-1 5h5l-7 9 1-7Z',
  'M40 30l8-3 9 5-1 7-5 4-10-1-4-6Z M11 30l-4 4 2 8 8 2 5-5-3-7Z'),
 'flame': ('#77364d','#ff9876',
  'M13 48 22 29 25 26 38 26 44 36 47 48 40 52 24 48 18 52Z',
  'M17 22 21 16 29 5 34 13 40 11 40 18 46 22 41 26 35 25 34 32 25 32 22 26Z',
  'M15 22l26-5 7 6-6 5-7-3-13 2Z',
  'M45 53l4-32 4 1-4 31Z M49 25l-5-9 6-10 1 7 7-4-2 11Z'),
 'prism': ('#35695e','#a4ffe6',
  'M10 45 17 27 25 26 30 35 36 26 44 27 49 48 40 52 29 47 19 52Z',
  'M17 23 21 11 30 6 41 12 44 23 38 32 23 32Z',
  'M17 23l13-8 14 8-5 4-9-5-9 5Z M22 37l8 4 9-4-4 9h-9Z',
  'M47 49l-2-24 8-7 8 8-3 23-5 5Z M49 29l4-6 5 6-5 12Z'),
 'bell': ('#664e91','#e5c3ff',
  'M9 47 17 31 25 27 39 27 48 32 55 46 45 50 32 46 19 52Z',
  'M17 22 22 14 25 7 32 12 39 7 44 16 47 25 40 31 23 31Z',
  'M19 23l8-7 5 3 7-3 6 8-7 3H26Z M17 40l7-7 8 8 8-8 7 8-7 3-8-3-8 4Z',
  'M41 40l4-5 1-10 6-6 6 5 2 12 3 4-7 4H47Z M50 43h5v3l-3 3-2-3Z'),
 'gale': ('#386b62','#aef0ce',
  'M10 48 16 33 25 25 38 24 48 32 54 46 42 50 30 45 20 52Z',
  'M18 23 22 12 31 7 40 13 44 24 37 32H25Z',
  'M20 22l11-7 12 7-8 4h-9Z M18 42l12-10 12 10-12 5Z',
  'M40 37l-1-16 7-8 10-1 5 7-5 11-12 10Z M43 23l14-4 M44 29l11-7'),
 'sun': ('#95703f','#ffe196',
  'M10 49 17 33 24 26 38 26 45 31 54 49 38 53 30 46 19 53Z',
  'M17 24 21 12 29 6 38 10 45 24 38 32 24 32Z',
  'M19 22l12-8 13 8-7 4H25Z M21 38l9-7 11 7-11 7Z',
  'M45 53l2-25h4l-2 25Z M49 5l3 8 7 1-5 5 2 7-7-3-7 3 2-7-5-5 7-1Z'),
 'moon': ('#635383','#c6b5ff',
  'M8 48 15 31 25 25 37 25 47 31 54 46 43 52 32 47 19 52Z',
  'M17 23 22 13 31 7 41 13 45 24 38 32 24 32Z',
  'M18 20l12-8 14 9-7 5H24Z M19 43l11-11 12 11-12 6Z',
  'M39 49l10-34 4 1-11 35Z M47 19l1-10 6-5 2 10-4 8Z'),
}
height = len(guardians)*64
out=[f'<svg xmlns="http://www.w3.org/2000/svg" width="192" height="{height}" viewBox="0 0 192 {height}">']
for row,(kind,(coat,light,body,head,trim,weapon)) in enumerate(guardians.items()):
    for pose in range(3):
        shift=[0,-1,1][pose]
        turn=[0,-12,12][pose]
        out.append(f'<svg x="{pose*64}" y="{row*64}" width="64" height="64" overflow="hidden" stroke="#171525" stroke-linecap="round" stroke-linejoin="round">')
        out.append(f'<g transform="translate({shift},0)">')
        out.append(f'<path d="{body}" fill="{coat}" stroke-width="2.3"/><path d="{head}" fill="#28243f" stroke-width="2.3"/><path d="{trim}" fill="{light}" stroke-width="1.3"/>')
        if kind not in ('nova','blade'):
            out.append('<path d="M26 26l3 1m6-1 3-1" fill="none" stroke="#fff0d6" stroke-width="1.2"/>')
        out.append(f'<path d="{weapon}" fill="{light}" stroke-width="1.5" transform="rotate({turn} 44 36)"/>')
        if pose==2:
            out.append(f'<path d="M55 21l5-4m-4 10 5-1" stroke="{light}" fill="none" stroke-width="1.5"/>')
        out.append('</g></svg>')
out.append('</svg>')
Path(__file__).resolve().parents[1].joinpath('assets/web/art/td-guardian-atlas.svg').write_text('\n'.join(out)+'\n',encoding='utf-8')
