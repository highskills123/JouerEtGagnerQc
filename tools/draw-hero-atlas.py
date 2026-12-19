"""Rebuild the original three-hero Shadow Siege SVG atlas."""
from pathlib import Path

heroes = {
    'akira': ('#462536', '#ac444e', '#ffb57d', '#612c3d',
              'M20 28 17 14 24 8 29 11 36 5 41 12 48 14 43 29 36 21 30 26 25 21Z',
              'M44 39 57 14 60 12 59 17 48 42Z'),
    'yuki': ('#292755', '#5372a0', '#b4edff', '#e1e6ff',
             'M17 29 16 16 24 8 39 8 46 16 48 31 39 24 38 17 33 22 28 16 23 24 21 33Z',
             'M49 55 51 18 54 18 52 55Z M48 14 53 5 58 14 53 20Z'),
    'ren': ('#213c46', '#397767', '#ffe284', '#253639',
            'M18 28 18 16 24 9 38 7 43 13 47 17 41 29 38 20 34 26 28 21 22 30Z',
            'M44 13Q59 15 60 29Q58 42 44 46L46 42Q54 37 55 29Q54 21 46 17Z'),
}
out = ['<svg xmlns="http://www.w3.org/2000/svg" width="256" height="192" viewBox="0 0 256 192">']
for row,(hero,(shadow,coat,trim,hair,locks,weapon)) in enumerate(heroes.items()):
    for frame in range(4):
        # Idle / breath / wind-up / follow-through.
        dx,dy=[(0,0),(0,-1),(-2,1),(2,1)][frame]
        turn=[0,1,-15,16][frame]
        out.append(f'<svg x="{frame*64}" y="{row*64}" width="64" height="64" overflow="hidden" stroke="#171525" stroke-linejoin="round" stroke-linecap="round">')
        out.append(f'<g transform="translate({dx},{dy})">')
        cape={'akira':'M23 28 16 34 11 53 22 49 25 54 34 39Z',
              'yuki':'M23 29 17 36 11 53 22 54 32 51 44 54 53 50 44 35 39 28Z',
              'ren':'M26 29 18 34 12 48 20 43 22 51 30 46 37 38Z'}[hero]
        out.append(f'<path d="{cape}" fill="{coat}" stroke-width="2.1"/>')
        out.append(f'<path d="M24 42l-3 12 11 1 2-10m3-2 1 12h10l-3-15" fill="{shadow}" stroke-width="2.3"/>')
        out.append(f'<path d="M22 28l-3 10 6 9 18-2 4-8-5-9Z" fill="{shadow}" stroke-width="2"/>')
        motif={'akira':'M23 32l7 6 12-8-1 7-12 6Z',
               'yuki':'M24 30l7 10 10-10 1 8-10 7-10-8Z',
               'ren':'M20 37l19-10 4 5-19 12Z'}[hero]
        out.append(f'<path d="{motif}" fill="{trim}" stroke-width="1"/>')
        out.append('<path d="M20 20Q25 10 41 16L44 25 39 32 30 33 21 29Z" fill="#ffe1c9" stroke-width="2"/>')
        out.append(f'<path d="{locks}" fill="{hair}" stroke-width="2"/>')
        if hero=='akira':
            out.append(f'<path d="M18 22l10-5 17 2-1 4-17-1-8 4Z" fill="{trim}" stroke-width="1"/>')
        elif hero=='yuki':
            out.append(f'<path d="M42 12l-4-5 5-2 4 6-3 6Z" fill="{trim}" stroke-width="1"/>')
        else:
            out.append(f'<path d="M18 20l-7 6 9-2-5 8 10-8 19-4-1-4Z" fill="{coat}" stroke-width="1"/>')
        out.append('<path d="M26 25l3 1m7 0 3-1" fill="none" stroke-width="2"/>')
        out.append(f'<g transform="rotate({turn} 46 37)"><path d="{weapon}" fill="{trim}" stroke-width="1.6"/>')
        if hero=='ren':
            out.append('<path d="M45 15l-3 14 3 16m-6-16h19" fill="none" stroke="#fff4c9" stroke-width="1"/>')
        if hero=='yuki':
            out.append('<path d="M50 14h6" fill="none" stroke="#fff9f0" stroke-width="1.5"/>')
        out.append(f'<ellipse cx="46" cy="37" rx="4" ry="3" fill="{coat}"/></g></g></svg>')
out.append('</svg>')
Path(__file__).resolve().parents[1].joinpath('assets/web/art/td-hero-atlas.svg').write_text('\n'.join(out)+'\n',encoding='utf-8')
