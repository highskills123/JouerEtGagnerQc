"""Real screenshot visual guard: no opaque sibling may hide a Legion camp."""
import struct
import zlib
from statistics import median
from pathlib import Path

def _paeth(a,b,c):
    p=a+b-c; pa=abs(p-a); pb=abs(p-b); pc=abs(p-c)
    return a if pa<=pb and pa<=pc else b if pb<=pc else c

def decode_png(path,max_rows=None):
    raw=Path(path).read_bytes()
    assert raw[:8]==b"\x89PNG\r\n\x1a\n"
    offset=8; encoded=bytearray()
    while offset<len(raw):
        count=struct.unpack_from(">I",raw,offset)[0]; tag=raw[offset+4:offset+8]
        part=raw[offset+8:offset+8+count];offset+=12+count
        if tag==b"IHDR":w,h,depth,kind,compression,filtering,interlace=struct.unpack(">IIBBBBB",part)
        elif tag==b"IDAT":encoded.extend(part)
        elif tag==b"IEND":break
    assert depth==8 and kind in (2,6) and compression==filtering==interlace==0
    channels=4 if kind==6 else 3;stride=w*channels
    decoded=zlib.decompress(encoded);assert len(decoded)==h*(stride+1)
    rows=[];previous=bytearray(stride)
    for y in range(h if max_rows is None else min(h,max_rows)):
        start=y*(stride+1);mode=decoded[start];row=bytearray(decoded[start+1:start+1+stride]);assert mode in range(5)
        if mode:
            for i in range(stride):
                a=row[i-channels] if i>=channels else 0;b=previous[i];c=previous[i-channels] if i>=channels else 0
                v=a if mode==1 else b if mode==2 else (a+b)//2 if mode==3 else _paeth(a,b,c)
                row[i]=(row[i]+v)&255
        rows.append(row);previous=row
    return w,h,channels,rows

def sampled_luma(image,rect):
    w,h,ch,rows=image
    x0,y0,x1,y1=map(int,rect);assert 0<=x0<x1<=w and 0<=y0<y1<=h
    values=[sum(rows[y][x*ch:x*ch+3])/3 for y in range(y0,y1,4) for x in range(x0,x1,4)]
    return {"median":round(median(values),2),"bright_fraction":round(sum(v>40 for v in values)/len(values),3)}

def overview_metrics(path,camera,extent=(57,36),camp_width=27):
    _,_,center_x,center_y,width,height=camera
    unit=min(width/extent[0],height/extent[1]);left=center_x-extent[0]*unit/2;top=center_y-extent[1]*unit/2
    image=decode_png(path)
    values=[]
    for side in range(2):
        start=left+(extent[0]-camp_width)*unit*side
        # Sample the interior, not the colored outline or HUD.
        values.append(sampled_luma(image,(start+1.3*unit,top+1.3*unit,start+(camp_width-1.3)*unit,top+(extent[1]-1.3)*unit)))
    return values

def assert_both_camps(path,camera,extent=(57,36),camp_width=27):
    values=overview_metrics(path,camera,extent,camp_width)
    for side,v in enumerate(values):
        assert v["median"]>=35 and v["bright_fraction"]>=.58, f"Camp {side} hidden or too dark: {values}"
    assert min(v["median"] for v in values)>=.60*max(v["median"] for v in values), f"Camp contrast mismatch: {values}"
    # Both camps are separated by a real three-cell dark corridor. A stale
    # zoomed-in square can cover both sample regions with bright terrain;
    # requiring the actual central gap rejects that misleading screenshot.
    _,_,cx,cy,w,h=camera
    unit=min(w/extent[0],h/extent[1])
    gap=sampled_luma(decode_png(path),(cx-unit*.65,cy-extent[1]*unit*.37,cx+unit*.65,cy+extent[1]*unit*.37))
    assert gap["median"]<40 and gap["bright_fraction"]<.22, f"Overview gap missing (stale zoom or obscured camps): {gap}"
    return values

def assert_own_zoom(path,camera):
    _,_,cx,cy,w,h=camera
    v=sampled_luma(decode_png(path),(cx-w*.35,cy-h*.35,cx+w*.35,cy+h*.35))
    assert v["median"]>=35 and v["bright_fraction"]>=.58, f"Own square terrain hidden: {v}"
    return v

def assert_worker_pixels(before,after,camera_before,camera_after):
    """Actual paid artisan alters pixels in its known, road-free rim.
    Use world-relative sampling so small HUD layout changes cannot shift
    the comparison into a nearby road, button or another fighter.
    """
    a,b=decode_png(before),decode_png(after)
    def rgb(image,camera,x,y):
        _,_,cx,cy,w,h=camera;unit=min(w,h)/13
        px=round(cx+(x-6)*unit);py=round(cy+(y-6)*unit)
        iw,ih,ch,rows=image
        assert 0<=px<iw and 0<=py<ih
        return rows[py][px*ch:px*ch+3]
    changed=0;xs=set();ys=set()
    for iy in range(32):
        for ix in range(40):
            x=3.65+1.5*ix/39;y=-.40+1.40*iy/31
            if sum(abs(u-v) for u,v in zip(rgb(a,camera_before,x,y),rgb(b,camera_after,x,y)))>66:
                changed+=1;xs.add(ix);ys.add(iy)
    result={"changed_fraction":round(changed/1280,3),"columns":len(xs),"rows":len(ys)}
    assert changed>=70 and len(xs)>=8 and len(ys)>=13, f"Paid worker not visibly rendered on rim: {result}"
    return result

def assert_minimap_viewport(path,bounds):
    """Require the actual bright ivory camera outline on all four edges.
    The fixed owned-sector gold line and blue/red routes do not count.
    A stale composited camera frame must fail until the new line is visible.
    """
    x0,y0,x1,y1=map(int,bounds)
    w,h,ch,rows=decode_png(path,max_rows=y1+3)
    assert 3<=x0<x1<=w-3 and 3<=y0<y1<=h-3 and min(x1-x0,y1-y0)>=10, bounds
    def bright(x,y):
        rgb=rows[y][x*ch:x*ch+3]
        return min(rgb)>=220 and max(rgb)-min(rgb)<=36
    def near(x,y):
        return any(bright(px,py) for px in range(x-2,x+3) for py in range(y-2,y+3))
    def points(a,b):return [round(a+(b-a)*i/10) for i in range(2,9)]
    ratios=[sum(near(x,y0) for x in points(x0,x1))/7,
            sum(near(x,y1) for x in points(x0,x1))/7,
            sum(near(x0,y) for y in points(y0,y1))/7,
            sum(near(x1,y) for y in points(y0,y1))/7]
    result={name:round(value,3) for name,value in zip(("top","bottom","left","right"),ratios)}
    assert min(ratios)>=5/7, f"Minimap camera outline not yet visibly composed: {result}, bounds={bounds}"
    return result
