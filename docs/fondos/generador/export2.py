import os, json, cv2
from render2 import render, FUNCS
SIZES=[(3840,2160),(3440,1440),(2560,1600),(2560,1440),(1920,1200),(1920,1080),(1366,768)]
root='paquete2/borealis-fondos-logo'
os.makedirs('prev2_1080',exist_ok=True)
for n in FUNCS:
    d=f'{root}/{n}'; os.makedirs(f'{d}/contents/images',exist_ok=True)
    for W,H in SIZES:
        cv2.imwrite(f'{d}/contents/images/{W}x{H}.jpg', render(n,W,H), [cv2.IMWRITE_JPEG_QUALITY,94])
    cv2.imwrite(f'{d}/contents/screenshot.png', render(n,640,360))
    json.dump({"KPlugin":{"Id":f"Borealis-{n}","Name":n.replace('-',' · ',1).replace('-',' '),"Authors":[{"Name":"Borealis"}],"License":"CC-BY-SA-4.0"}},open(f'{d}/metadata.json','w'),ensure_ascii=False,indent=2)
    cv2.imwrite(f'prev2_1080/{n}.jpg', render(n,1920,1080), [cv2.IMWRITE_JPEG_QUALITY,90])
