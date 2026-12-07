"""Home page assets, called by build.ps1 (needs Python with segno and fontTools).

    python tools/home-assets.py <docs> <apps.json>

1. A Google Play QR code per app on the shelf (onPlay with a package), as a small
   SVG in the app's own ink: docs/assets/qr/<id>.svg. Made here, offline, so the
   page needs no script and no QR service ever sees a visitor.
2. A cut-down copy of each shelf font (Latin letters and punctuation only), so the
   home page can set every app's name in that app's own type without loading
   whole font families: docs/assets/fonts/home-<file>.ttf. The app pages keep
   the full fonts.
"""
import json, os, sys
import segno
from fontTools import subset

docs, apps_json = sys.argv[1], sys.argv[2]
apps = [a for a in json.load(open(apps_json, encoding='utf-8'))['apps'] if a.get('onPlay')]

qr_dir = os.path.join(docs, 'assets', 'qr')
os.makedirs(qr_dir, exist_ok=True)
for a in apps:
    if not a.get('package'):
        continue
    url = 'https://play.google.com/store/apps/details?id=' + a['package']
    ink = (a.get('tile') or {}).get('ink', '#15181A')
    segno.make(url, error='m').save(os.path.join(qr_dir, a['id'] + '.svg'), kind='svg',
                                    scale=4, border=0, dark=ink, light=None,
                                    xmldecl=False, nl=False, svgclass=None, lineclass=None)

# Shelf font -> its full file in docs/assets/fonts (copied there by build.ps1 first)
FILES = {
    'Bricolage Grotesque': 'bricolage-grotesque-800.ttf',
    'Instrument Sans': 'instrument-sans-600.ttf',
    'Inter': 'inter-600.ttf',
    'Cormorant Garamond': 'cormorant-garamond-italic.ttf',
    'Rubik': 'rubik-600.ttf',
}
fonts_dir = os.path.join(docs, 'assets', 'fonts')
used = {(a.get('tile') or {}).get('font') for a in apps} - {None}
for fam in sorted(used):
    src = FILES.get(fam)
    if not src:
        raise SystemExit(f'No font file known for "{fam}": add it to FILES in tools/home-assets.py')
    opts = subset.Options()
    opts.layout_features = ['kern', 'liga']
    opts.name_IDs = ['*']          # keep the copyright and licence names (OFL)
    opts.notdef_outline = True
    font = subset.load_font(os.path.join(fonts_dir, src), opts)
    s = subset.Subsetter(opts)
    s.populate(unicodes=list(range(0x20, 0x7F)) + list(range(0xA0, 0x100)) +
               [0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2026, 0x2022, 0x2192])
    s.subset(font)
    subset.save_font(font, os.path.join(fonts_dir, 'home-' + src), opts)
print(f'home assets: {sum(1 for a in apps if a.get("package"))} QR codes, {len(used)} shelf fonts')
