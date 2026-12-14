import sys
from PIL import Image
def conv(b,out,scale=2):
    im=Image.new('L',(280,192))
    px=im.load()
    for y in range(192):
        a=(y&7)*0x400+((y>>3)&7)*0x80+(y>>6)*0x28
        for x in range(40):
            v=b[a+x]
            for k in range(7): px[x*7+k,y]=255 if v>>k&1 else 0
    im.resize((280*scale,192*scale),Image.NEAREST).save(out)
if __name__=='__main__': conv(open(sys.argv[1],'rb').read(),sys.argv[2])
