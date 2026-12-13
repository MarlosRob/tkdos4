import sys
from PIL import Image
h=open('hgr1.bin','rb').read()
im=Image.new('L',(280,192),0); px=im.load()
for y in range(192):
    base=(y&7)*0x400+((y>>3)&7)*0x80+(y>>6)*0x28
    for x in range(40):
        b=h[base+x]
        for k in range(7):
            if b>>k&1: px[x*7+k,y]=255
im.resize((840,576),Image.NEAREST).save(sys.argv[1])
