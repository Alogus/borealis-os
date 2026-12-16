"""Borealis OS · «Borealis» v2: aurora boreal real (sin trazos definidos).
Lily domina a la izquierda, Peach al centro y Melon a la derecha."""
import math, random
import numpy as np, cv2, cairocffi as cairo
from render import hx, mix, NIGHT, surface, to_np, from_np, soft, paint, glow, polaris, grain, vignette

LILY, PEACH, MELON = hx('#B79CFE'), hx('#E99794'), hx('#FE9565')

def stars(c, W, H, U, seed, density=1.0, top=1.0, boost=1.25):
    rnd = random.Random(seed)
    n = int(140*density*(W*H)/(1920*1080))
    for _ in range(n):
        x, y = rnd.random()*W, (rnd.random()**1.4)*H*top
        r = (0.55 + rnd.random()**3*1.4)*U
        a = min(1, (.20 + rnd.random()**2*.60)*boost)
        c.set_source_rgba(1, 1, 1, a)
        c.arc(x, y, r, 0, 2*math.pi); c.fill()

def noise1d(n, scale, rng):
    v = rng.random(n).astype(np.float32)
    v = cv2.GaussianBlur(v.reshape(1, -1), (0, 0), max(.6, scale))[0]
    return (v - v.min())/(v.max() - v.min() + 1e-6)

def aurora(W, H, seed=7):
    """Capa de aurora (BGR float 0..1) calculada a 1/4 de tamaño."""
    w, h = max(16, W//4), max(16, H//4)
    rng = np.random.default_rng(seed)
    x = np.linspace(0, 1, w, dtype=np.float32)[None, :]
    y = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    asp = W/H/(16/9)            # en pantallas más anchas, la cinta ondula un poco más
    out = np.zeros((h, w, 3), np.float32)
    below = np.ones((h, w), np.float32)
    # colores por zona: izquierda Lily, centro Peach, derecha Melon
    g = lambda m, s: np.exp(-((x - m)/s)**2)
    wl, wc, wr = g(.24, .20), g(.50, .16), g(.77, .20)
    tot = wl + wc + wr + 1e-6
    cols = [np.array(k[2::-1], np.float32) for k in (LILY, PEACH, MELON)]   # BGR
    col = (wl[..., None]*cols[0] + wc[..., None]*cols[1] + wr[..., None]*cols[2])/tot[..., None]
    # varias cortinas que se cruzan; cada una manda en su zona (izquierda, centro, derecha)
    R = max(W*.95, H*1.7); curv = W*W/(2*R*H)   # la aurora sigue la curva del planeta
    curt = [  # centro x, ancho x, borde inferior, ondulación, alto, fuerza, fase, inclinación
        (.24, .20, .745, .035, .58, 1.6, .10, .10),
        (.50, .17, .705, .030, .68, 1.8, .45, -.04),
        (.77, .20, .750, .035, .55, 1.6, .80, -.10),
        (.36, .14, .62, .025, .40, .7, .25, .06),
        (.65, .14, .64, .025, .40, .7, .65, -.06),
    ]
    for k, (mx, sx, yb, amp, hgt, strength, ph, sl) in enumerate(curt):
        low = (yb + .9*curv*(x - .5)**2 + sl*(x - mx) + amp*np.sin(2*np.pi*(1.6*asp*x + ph)) + amp*.5*np.sin(2*np.pi*(3.7*asp*x + ph*3))
               + amp*.2*np.sin(2*np.pi*(8.3*asp*x + ph*5)))
        height = hgt*(.80 + .20*np.sin(2*np.pi*(1.3*x + ph*2)))
        d = (low - y)/height
        up = np.where(d >= 0, (.35*np.exp(-d*1.6) + .65*np.exp(-d*4.5))*np.clip(1 - d*.6, 0, 1), 0)
        edge = np.exp(-((y - low)/.010)**2)*(d < 0)
        fringe = np.exp(-np.clip(y - low, 0, None)/.02)*(d < 0)*.10   # halo suave bajo el borde
        inten = up + edge*1.0 + fringe
        r1 = noise1d(w*3, w*3/420, rng); r2 = noise1d(w*3, w*3/1300, rng)
        xs = ((x + .03*np.clip(d, 0, 2))*w*2 + w*.5).astype(np.int32) % (w*3)
        rays = .10 + .70*r1[xs]**2.0 + .20*r2[xs]
        env = np.exp(-((x - mx)/sx)**2)*(.55 + .45*noise1d(w, w/12, rng)[None, :])
        lay = (inten*rays*env*strength)[..., None]*col
        lay += ((edge + up*.2)*rays*env*strength*.30)[..., None]
        out += lay
    out = cv2.GaussianBlur(out, (0, 0), max(.8, w/900))
    glow_ = cv2.GaussianBlur(out, (0, 0), w/40)
    out = out*1.0 + glow_*.70
    return cv2.resize(out, (W, H), interpolation=cv2.INTER_CUBIC)

def el_fondo_v2(W, H):
    U = min(W/1920, H/1080)
    s, c = surface(W, H)
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgb(0, *hx('#0d0a12')[:3])
    g.add_color_stop_rgb(.6, *hx('#141019')[:3])
    g.add_color_stop_rgb(1, *hx('#110d16')[:3])
    c.set_source(g); c.paint()
    stars(c, W, H, U, 21, 1.3, .9)
    base = to_np(s).astype(np.float32)/255
    a = aurora(W, H)
    # mezcla «pantalla»: la luz suma sin quemar
    rgb = 1 - (1 - base[..., :3])*(1 - np.clip(a, 0, 1))
    base[..., :3] = rgb
    s = from_np((np.clip(base, 0, 1)*255).astype(np.uint8))
    c = cairo.Context(s)
    # planeta
    R = max(W*.95, H*1.7); cx, top = W*.5, H*.765; cy = top + R
    def atm(k):
        k.set_line_width(H*.03)
        g = cairo.LinearGradient(cx - R*.6, 0, cx + R*.6, 0)
        for t, col, al in [(0, LILY, 0), (.32, LILY, .35), (.5, PEACH, .45), (.68, MELON, .35), (1, MELON, 0)]:
            g.add_color_stop_rgba(t, *col[:3], al)
        k.arc(cx, cy, R, 0, 2*math.pi); k.set_source(g); k.stroke()
    paint(c, soft(W, H, atm, .018*H))
    g = cairo.LinearGradient(0, top, 0, H)
    g.add_color_stop_rgb(0, *hx('#1b1522')[:3]); g.add_color_stop_rgb(1, *hx('#0c0a0f')[:3])
    c.arc(cx, cy, R, 0, 2*math.pi); c.set_source(g); c.fill()
    g = cairo.LinearGradient(cx - R*.45, 0, cx + R*.45, 0)
    for t, col, al in [(0, LILY, 0), (.3, LILY, .8), (.5, (1, 1, 1), .9), (.7, MELON, .8), (1, MELON, 0)]:
        g.add_color_stop_rgba(t, *col[:3], al)
    c.set_line_width(2.2*U); c.arc(cx, cy, R - 1.1*U, 0, 2*math.pi); c.set_source(g); c.stroke()
    polaris(c, W*.5 + min(W, H*16/9)*.30, H*.14, U*1.15)
    vignette(c, W, H, .38)
    return grain(cv2.cvtColor(to_np(s), cv2.COLOR_BGRA2BGR), 2)

render = el_fondo_v2

if __name__ == '__main__':
    import sys
    cv2.imwrite(sys.argv[3], render(int(sys.argv[1]), int(sys.argv[2])))
