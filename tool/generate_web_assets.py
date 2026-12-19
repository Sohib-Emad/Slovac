# توليد صورة معاينة المشاركة وأيقونات Slovac بهوية المشروع
from PIL import Image, ImageDraw, ImageFont

BLACK=(21,21,21); LIME=(217,242,79); LAV=(185,176,242); WHITE=(255,255,255)
FONT="Cairo.ttf"  # خط Cairo المتغير من Google Fonts، حطه جنب السكربت قبل التشغيل
def font(size, name=b"ExtraBold"):
    f=ImageFont.truetype(FONT, size)
    f.set_variation_by_name(name)
    return f

def logo_square(size):
    img=Image.new("RGBA",(size,size),(0,0,0,0))
    d=ImageDraw.Draw(img)
    d.rounded_rectangle([0,0,size-1,size-1], radius=int(size*0.28), fill=LIME)
    d.text((size/2,size/2),"S",font=font(int(size*0.6),b"Black"),fill=BLACK,anchor="mm")
    return img

W,H=1200,630
img=Image.new("RGB",(W,H),BLACK)
d=ImageDraw.Draw(img)
d.ellipse([W-260,-190,W+190,260], fill=LAV)
d.ellipse([-190,H-120,90,H+160], fill=LIME)
logo=logo_square(190)
img.paste(logo,(90,110),logo)
d.text((320,140),"Slovac",font=font(118,b"Black"),fill=WHITE)
d.text((326,282),"ICPC TRAINING",font=font(38,b"Bold"),fill=LIME)
arabic="منصة تدريب ICPC بالشرح البصري وسباقات الشبح"
f=font(50,b"ExtraBold")
bbox=d.textbbox((0,0),arabic,font=f,direction="rtl",language="ar")
tw=bbox[2]-bbox[0]
d.text((W-90-tw-bbox[0],425),arabic,font=f,fill=WHITE,direction="rtl",language="ar")
img.save("web/og-image.png")

base="web"
def icon(size, maskable=False):
    img=Image.new("RGB",(size,size),BLACK)
    s=int(size*(0.62 if maskable else 0.78))
    logo=logo_square(s)
    img.paste(logo,((size-s)//2,(size-s)//2),logo)
    return img
icon(192).save(f"{base}/icons/Icon-192.png")
icon(512).save(f"{base}/icons/Icon-512.png")
icon(192,True).save(f"{base}/icons/Icon-maskable-192.png")
icon(512,True).save(f"{base}/icons/Icon-maskable-512.png")
icon(64).save(f"{base}/favicon.png")
print("done")
