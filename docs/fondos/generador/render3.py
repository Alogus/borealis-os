"""Borealis OS · EL fondo (key visual): las tres luces se vuelven una aurora real sobre el horizonte de un planeta."""
import math, random
import numpy as np, cv2, cairocffi as cairo
from render import hx, mix, NIGHT, surface, to_np, from_np, soft, paint, glow, stars, polaris, grain, vignette
import logo

LILY, PEACH, MELON = hx('#B79CFE'), hx('#E99794'), hx('#FE9565')
PATHS = (logo.LILY, logo.PEACH, logo.MELON)
COLS = (LILY, PEACH, MELON)

def place(c, W, H):
    """Transforma la cuadrícula del logo a la pantalla: las luces en gigante, apoyadas en el horizonte."""
    x0, y0, bw, bh = logo.BOX
    s = H*.92/bh
    base = H*.84                       # dónde «nace» la aurora (detrás del planeta)
    c.translate(W*.5 - (x0 + bw/2)*s, base - 108*s)
    c.scale(s, s)

def curtains(c, W, H, alpha_bottom, alpha_top, whiten=.0):
    for d, col in zip(PATHS, COLS):
        c.save(); place(c, W, H)
        g = cairo.LinearGradient(0, 108, 0, 14)
        g.add_color_stop_rgba(0, *mix(col, (1, 1, 1), whiten)[:3], alpha_bottom)
        g.add_color_stop_rgba(.22, *col[:3], alpha_bottom*.85)
        g.add_color_stop_rgba(.55, *col[:3], alpha_bottom*.42)
        g.add_color_stop_rgba(.85, *col[:3], alpha_bottom*.12 + alpha_top*.5)
        g.add_color_stop_rgba(1, *col[:3], alpha_top)
        logo._path(c, d); c.set_source(g); c.fill()
        c.restore()

def rays(W, H, seed=4):
    """Textura de rayos verticales de la aurora (se calcula a 1/4 y se escala)."""
    rng = np.random.default_rng(seed)
    w, h = max(8, W//4), max(8, H//4)
    x = rng.random(w).astype(np.float32)
    x = cv2.GaussianBlur(x.reshape(1, -1), (0, 0), max(1, w/260))[0]
    x = (x - x.min())/(x.max() - x.min() + 1e-6)
    fine = rng.random(w).astype(np.float32)
    fine = cv2.GaussianBlur(fine.reshape(1, -1), (0, 0), max(.8, w/900))[0]
    fine = (fine - fine.min())/(fine.max() - fine.min() + 1e-6)
    r = .50 + .38*x + .12*fine
    img = np.tile(r, (h, 1))
    # los rayos se suavizan hacia arriba
    t = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    img = img*(.45 + .55*t) + (1 - (.45 + .55*t))*.8
    return cv2.resize(img, (W, H), interpolation=cv2.INTER_CUBIC)

def modulate(layer, m):
    a = to_np(layer).astype(np.float32)
    a *= m[..., None]
    return from_np(np.clip(a, 0, 255).astype(np.uint8))

def el_fondo(c, W, H, U):
    # cielo
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgb(0, *hx('#0e0b13')[:3])
    g.add_color_stop_rgb(.7, *hx('#17121f')[:3])
    g.add_color_stop_rgb(1, *hx('#221a2e')[:3])
    c.set_source(g); c.paint()
    stars(c, W, H, U, 21, 1.3, .9)
    def haze(k):   # velo alto de aurora, muy tenue, para que el cielo no quede vacío
        glow(k, W*.22, H*.45, W*.38, H*.42, LILY, .16)
        glow(k, W*.80, H*.50, W*.36, H*.40, MELON, .13)
        glow(k, W*.50, H*.30, W*.30, H*.35, PEACH, .10)
    paint(c, soft(W, H, haze, .10*H))
    # aurora: resplandor ancho, cuerpo con rayos y un núcleo más nítido abajo
    m = rays(W, H)
    paint(c, soft(W, H, lambda k: curtains(k, W, H, .75, .10), .075*H), .85)
    body = soft(W, H, lambda k: curtains(k, W, H, .95, .0, .15), .022*H)
    paint(c, modulate(body, m), 1.0)
    core = soft(W, H, lambda k: curtains(k, W, H, .70, .0, .45), .006*H)
    cm = np.clip(m*1.1, 0, 1)*np.clip((np.linspace(0, 1, H, dtype=np.float32)[:, None] - .45)/.35, 0, 1)
    paint(c, modulate(core, cm), .6)
    # planeta: tapa la base de las luces
    R = max(W*.95, H*1.7); cx, top = W*.5, H*.79; cy = top + R
    def atm(k):
        k.set_line_width(H*.05)
        g = cairo.LinearGradient(cx - R*.6, 0, cx + R*.6, 0)
        for t, col, a in [(0, LILY, 0), (.32, LILY, .7), (.5, PEACH, .9), (.68, MELON, .7), (1, MELON, 0)]:
            g.add_color_stop_rgba(t, *col[:3], a)
        k.arc(cx, cy, R, 0, 2*math.pi); k.set_source(g); k.stroke()
    paint(c, soft(W, H, atm, .03*H))
    g = cairo.LinearGradient(0, top, 0, H)
    g.add_color_stop_rgb(0, *hx('#1b1522')[:3]); g.add_color_stop_rgb(1, *hx('#0c0a0f')[:3])
    c.arc(cx, cy, R, 0, 2*math.pi); c.set_source(g); c.fill()
    # reflejo de la aurora en el borde del planeta
    g = cairo.LinearGradient(cx - R*.45, 0, cx + R*.45, 0)
    for t, col, a in [(0, LILY, 0), (.3, LILY, .85), (.5, (1, 1, 1), .95), (.7, MELON, .85), (1, MELON, 0)]:
        g.add_color_stop_rgba(t, *col[:3], a)
    c.set_line_width(2.2*U); c.arc(cx, cy, R - 1.1*U, 0, 2*math.pi); c.set_source(g); c.stroke()
    def refl(k):
        glow(k, cx, top + H*.03, W*.30, H*.05, PEACH, .35)
    paint(c, soft(W, H, refl, .02*H))
    polaris(c, W*.5 + min(W, H*16/9)*.30, H*.16, U*1.15)
    vignette(c, W, H, .40)

def render(W, H):
    U = min(W/1920, H/1080)
    s, c = surface(W, H)
    el_fondo(c, W, H, U)
    return grain(cv2.cvtColor(to_np(s), cv2.COLOR_BGRA2BGR), 2)

if __name__ == '__main__':
    import sys
    W, H = int(sys.argv[1]), int(sys.argv[2])
    cv2.imwrite(sys.argv[3], render(W, H))
