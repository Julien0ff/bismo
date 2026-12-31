# Écrit nom.json : le mot « Bismo » en tracé, pour que le logo ne dépende d'aucune police installée. Demande fonttools et brotli.
# Écrit aussi les polices allégées de la charte (latin seulement).
import json, os
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
ici = os.path.dirname(os.path.abspath(__file__)); pol = os.path.join(ici, '../theme/polices/')
f = TTFont(pol + 'BismoSans-Bold.ttf'); gs = f.getGlyphSet(); cm = f.getBestCmap(); u = f['head'].unitsPerEm
cap = f['OS/2'].sCapHeight / u; e = 53 / cap / u   # capitales hautes de 53 pour un cristal de 100
pen = SVGPathPen(gs, ntos=lambda v: ('%.2f' % v).rstrip('0').rstrip('.')); bp = BoundsPen(gs); x = 0
for c in 'Bismo':
    n = cm[ord(c)]; t = (e, 0, 0, -e, x, 0); gs[n].draw(TransformPen(pen, t)); gs[n].draw(TransformPen(bp, t)); x += gs[n].width * e - .02 * 53 / cap
json.dump({'d': pen.getCommands(), 'bornes': [round(v, 2) for v in bp.bounds], 'capitale': 53}, open(os.path.join(ici, 'nom.json'), 'w'))
print('nom', bp.bounds)
for g in ('Medium', 'Bold'):
    o = subset.Options(); o.flavor = 'woff2'; o.layout_features = ['*']; ft = subset.load_font(pol + f'BismoSans-{g}.ttf', o); s = subset.Subsetter(o)
    s.populate(unicodes=[*range(0x20, 0x180), 0x2019, 0x2018, 0x201c, 0x201d, 0x2026, 0x20ac, 0x2013, 0x202f, 0x2212]); s.subset(ft); subset.save_font(ft, os.path.join(ici, f'polices/BismoSans-{g}.woff2'), o)
