"""Original deterministic vector landscapes for the twelve Shadow Siege realms."""
from pathlib import Path
from random import Random

OUT=Path(__file__).resolve().parents[1]/'assets/web/art'
SCENES=[
 ('sakura','#f1a9c9','#6e4966','#243044'),('city','#b5a6ff','#454a86','#111b39'),
 ('shrine','#ffc38f','#9a4b50','#301e38'),('ice','#c9f7ff','#547d9c','#172e55'),
 ('forest','#adf0b5','#39765c','#162e38'),('void','#d8abff','#684b91','#231738'),
 ('harbor','#85edff','#386395','#172944'),('ash','#ffad7b','#80485a','#341d30'),
 ('jade','#8fdfb0','#376e5a','#172e2a'),('crystal','#bad9ff','#536bba','#202344'),
 ('skyline','#ff84b9','#77395f','#24182e'),('eclipse','#e8b9ff','#603c82','#1d132e'),
]
for i,(theme,light,mid,dark) in enumerate(SCENES):
 r=Random(1400+i)
 shapes=[f'<svg xmlns="http://www.w3.org/2000/svg" width="600" height="480" viewBox="0 0 600 480"><defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="{dark}"/><stop offset=".62" stop-color="{mid}"/><stop offset="1" stop-color="{dark}"/></linearGradient><radialGradient id="halo"><stop stop-color="{light}" stop-opacity=".58"/><stop offset="1" stop-color="{light}" stop-opacity="0"/></radialGradient></defs><rect width="600" height="480" fill="url(#sky)"/>']
 sunx=130+(i*77)%340
 shapes += [f'<circle cx="{sunx}" cy="112" r="116" fill="url(#halo)"/>',f'<circle cx="{sunx}" cy="112" r="42" fill="{light}" opacity=".85"/>']
 if theme=='eclipse': shapes.append(f'<circle cx="{sunx+13}" cy="104" r="40" fill="{dark}"/>')
 for layer in range(3):
  points=' '.join(f'{x},{r.randint(145+layer*45,245+layer*55)}' for x in range(-40,681,80))
  shapes.append(f'<path d="M-40 480 L{points} L680 480Z" fill="{dark}" opacity="{.35+layer*.17}"/>')
 if theme in {'city','harbor','skyline'}:
  for x in range(-10,610,68):
   h=r.randint(90,225);y=365-h;w=r.randint(42,64)
   shapes.append(f'<path d="M{x} 400V{y}h{w}V400Z" fill="{dark}" stroke="{mid}" stroke-width="2"/>')
   for yy in range(y+15,360,25):
    for xx in range(x+10,x+w-5,18):
     if r.random()>.28:shapes.append(f'<rect x="{xx}" y="{yy}" width="6" height="10" rx="1" fill="{light}" opacity=".55"/>')
   if theme=='harbor':shapes.append(f'<path d="M{x} 365V{y-15}h35l18 25" fill="none" stroke="{light}" opacity=".5" stroke-width="4"/>')
  shapes.append(f'<path d="M0 390Q130 376 300 400T600 390V480H0Z" fill="{mid}" opacity=".65"/>')
 elif theme in {'ice','crystal'}:
  for x in range(0,650,65):
   height=r.randint(70,180);y=390-height
   shapes.append(f'<path d="M{x-22} 410L{x-30} {y+45}L{x} {y}L{x+23} {y+55}L{x+27} 410Z" fill="{mid}" stroke="{light}" stroke-width="2"/><path d="M{x} {y}L{x-5} 410l32 0-4-{height-55}" fill="{light}" opacity=".35"/>')
 elif theme in {'forest','jade','sakura'}:
  for x in range(-20,630,86):
   y=r.randint(120,210);h=320-y
   shapes.append(f'<path d="M{x} 410Q{x-18} 300 {x+12} {y+30}M{x} 300l-40-70M{x} 270l35-45" stroke="{dark}" stroke-width="13" fill="none"/>')
   for dx,dy,rad in [(-29,38,43),(22,21,50),(-1,-8,49)]:
    shapes.append(f'<circle cx="{x+dx}" cy="{y+dy}" r="{rad}" fill="{mid}" stroke="{light}" stroke-opacity=".45" stroke-width="2"/>')
   if theme=='sakura':
    for _ in range(6):shapes.append(f'<ellipse cx="{x+r.randrange(-40,45)}" cy="{y+r.randrange(-20,90)}" rx="5" ry="2" fill="{light}" opacity=".8"/>')
 else:
  for x in [80,240,400,560]:
   y=r.randint(210,280)
   if theme in {'void','eclipse'}:
    shapes.append(f'<path d="M{x-32} 400V{y}L{x} {y-65}L{x+32} {y}V400Z" fill="{dark}" stroke="{light}" stroke-opacity=".5" stroke-width="2"/><circle cx="{x}" cy="{y+17}" r="14" fill="none" stroke="{light}" opacity=".8"/>')
   else:
    shapes.append(f'<path d="M{x-25} 408V{y}h12v{408-y}m26 0V{y}h12v{408-y}M{x-43} {y+2}h86l-8-12h-70Z" fill="{dark}" stroke="{light}" stroke-opacity=".6" stroke-width="3"/>')
  if theme=='ash':
   shapes.append(f'<path d="M0 420L100 398l80 29 120-26 155 34 145-20V480H0Z" fill="{light}" opacity=".38"/>')
 for _ in range(27):
  x=r.randrange(600);y=r.randrange(70,410);rad=r.choice([1,2,3]);shapes.append(f'<circle cx="{x}" cy="{y}" r="{rad}" fill="{light}" opacity=".34"/>')
 shapes.append(f'<path d="M0 428Q150 400 300 440T600 428V480H0Z" fill="{dark}" opacity=".9"/></svg>')
 (OUT/f'td-realm-{i}.svg').write_text('\n'.join(shapes)+'\n')
