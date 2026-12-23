"""Rebuild the original Shadow Siege enemy sprite sheet (no dependencies)."""
from pathlib import Path
from math import sin, tau
from html import escape

# Body, light plane, design accent, and glowing face/core on each distinct model.
models = {
 'phantom': ('#524487','#8d83c3','#dddbff', 'M4 40 12 28 17 13 27 7 37 13 42 28 50 41 38 36 35 52 27 45 19 52 15 38Z','M13 34 23 14 27 14 19 38 18 45 17 34Z','M23 25h8l-2 5h-4Z'),
 'titan': ('#6a4939','#c58d5d','#ffe49b', 'M3 21 10 12 19 16 20 8 34 8 36 16 44 12 51 21 46 37 38 43 16 43 8 37Z','M9 22 17 19 20 31 34 31 37 19 45 22 42 34 34 39h-14l-8-5Z','M21 19h12l-2 5h-8Z'),
 'scout': ('#713b39','#d97067','#fff0b6','M11 35 15 25 13 11 23 17 27 13 32 17 43 11 39 27 47 37 36 44 17 44Z','M15 29 23 22 27 26 32 22 42 31 36 37 27 42 17 37Z','M20 29 25 31 22 34ZM34 29l-5 2 3 3Z'),
 'swift': ('#264b57','#43a6a4','#baffc0','M3 24 14 8 23 21 27 17 31 21 41 8 51 24 45 39 35 36 27 48 19 36 9 39Z','M7 25 15 13 20 25 16 32ZM47 25 39 13 34 25 38 32Z','M21 27l6-4 6 4-6 5Z'),
 'armor': ('#613c4a','#dd7866','#ffdf94','M7 36 13 22 6 7 20 14 27 10 35 14 48 7 41 22 47 36 37 44 17 44Z','M15 23 27 17 39 23 41 34 34 39 27 35 20 39 13 34Z','M18 26l7 2-3 4ZM36 26l-7 2 3 4Z'),
 'shield': ('#2a5556','#79bfae','#d3ffeb','M9 16 16 10 38 10 45 16 48 36 40 48 27 55 14 48 6 36Z','M14 21 27 16 40 21 39 36 34 44 27 48 19 44 15 36Z','M27 22 33 30 27 39 21 30Z'),
 'healer': ('#38523f','#7eab60','#e4ffa0','M7 44 14 29 13 20 24 7 37 21 35 29 41 44 23 49ZM43 17H48V50H43Z','M17 22 24 13 33 22 29 28H21ZM10 44l13-11 15 11-15 3Z','M19 22h10v3h-10ZM41 14l4-9 5 9-5 6Z'),
 'wraith': ('#42244e','#a45b98','#fdc4ed','M4 30 12 12 21 24 27 6 33 24 42 12 50 30 40 34 45 47 34 41 27 53 20 41 9 47 14 34Z','M10 28 14 20 23 31 17 36ZM44 28 40 20 31 31 37 36Z','M21 28l6-5 6 5-6 8Z'),
 'boss': ('#50243d','#bb4d64','#ffd4a0','M2 32 3 11 15 19 18 6 23 14 27 3 31 14 36 6 39 19 51 11 52 32 42 39 38 48 27 54 16 48 12 39Z','M6 16l11 9-3 11-8-6ZM48 16l-11 9 3 11 8-6ZM20 22l7-4 7 4 4 13-11 12-11-12Z','M20 28h14l-3 5h-8ZM27 36l4 4-4 4-4-4Z'),
 'boss-enraged': ('#562139','#fa646c','#ffe0a4',
   'M1 15 11 21 8 3 19 13 22 6 27 13 32 6 35 13 46 3 43 21 53 15 50 34 42 38 47 48 35 45 27 56 19 45 7 48 12 38 4 34Z',
   'M5 20l13 8-5 9-7-5ZM49 20l-13 8 5 9 7-5ZM18 26l9-8 9 8 3 12-12 10-12-10Z',
   'M21 27l6 4 6-4-3 8h-6ZM27 39l4 4-4 4-4-4Z'),
 'boss-eclipse': ('#2e204c','#9678eb','#ffe7ac',
   'M2 35 2 16 11 22 17 8 27 1 37 8 43 22 52 16 52 35 48 44 41 38 36 49 27 57 18 49 13 38 6 44Z',
   'M12 21l5-10 10-7 10 7 5 10-4 3-5-8-6-5-6 5-5 8ZM4 22l13 11-5 5-6 2ZM50 22l-13 11 5 5 6 2ZM17 34l10-10 10 10-10 18Z',
   'M27 27l7 8-7 7-7-7ZM14 16l3 4-3 4-3-4ZM40 16l3 4-3 4-3-4Z'),
 'warden': ('#704231','#d99b53','#ffe6a8',
   'M6 22 17 16 18 8 27 2 36 8 37 16 48 22 44 37 39 45 27 52 15 45 10 37Z',
   'M14 27l5-7 8-3 8 3 5 7-3 13-10 7-10-7ZM23 11l4-4 4 4-4 5Z',
   'M27 25l7 6-2 8-5 4-5-4-2-8Z'),
 'husk': ('#67406a','#c97cb2','#ffe0f4',
   'M27 2 46 13 51 32 40 48 27 55 14 48 3 32 8 13Z',
   'M24 10 23 22 30 30 23 39 24 46 11 38 8 28 14 16ZM30 9 40 16 46 28 43 39 29 49 29 41 36 30 28 21Z',
   'M27 8l-3 14 9 8-7 10 1 9 3-8 7-11-10-10ZM12 26l7-3-2 6ZM42 26l-7-3 2 6Z'),
 'splinter': ('#864d8c','#e38bc5','#fff0fa',
   'M29 4 43 18 49 27 34 39 23 53 18 36 6 29 15 15Z',
   'M28 11 39 21 41 28 29 34 24 43 22 32 12 27 19 19Z',
   'M29 16l-5 10 4 6 7-8Z'),
 'empress': ('#3d4269','#84aecb','#ddffff',
   'M2 37 13 19 6 4 19 10 27 1 35 10 48 4 41 19 52 37 42 44 37 54 27 50 17 54 12 44Z',
   'M9 11l13 8-6 13-8 5 4-18ZM45 11l-13 8 6 13 8 5-4-18ZM19 25l8-9 8 9 3 12-11 11-11-11Z',
   'M27 21l6 9-6 11-6-11ZM12 14l3 7-5-3ZM42 14l-3 7 5-3Z'),
 'empress-awakened': ('#374161','#b0e6ef','#eeffff',
   'M1 40 6 13 16 21 13 3 22 14 27 0 32 14 41 3 38 21 48 13 53 40 42 37 44 51 35 45 27 57 19 45 10 51 12 37Z',
   'M9 21l11 7-4 11-6-4ZM45 21l-11 7 4 11 6-4ZM27 19l10 10-3 14-7 9-7-9-3-14Z',
   'M27 24l7 9-7 12-7-12ZM12 27l3 5-3 6-3-6ZM42 27l3 5-3 6-3-6Z'),
 'reflection': ('#4b6b95','#a4e6f1','#edffff',
   'M27 1 44 10 51 27 44 42 27 55 10 42 3 27 10 10Z',
   'M27 7 40 14 45 27 39 40 27 47 15 40 9 27 15 14Z',
   'M16 27l15-13 7 5-22 20 7 5 14-14-6-2Z'),
 'hound': ('#713f38','#df8851','#fff1bd',
   'M2 30 8 20 18 20 24 10 34 13 39 4 43 18 53 24 51 33 39 35 36 44 19 44 12 36 5 37Z',
   'M10 25 23 22 28 16 36 17 42 23 36 29 27 26 20 35 12 32ZM39 21l9 5-10 4Z',
   'M36 22l6 2-5 3ZM45 32l4-3-1 5ZM11 22l4 3-6 5Z'),
 'tempest': ('#235b59','#67d7bb','#edfff2',
  'M27 1 34 14 46 5 49 19 54 28 44 37 39 51 27 57 15 51 10 37 0 28 5 19 8 5 20 14Z',
  'M7 15l13 7-8 9-9-3ZM47 15l-13 7 8 9 9-3ZM16 34l11-15 11 15-11 15Z',
  'M27 22l5 12-5 9-5-9ZM11 21l4 5-7-1ZM43 21l-4 5 7-1Z'),
 'tempest-charged': ('#286b66','#a2f5d0','#ffffff',
  'M27 0 37 12 53 2 49 20 55 28 43 35 50 50 34 46 27 58 20 46 4 50 11 35 0 28 5 20 1 2 17 12Z',
  'M9 9l13 13-12 8-4-6ZM45 9l-13 13 12 8 4-6ZM16 35l11-16 11 16-11 17Z',
  'M27 21l7 13-7 14-7-14ZM5 30l8-4-2 9ZM49 30l-8-4 2 9Z'),
 'scarab': ('#244d48','#6fbd91','#d5f9d0',
   'M27 4 36 8 46 15 50 26 47 40 38 49 27 54 16 49 7 40 4 26 8 15 18 8Z M10 19 1 13 5 25 1 30 8 35 2 45 13 42Z M44 19 53 13 49 25 53 30 46 35 52 45 41 42Z',
   'M26 10 15 15 10 27 14 40 25 49Z M28 10 39 15 44 27 40 40 29 49Z',
   'M27 7l5 8-5 8-5-8Z M15 27l7 5-7 4Z M39 27l-7 5 7 4Z'),
 'sovereign': ('#3a5541','#9ec477','#efffd0',
   'M27 2 35 10 46 4 45 16 52 25 48 35 39 38 40 48 27 57 14 48 15 38 6 35 2 25 9 16 8 4 19 10Z',
   'M11 13l7 7-9 9-3-6ZM43 13l-7 7 9 9 3-6ZM17 34l10-15 10 15-10 17Z',
   'M27 19l7 12-7 12-7-12Z M13 24l6-4-1 8Z M41 24l-6-4 1 8Z'),
 'sovereign-ritual': ('#4a6749','#d7ed9d','#fff8c4',
   'M27 0 38 11 52 2 48 18 55 27 49 40 38 43 39 52 27 58 15 52 16 43 5 40 0 27 6 18 2 2 16 11Z',
   'M6 9l14 12-9 9-5-8ZM48 9l-14 12 9 9 5-8ZM15 36l12-18 12 18-12 19Z',
   'M27 20l8 14-8 12-8-12Z M9 31l7-2-3 7Z M45 31l-7-2 3 7Z'),
 'binder': ('#4d3864','#a78ad7','#f2dfff',
   'M27 3 36 11 43 8 49 21 45 33 51 45 39 51 27 46 15 51 3 45 9 33 5 21 11 8 18 11Z',
   'M13 19l14-9 14 9-4 10-10 6-10-6Z M11 34l9 3-3 9-7-2ZM43 34l-9 3 3 9 7-2Z',
   'M21 23h12l-3 5h-6Z M27 35l7 5-7 7-7-7Z M8 18l3-6 3 6ZM46 18l-3-6-3 6Z'),
}
flying = {'phantom','swift','wraith','boss','boss-enraged','boss-eclipse','splinter','empress','empress-awakened','reflection','tempest','tempest-charged'}
size, count = 64, 6
out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{count*size}" height="{len(models)*size}" viewBox="0 0 {count*size} {len(models)*size}">']
out.append('<defs>')
for key,(dark,light,glow,body,facet,core) in models.items():
    out.append(f'<g id="{escape(key)}" stroke-linejoin="round"><path d="{body}" fill="{dark}" stroke="#100e20" stroke-width="3"/><path d="{facet}" fill="{light}" stroke="#241a35" stroke-width="1.2"/><path d="{core}" fill="{glow}"/></g>')
out.append('</defs>')
for row,(key,(dark,light,glow,*_)) in enumerate(models.items()):
    for frame in range(count):
        swing = sin(frame*tau/count)
        rise = abs(swing)*2 if key not in flying else swing*3
        out.append(f'<g transform="translate({frame*size+5},{row*size+4})">')
        if key not in flying:
            for side in (-1,1):
                x = 27+side*9
                dx, dy = side*swing*5, max(0,side*swing)*4
                out.append(f'<path d="M{x} 39l{dx:.2f} {11-dy:.2f}" stroke="#171426" stroke-width="7" stroke-linecap="round"/><ellipse cx="{x+dx:.2f}" cy="{51-dy:.2f}" rx="5" ry="2.6" fill="{light}" stroke="#171426" stroke-width="1.3"/>')
        else:
            for side in (-1,1):
                x=27+side*15
                out.append(f'<path d="M{x} 34q{side*(7+swing*3):.2f} 3 {side*6} {9+swing*4:.2f}" fill="none" stroke="{glow}" stroke-opacity=".32" stroke-width="2"/>')
        out.append(f'<use href="#{key}" transform="translate(0,{-rise:.2f})"/>')
        out.append('</g>')
out.append('</svg>')
Path(__file__).resolve().parents[1].joinpath('assets/web/art/td-enemy-atlas.svg').write_text('\n'.join(out)+'\n',encoding='utf-8')
