"""Borealis OS · generador de fondos de pantalla.

Cuatro bases (Aurora, Luces, Estela, Horizonte) x seis mezclas.
Todo se calcula en proporciones de la pantalla, así que funciona en
cualquier resolución y formato (16:9, 16:10, 21:9, 4:3...).
Uso: render(base, mezcla, W, H) -> imagen BGR uint8
"""
import math, random
import numpy as np, cv2, cairocffi as cairo

def hx(h, a=1.0):
    h = h.lstrip('#')
    return (int(h[0:2], 16)/255, int(h[2:4], 16)/255, int(h[4:6], 16)/255, a)

def mix(c1, c2, t):
    return tuple(c1[i]*(1-t)+c2[i]*t for i in range(3)) + (1.0,)

NIGHT = hx('#15111c')

# Cada mezcla: tres luces (a, b, c) en el orden en que se reparten
# y un tono profundo (d) para los bordes oscuros.
MEZCLAS = {
    'Borealis': dict(a='#B79CFE', b='#E99794', c='#FE9565', d='#6B4FB8'),
    'Venus':    dict(a='#FFDE8A', b='#E99794', c='#E0A848', d='#C9686E'),
    'Mars':     dict(a='#FE9565', b='#E99794', c='#C9686E', d='#8E3B3F'),
    'Earth':    dict(a='#7FE3B0', b='#68B2D6', c='#7DB8FF', d='#2F6E8F'),
    'Neptune':  dict(a='#7DB8FF', b='#9AAAFE', c='#B79CFE', d='#3D4FA8'),
    'Moon':     dict(a='#D1DCF3', b='#B2C4E8', c='#A0A8C8', d='#5E6488'),
}
ORDEN = ['Borealis', 'Venus', 'Mars', 'Earth', 'Neptune', 'Moon']
BASES = ['Aurora', 'Luces', 'Estela', 'Horizonte']

def pal(m):
    p = MEZCLAS[m]
    return {k: hx(v) for k, v in p.items()}

def along(p, t):
    """Color en la posición t (0..1) del degradado a → b → c."""
    if t < .5:
        return mix(p['a'], p['b'], t*2)
    return mix(p['b'], p['c'], (t-.5)*2)

# ---------------------------------------------------------------- utilidades
def surface(W, H):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    return s, cairo.Context(s)

def to_np(s):
    s.flush()
    W, H, st = s.get_width(), s.get_height(), s.get_stride()
    return np.ndarray((H, st//4, 4), np.uint8, s.get_data())[:, :W].copy()

def from_np(a):
    a = np.ascontiguousarray(a)
    H, W = a.shape[:2]
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    st = s.get_stride()
    buf = np.ndarray((H, st//4, 4), np.uint8, s.get_data())
    buf[:, :W] = a
    s.mark_dirty()
    return s

def soft(W, H, draw, sigma):
    """Capa suave: se dibuja a 1/4, se desenfoca y se escala."""
    q = 0.25
    w, h = max(2, int(W*q)), max(2, int(H*q))
    s, c = surface(w, h)
    c.scale(w/W, h/H)
    draw(c)
    a = to_np(s)
    k = sigma*q
    a = cv2.GaussianBlur(a, (0, 0), k, k, borderType=cv2.BORDER_REFLECT)
    a = cv2.resize(a, (W, H), interpolation=cv2.INTER_CUBIC)
    return from_np(a)

def paint(ctx, layer, alpha=1.0):
    ctx.set_source_surface(layer, 0, 0)
    ctx.paint_with_alpha(alpha)

def ellipse(c, x, y, rx, ry):
    c.save(); c.translate(x, y); c.scale(rx, ry)
    c.arc(0, 0, 1, 0, 2*math.pi); c.restore()

def glow(c, x, y, rx, ry, col, a):
    """Mancha de luz con caída suave (degradado radial)."""
    c.save(); c.translate(x, y); c.scale(rx, ry)
    g = cairo.RadialGradient(0, 0, 0, 0, 0, 1)
    g.add_color_stop_rgba(0, *col[:3], a)
    g.add_color_stop_rgba(.45, *col[:3], a*.55)
    g.add_color_stop_rgba(1, *col[:3], 0)
    c.set_source(g); c.arc(0, 0, 1, 0, 2*math.pi); c.fill(); c.restore()

def pill(c, x, y, w, h):
    """Píldora: rectángulo con radio completo (x, y = esquina sup. izq.)."""
    r = min(w, h)/2
    c.new_sub_path()
    c.arc(x+w-r, y+r, r, -math.pi/2, 0)
    c.arc(x+w-r, y+h-r, r, 0, math.pi/2)
    c.arc(x+r, y+h-r, r, math.pi/2, math.pi)
    c.arc(x+r, y+r, r, math.pi, 1.5*math.pi)
    c.close_path()

def background(c, W, H, p, tint=.05):
    base = mix(NIGHT, p['d'], tint)
    c.set_source_rgb(*base[:3]); c.paint()

def vignette(c, W, H, a=.45):
    g = cairo.RadialGradient(W/2, H*.45, 0, W/2, H*.45, math.hypot(W, H)*.62)
    g.add_color_stop_rgba(0, 0, 0, 0, 0)
    g.add_color_stop_rgba(.6, 0, 0, 0, 0)
    g.add_color_stop_rgba(1, *NIGHT[:3], a)
    c.set_source(g); c.paint()

def stars(c, W, H, U, seed, density=1.0, top=1.0):
    rnd = random.Random(seed)
    n = int(140*density*(W*H)/(1920*1080))
    for _ in range(n):
        x, y = rnd.random()*W, (rnd.random()**1.4)*H*top
        r = (0.5 + rnd.random()**3*1.3)*U
        a = .18 + rnd.random()**2*.55
        c.set_source_rgba(1, 1, 1, a)
        c.arc(x, y, r, 0, 2*math.pi); c.fill()

def polaris(c, x, y, U):
    glow(c, x, y, 34*U, 34*U, (1, 1, 1), .22)
    c.set_source_rgba(1, 1, 1, 1)
    c.arc(x, y, 5.5*U, 0, 2*math.pi); c.fill()

def grain(img, amp=2, seed=7):
    rng = np.random.default_rng(seed)
    n = rng.integers(-amp, amp+1, img.shape[:2], dtype=np.int16)
    out = img.astype(np.int16) + n[..., None]
    return np.clip(out, 0, 255).astype(np.uint8)

# ---------------------------------------------------------------- bases
def base_aurora(c, W, H, U, p):
    """Difuminados: tres resplandores grandes de la mezcla sobre Night."""
    background(c, W, H, p, .06)
    def d(k):
        glow(k, W*.40, H*.55, W*.75, H*.80, p['d'], .55)   # base de color, sin negro
        glow(k, W*.10, H*.08, W*.55, H*.70, p['a'], .85)
        glow(k, W*.98, H*.02, W*.36, H*.48, p['b'], .70)
        glow(k, W*.80, H*1.02, W*.55, H*.55, p['c'], .90)
        glow(k, W*.46, H*.48, W*.26, H*.24, NIGHT, .35)    # zona tranquila
    paint(c, soft(W, H, d, 0.09*H))
    vignette(c, W, H, .35)

def base_luces(c, W, H, U, p):
    """Píldoras verticales que suben desde el borde de abajo (como las luces del logo)."""
    background(c, W, H, p, .05)
    pw, gap = 120*U, 40*U
    tops = [.36, .12, .42, .22, .50]      # dónde empieza cada luz (fracción del alto)
    ends = [.90, 1.0, .78, .96, .86]      # dónde se desvanece
    n = len(tops)
    total = n*pw + (n-1)*gap
    x0 = W*.70 - total/2
    if x0 + total > W - 60*U:
        x0 = W - 60*U - total
    cols = [along(p, i/(n-1)) for i in range(n)]
    def d(k):  # resplandor detrás de las píldoras
        for i, t in enumerate(tops):
            x = x0 + i*(pw+gap) + pw/2
            glow(k, x, H*(t+.18), pw*2.4, H*.42, cols[i], .55)
        glow(k, W*.15, H*.10, W*.40, H*.50, p['a'], .25)
        glow(k, W*.70, H*1.05, W*.50, H*.30, p['d'], .45)
    paint(c, soft(W, H, d, 0.06*H))
    for i, t in enumerate(tops):
        x = x0 + i*(pw+gap)
        top = H*t
        hh = H*(1-t) + pw
        g = cairo.LinearGradient(0, top, 0, H*ends[i])
        g.add_color_stop_rgba(0, *cols[i][:3], .96)
        g.add_color_stop_rgba(.35, *cols[i][:3], .62)
        g.add_color_stop_rgba(1, *cols[i][:3], 0)
        pill(c, x, top, pw, hh); c.set_source(g); c.fill()
        g2 = cairo.LinearGradient(0, top, 0, top+pw*1.2)
        g2.add_color_stop_rgba(0, 1, 1, 1, .26)
        g2.add_color_stop_rgba(1, 1, 1, 1, 0)
        pill(c, x, top, pw, hh); c.set_source(g2); c.fill()
    alt = [1-t for t in tops]
    # Polaris sobre la luz más alta, ligeramente a la derecha
    k = alt.index(max(alt))
    polaris(c, x0 + k*(pw+gap) + pw*1.15, H*(1-max(alt)) - 70*U, U)
    stars(c, W, H, U, 11, .5, .6)

def base_estela(c, W, H, U, p):
    """Píldoras en diagonal como estelas de luz, con profundidad (unas desenfocadas)."""
    background(c, W, H, p, .05)
    ang = -math.radians(32)
    rnd = random.Random(5)
    # (cx, cy en fracción, largo, grueso, t de color, nitidez 0=lejos 1=cerca)
    items = [
        (.20, .95, 900, 150, .05, 0), (.78, .10, 820, 120, .95, 0),
        (.50, .55, 1100, 86, .50, 0), (.95, .70, 700, 170, .75, 0),
        (.62, .80, 760, 64, .20, 1), (.80, .42, 980, 92, .65, 1),
        (.36, .30, 520, 40, .90, 1), (.12, .52, 420, 30, .35, 1),
    ]
    def draw_item(k, it, alpha):
        cx, cy, L, T, t, _ = it
        col = along(p, t)
        k.save(); k.translate(W*cx, H*cy); k.rotate(ang)
        L, T = L*U, T*U
        g = cairo.LinearGradient(-L/2, 0, L/2, 0)
        g.add_color_stop_rgba(0, *col[:3], 0)
        g.add_color_stop_rgba(.55, *col[:3], alpha*.6)
        g.add_color_stop_rgba(1, *col[:3], alpha)
        pill(k, -L/2, -T/2, L, T); k.set_source(g); k.fill()
        k.restore()
    def far(k):
        for it in items:
            if it[5] == 0: draw_item(k, it, .85)
        glow(k, W*.85, H*.2, W*.45, H*.6, p['c'], .25)
        glow(k, W*.1, H*.9, W*.45, H*.6, p['a'], .25)
    paint(c, soft(W, H, far, 0.035*H))
    def halo(k):
        for it in items:
            if it[5] == 1: draw_item(k, it, .9)
    paint(c, soft(W, H, halo, 0.02*H), .9)
    for it in items:
        if it[5] == 1:
            draw_item(c, it, .95)
    vignette(c, W, H, .3)

def base_horizonte(c, W, H, U, p):
    """Un planeta que asoma por abajo, con su atmósfera de la mezcla. Cielo con estrellas y Polaris."""
    background(c, W, H, p, .04)
    stars(c, W, H, U, 3, 1.0, .75)
    R = max(W*.80, H*1.45)
    cx, top = W*.5, H*.64
    cy = top + R
    def atm(k):
        k.set_line_width(H*.09)
        g = cairo.LinearGradient(cx-R*.7, 0, cx+R*.7, 0)
        g.add_color_stop_rgba(0, *p['a'][:3], .0)
        g.add_color_stop_rgba(.3, *p['a'][:3], .9)
        g.add_color_stop_rgba(.5, *p['b'][:3], 1)
        g.add_color_stop_rgba(.7, *p['c'][:3], .9)
        g.add_color_stop_rgba(1, *p['c'][:3], .0)
        k.arc(cx, cy, R, 0, 2*math.pi); k.set_source(g); k.stroke()
        glow(k, cx, top, W*.55, H*.42, p['b'], .35)
    paint(c, soft(W, H, atm, 0.05*H))
    # cuerpo del planeta
    g = cairo.RadialGradient(cx, cy, R*.75, cx, cy, R)
    g.add_color_stop_rgba(0, *NIGHT[:3], 1)
    g.add_color_stop_rgba(.8, *mix(NIGHT, p['d'], .25)[:3], 1)
    g.add_color_stop_rgba(1, *mix(NIGHT, p['c'], .38)[:3], 1)
    c.arc(cx, cy, R, 0, 2*math.pi); c.set_source(g); c.fill()
    # borde iluminado
    g = cairo.LinearGradient(cx-R*.6, 0, cx+R*.6, 0)
    g.add_color_stop_rgba(0, *p['a'][:3], 0)
    g.add_color_stop_rgba(.35, *p['a'][:3], .9)
    g.add_color_stop_rgba(.5, 1, 1, 1, .95)
    g.add_color_stop_rgba(.65, *p['c'][:3], .9)
    g.add_color_stop_rgba(1, *p['c'][:3], 0)
    c.set_line_width(2.4*U)
    c.arc(cx, cy, R-1.2*U, 0, 2*math.pi); c.set_source(g); c.stroke()
    polaris(c, W*.5 + min(W, H*16/9)*.26, H*.22, U)
    vignette(c, W, H, .3)

FUNCS = dict(Aurora=base_aurora, Luces=base_luces, Estela=base_estela, Horizonte=base_horizonte)

def render(base, mezcla, W, H):
    U = min(W/1920, H/1080)
    s, c = surface(W, H)
    FUNCS[base](c, W, H, U, pal(mezcla))
    img = cv2.cvtColor(to_np(s), cv2.COLOR_BGRA2BGR)
    return grain(img, 2)

if __name__ == '__main__':
    import sys, os
    W, H = int(sys.argv[1]), int(sys.argv[2])
    out = sys.argv[3]; os.makedirs(out, exist_ok=True)
    bases = sys.argv[4].split(',') if len(sys.argv) > 4 else BASES
    mezclas = sys.argv[5].split(',') if len(sys.argv) > 5 else ORDEN
    for b in bases:
        for m in mezclas:
            cv2.imwrite(f'{out}/{b}-{m}.png', render(b, m, W, H))
