import struct,zlib,tempfile,unittest
from pathlib import Path
from android_legion_pixels import assert_both_camps,assert_own_zoom,assert_worker_pixels,assert_minimap_viewport

def chunk(kind,data):return struct.pack(">I",len(data))+kind+data+struct.pack(">I",zlib.crc32(kind+data)&0xffffffff)
def png(path,hide_left=False,gap=True,worker=False,viewport=None,gold_viewport=None):
    w,h=290,230
    raw=bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            lum=18 if (hide_left and x<135) or (gap and 138<=x<=152) else 70
            def edge(r):return r and ((r[0]<=x<=r[2] and y in (r[1],r[3])) or (r[1]<=y<=r[3] and x in (r[0],r[2])))
            color=(248,247,239,255) if edge(viewport) else ((255,224,160,255) if edge(gold_viewport) else ((130,170,210,255) if worker and 113<=x<=126 and 23<=y<=36 else (lum,lum,lum,255)))
            raw.extend(color)
    Path(path).write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,6,0,0,0))+chunk(b"IDAT",zlib.compress(raw))+chunk(b"IEND",b""))
class TestPixels(unittest.TestCase):
    def test_both_legion_camps_and_hidden_left(self):
        with tempfile.TemporaryDirectory() as p:
            path=Path(p)/"both.png";camera=(28,17.5,145,115,280,220)
            png(path);assert_both_camps(path,camera)
            png(path,gap=False)
            with self.assertRaisesRegex(AssertionError,"Overview gap missing"):assert_both_camps(path,camera)
            png(path,True)
            # The exact type of whole-camp concealment seen in V1630 fails.
            with self.assertRaisesRegex(AssertionError,"Camp 0"):assert_both_camps(path,camera)
    def test_own_square(self):
        with tempfile.TemporaryDirectory() as p:
            path=Path(p)/"own.png";png(path)
            assert_own_zoom(path,(6,6,60,115,100,200))
            png(path,True)
            with self.assertRaisesRegex(AssertionError,"Own square"):assert_own_zoom(path,(6,6,60,115,100,200))
    def test_worker_actual_rim_pixels(self):
        with tempfile.TemporaryDirectory() as p:
            a,b=Path(p)/"before.png",Path(p)/"after.png"
            camera=(6,6,145,115,260,200)
            png(a);png(b)
            with self.assertRaisesRegex(AssertionError,"Paid worker not visibly rendered"):assert_worker_pixels(a,b,camera,camera)
            png(b,worker=True);assert_worker_pixels(a,b,camera,camera)
    def test_minimap_requires_current_white_outline_not_gold_or_stale(self):
        with tempfile.TemporaryDirectory() as p:
            path=Path(p)/"minimap.png";own=(36,42,70,76);rival=(180,42,214,76)
            png(path,viewport=rival,gold_viewport=own);assert_minimap_viewport(path,rival)
            with self.assertRaisesRegex(AssertionError,"not yet visibly composed"):assert_minimap_viewport(path,own)
            png(path,viewport=own);assert_minimap_viewport(path,own)
            with self.assertRaisesRegex(AssertionError,"not yet visibly composed"):assert_minimap_viewport(path,rival)
if __name__=="__main__":unittest.main()
