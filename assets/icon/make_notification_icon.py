import sys
from PIL import Image, ImageDraw

# Logo geometry in the inner group's coordinates (assets/icon/logo.svg).
S = 1000  # working size
x0, y0, x1, y1 = 39, 32, 115, 118  # bubble with its tail
pad = 0.06
span = max(x1 - x0, y1 - y0) / (1 - 2 * pad)
cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
def p(x, y):
    return ((x - cx) / span * S + S / 2, (y - cy) / span * S + S / 2)
k = S / span

img = Image.new('L', (S, S), 0)
d = ImageDraw.Draw(img)
r = 38 * k
c = p(77, 70)
d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=255)

# The S, cut out: path (with its own transform) stroked 10.5*1.15 wide.
def sp(x, y):
    return p(-9.25 + 1.15 * x, -17.4 + 1.15 * y)
segs = [((102, 48), (98, 32), (50, 30), (50, 56)),
        ((50, 56), (50, 78), (100, 70), (100, 96)),
        ((100, 96), (100, 122), (52, 122), (48, 104))]
w = 10.5 * 1.15 * k
for a, b, c2, e in segs:
    for i in range(401):
        t = i / 400
        x = (1-t)**3*a[0] + 3*(1-t)**2*t*b[0] + 3*(1-t)*t**2*c2[0] + t**3*e[0]
        y = (1-t)**3*a[1] + 3*(1-t)**2*t*b[1] + 3*(1-t)*t**2*c2[1] + t**3*e[1]
        q = sp(x, y)
        d.ellipse([q[0] - w/2, q[1] - w/2, q[0] + w/2, q[1] + w/2], fill=0)

# The tail is drawn over the S, as in the logo.
d.polygon([p(53, 97), p(42, 118), p(68, 105)], fill=255)

out = sys.argv[1]
for name, size in [('mdpi', 24), ('hdpi', 36), ('xhdpi', 48), ('xxhdpi', 72), ('xxxhdpi', 96)]:
    alpha = img.resize((size, size), Image.LANCZOS)
    icon = Image.new('RGBA', (size, size), (255, 255, 255, 0))
    icon.putalpha(alpha)
    import os
    os.makedirs(f'{out}/drawable-{name}', exist_ok=True)
    icon.save(f'{out}/drawable-{name}/ic_notification.png')
preview = Image.new('RGB', (S, S), (10, 186, 181))
preview.paste((255, 255, 255), mask=img)
preview.resize((240, 240), Image.LANCZOS).save('preview.png')
