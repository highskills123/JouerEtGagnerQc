"""Pack a generated transparent 3x3 fighter sheet without inventing source detail."""
from pathlib import Path
from PIL import Image
import argparse, hashlib, json, shutil

def build(source,role,y_cuts=None,scale=1.1,last_row_x_cuts=None):
    root=Path(__file__).resolve().parents[1]
    master_dir=root/"art_masters"
    name=f"vanguard-{role}-atlas"
    original=master_dir/(name+"-source.png")
    shutil.copy2(source,original)
    im=Image.open(original).convert("RGBA")
    cuts=y_cuts or [round(i*im.height/3) for i in range(4)]
    assert cuts[0]==0 and cuts[-1]==im.height and all(a<b for a,b in zip(cuts,cuts[1:]))
    result=Image.new("RGBA",(1536,1536))
    default_x=[round(i*im.width/3) for i in range(4)]
    row_x=[default_x,default_x,last_row_x_cuts or default_x]
    assert all(x[0]==0 and x[-1]==im.width and all(a<b for a,b in zip(x,x[1:])) for x in row_x)
    for row in range(3):
        for col in range(3):
            cell=im.crop((row_x[row][col],cuts[row],row_x[row][col+1],cuts[row+1]))
            box=cell.getchannel("A").point(lambda a:255 if a>64 else 0).getbbox()
            assert box
            pix=cell.resize((round(cell.width*scale),round(cell.height*scale)),Image.Resampling.LANCZOS)
            canvas=Image.new("RGBA",(512,512));offset=((512-pix.width)//2,450-round(box[3]*scale))
            # Opaque sprite art, as opposed to transparent padding, must fit.
            assert offset[0]+round(box[0]*scale)>=0 and offset[0]+round(box[2]*scale)<=512
            assert offset[1]+round(box[1]*scale)>=0 and offset[1]+round(box[3]*scale)<=512
            canvas.alpha_composite(pix,offset);result.alpha_composite(canvas,(512*col,512*row))
    runtime=root/"assets"/(name+".webp")
    result.save(runtime,"WEBP",quality=94,method=4,exact=True)
    master=master_dir/(name+"-master-4k.webp")
    result.resize((4096,4096),Image.Resampling.LANCZOS).save(master,"WEBP",quality=90,method=4,exact=True)
    metadata={"original_size":list(im.size),"runtime_atlas_size":[1536,1536],"runtime_frame_size":[512,512],
              "enlarged_master_size":[4096,4096],"native_4k":False,"row_cuts":cuts,"column_cuts":row_x,"common_scale":scale,
              "frames":["idle","walk0","walk1","walk2","walk3","attack0","attack1","attack2","attack3"],
              "source_sha256":hashlib.sha256(original.read_bytes()).hexdigest(),
              "runtime_sha256":hashlib.sha256(runtime.read_bytes()).hexdigest(),
              "master_sha256":hashlib.sha256(master.read_bytes()).hexdigest(),
              "generator":"Original imagegen transparent sprite atlas; fixed-cell crop, common scale, equal foot baseline; enlarged master not native 4K."}
    (master_dir/(name+"-source.json")).write_text(json.dumps(metadata,indent=2)+"\n")
    print(metadata)
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("source",type=Path);p.add_argument("role",choices=("ranger","arcanist","vanguard","bulwark","dawnkeeper"))
    p.add_argument("--row-cuts",nargs=4,type=int);p.add_argument("--last-row-x-cuts",nargs=4,type=int);p.add_argument("--scale",type=float,default=1.1)
    args=p.parse_args();build(args.source,args.role,args.row_cuts,args.scale,args.last_row_x_cuts)
