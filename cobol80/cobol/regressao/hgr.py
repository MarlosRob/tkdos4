from PIL import Image
def img(b,scale=3):
    im=Image.new('RGB',(280,192))
    px=im.load()
    for y in range(192):
        a=(y%8)*0x400+((y//8)%8)*0x80+(y//64)*0x28
        for xb in range(40):
            v=b[a+xb]
            for bit in range(7):
                if v>>bit&1: px[xb*7+bit,y]=(235,235,235)
    return im.resize((280*scale,192*scale),Image.NEAREST)
