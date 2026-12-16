import os, json, cv2
from render import render, BASES, ORDEN
SIZES=[(3840,2160),(3440,1440),(2560,1600),(2560,1440),(1920,1200),(1920,1080),(1366,768)]
root='paquete/borealis-fondos'
for b in BASES:
    for m in ORDEN:
        d=f'{root}/{b}-{m}'; os.makedirs(f'{d}/contents/images',exist_ok=True)
        for W,H in SIZES:
            cv2.imwrite(f'{d}/contents/images/{W}x{H}.jpg', render(b,m,W,H), [cv2.IMWRITE_JPEG_QUALITY,94])
        cv2.imwrite(f'{d}/contents/screenshot.png', render(b,m,640,360))
        json.dump({"KPlugin":{"Id":f"Borealis-{b}-{m}","Name":f"{b} · {m}","Authors":[{"Name":"Borealis"}],"License":"CC-BY-SA-4.0"}},
                  open(f'{d}/metadata.json','w'),ensure_ascii=False,indent=2)
        os.makedirs('prev1080',exist_ok=True)
        cv2.imwrite(f'prev1080/{b}-{m}.jpg', render(b,m,1920,1080), [cv2.IMWRITE_JPEG_QUALITY,90])
