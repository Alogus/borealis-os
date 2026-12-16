"""Borealis OS · fondos con logo (segunda exploración, gama Borealis)."""
import math, cairocffi as cairo, cv2
from render import (hx, mix, NIGHT, surface, to_np, soft, paint, glow, stars, polaris,
                    grain, vignette, pill)
import logo

LILY, PEACH, MELON = hx('#B79CFE'), hx('#E99794'), hx('#FE9565')
WHITE = (1, 1, 1, 1)
NIGHT_INK = hx('#171519')
LIGHT_BG = hx('#F6F3FA')

def LH(W, H):            # alto del logo: igual en cualquier formato
    return min(W*9/16, H)*.24

def aurora_viva(c, W, H, dark_center=False):
    c.set_source_rgb(*mix(NIGHT, hx('#6B4FB8'), .10)[:3]); c.paint()
    def d(k):
        glow(k, W*.10, H*.05, W*.60, H*.80, LILY, .95)
        glow(k, W*.95, H*.10, W*.45, H*.62, PEACH, .85)
        glow(k, W*.70, H*1.05, W*.62, H*.60, MELON, .95)
        glow(k, W*.25, H*.95, W*.40, H*.45, hx('#6B4FB8'), .70)
        if dark_center:   # el fondo se aparta un poco detrás del logo (el logo sigue plano)
            glow(k, W*.5, H*.47, LH(W, H)*1.6, LH(W, H)*1.4, NIGHT, .55)
    paint(c, soft(W, H, d, 0.08*H))

def logo_shadow(c, W, H, cx, cy, h):
    def d(k):
        logo.draw(k, cx, cy + h*.05, h, fills=NIGHT, polaris=True, alpha=.75)
    paint(c, soft(W, H, d, h*.10))

# ---------------- logo blanco
def blanco_aurora(c, W, H, U):
    aurora_viva(c, W, H, dark_center=True)
    logo.draw(c, W/2, H*.47, LH(W, H), fills=WHITE)

def blanco_sombra(c, W, H, U):
    aurora_viva(c, W, H)
    h = LH(W, H)
    logo_shadow(c, W, H, W/2, H*.47, h)
    logo.draw(c, W/2, H*.47, h, fills=WHITE)

def blanco_degradado(c, W, H, U):
    g = cairo.LinearGradient(0, 0, W, H)
    g.add_color_stop_rgb(0, *hx('#4B3A86')[:3])
    g.add_color_stop_rgb(.55, *hx('#8A5288')[:3])
    g.add_color_stop_rgb(1, *hx('#C46A62')[:3])
    c.set_source(g); c.paint()
    vignette(c, W, H, .35)
    logo.draw(c, W/2, H*.47, LH(W, H), fills=WHITE)

def blanco_horizonte(c, W, H, U):
    c.set_source_rgb(*mix(NIGHT, hx('#6B4FB8'), .04)[:3]); c.paint()
    stars(c, W, H, U, 3, 1.0, .7)
    R = max(W*.80, H*1.45); cx, top = W*.5, H*.70; cy = top + R
    def atm(k):
        k.set_line_width(H*.09)
        g = cairo.LinearGradient(cx-R*.7, 0, cx+R*.7, 0)
        for t, col, a in [(0, LILY, 0), (.3, LILY, .9), (.5, PEACH, 1), (.7, MELON, .9), (1, MELON, 0)]:
            g.add_color_stop_rgba(t, *col[:3], a)
        k.arc(cx, cy, R, 0, 2*math.pi); k.set_source(g); k.stroke()
        glow(k, cx, top, W*.55, H*.40, PEACH, .35)
    paint(c, soft(W, H, atm, 0.05*H))
    g = cairo.RadialGradient(cx, cy, R*.75, cx, cy, R)
    g.add_color_stop_rgb(0, *NIGHT[:3]); g.add_color_stop_rgb(1, *mix(NIGHT, MELON, .30)[:3])
    c.arc(cx, cy, R, 0, 2*math.pi); c.set_source(g); c.fill()
    g = cairo.LinearGradient(cx-R*.6, 0, cx+R*.6, 0)
    for t, col, a in [(0, LILY, 0), (.35, LILY, .9), (.5, WHITE, .95), (.65, MELON, .9), (1, MELON, 0)]:
        g.add_color_stop_rgba(t, *col[:3], a)
    c.set_line_width(2.4*U); c.arc(cx, cy, R-1.2*U, 0, 2*math.pi); c.set_source(g); c.stroke()
    h = LH(W, H)*.85
    logo.draw(c, W/2, H*.40, h, fills=WHITE)    # sin Polaris aparte: el logo ya la trae

# ---------------- oscuros, logo a color
def oscuro_noche(c, W, H, U):
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgb(0, *hx('#211a2b')[:3]); g.add_color_stop_rgb(1, *hx('#110e15')[:3])
    c.set_source(g); c.paint()
    def d(k):
        glow(k, W*.5, H*.40, W*.45, H*.55, hx('#6B4FB8'), .35)
    paint(c, soft(W, H, d, 0.08*H))
    logo.draw(c, W/2, H*.47, LH(W, H))

def oscuro_horizonte(c, W, H, U):
    c.set_source_rgb(*hx('#141017')[:3]); c.paint()
    h = LH(W, H); base = H*.47 + h/2
    def d(k):
        glow(k, W*.5, base + H*.10, W*.70, H*.38, MELON, .40)
        glow(k, W*.5, base + H*.04, W*.34, H*.16, PEACH, .45)
        glow(k, W*.5, H*.30, W*.40, H*.40, LILY, .12)
        glow(k, W*.5, H*1.05, W*.8, H*.45, hx('#6B4FB8'), .45)
    paint(c, soft(W, H, d, 0.10*H))
    logo.draw(c, W/2, H*.47, h)
    stars(c, W, H, U, 9, .6, .55)

def oscuro_cortinas(c, W, H, U):
    g = cairo.LinearGradient(0, 0, W, H)
    g.add_color_stop_rgb(0, *hx('#120f16')[:3]); g.add_color_stop_rgb(1, *hx('#2a1d3a')[:3])
    c.set_source(g); c.paint()
    # supergráfico «cortinas»: luces en gigante, recortadas por abajo y a la derecha, al 12 %
    big = H*1.25
    logo.draw(c, W*.78, H*.80, big, polaris=False, alpha=.12)
    logo.draw(c, W*.36, H*.47, LH(W, H))

# ---------------- claros
def claro_bg(c, W, H):
    c.set_source_rgb(*LIGHT_BG[:3]); c.paint()
    def d(k):
        glow(k, W*.10, H*.08, W*.55, H*.70, LILY, .38)
        glow(k, W*.95, H*.15, W*.45, H*.60, PEACH, .30)
        glow(k, W*.70, H*1.05, W*.60, H*.55, MELON, .34)
    paint(c, soft(W, H, d, 0.08*H))

def claro_night(c, W, H, U):
    claro_bg(c, W, H)
    logo.draw(c, W/2, H*.47, LH(W, H), fills=NIGHT_INK)

def claro_color(c, W, H, U):
    claro_bg(c, W, H)
    logo.draw(c, W/2, H*.47, LH(W, H), polaris_fill=NIGHT_INK)   # sobre claro, Polaris en Night

def claro_cortinas(c, W, H, U):
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgb(0, *hx('#FBF8F4')[:3]); g.add_color_stop_rgb(1, *hx('#F1EAF6')[:3])
    c.set_source(g); c.paint()
    logo.draw(c, W*.80, H*.82, H*1.25, polaris=False, alpha=.22)
    logo.draw(c, W*.36, H*.47, LH(W, H), fills=NIGHT_INK)

FUNCS = {
    'Blanco-Aurora': blanco_aurora, 'Blanco-Sombra': blanco_sombra,
    'Blanco-Degradado': blanco_degradado, 'Blanco-Horizonte': blanco_horizonte,
    'Oscuro-Noche': oscuro_noche, 'Oscuro-Horizonte': oscuro_horizonte, 'Oscuro-Cortinas': oscuro_cortinas,
    'Claro-Alba': claro_night, 'Claro-Alba-Color': claro_color, 'Claro-Cortinas': claro_cortinas,
}

def render(name, W, H):
    U = min(W/1920, H/1080)
    s, c = surface(W, H)
    FUNCS[name](c, W, H, U)
    img = cv2.cvtColor(to_np(s), cv2.COLOR_BGRA2BGR)
    return grain(img, 2)

if __name__ == '__main__':
    import numpy as np, os
    os.makedirs('prev2', exist_ok=True)
    ims = []
    for n in FUNCS:
        im = render(n, 640, 360); cv2.imwrite(f'prev2/{n}.png', im); ims.append(im)
    while len(ims) % 4: ims.append(np.zeros_like(ims[0]))
    cv2.imwrite('sheet2.png', np.vstack([np.hstack(ims[i:i+4]) for i in range(0, len(ims), 4)]))
