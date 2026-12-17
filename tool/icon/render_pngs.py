"""Renders the legacy launcher PNGs and the 512 px store icon from the glyph outline."""
import os
from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

D = open(os.path.join(ROOT, "tool/icon/glyph.d")).read()
RES = os.path.join(ROOT, "android/app/src/main/res")
STORE = os.path.join(ROOT, "assets/icon/app_icon_512.png")
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}


def svg(size, round_icon):
    bg = ('<circle cx="54" cy="54" r="36" fill="#111111"/>' if round_icon
          else '<rect x="18" y="18" width="72" height="72" fill="#111111"/>')
    return (f'<html><body style="margin:0;background:transparent">'
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="18 18 72 72" width="{size}" height="{size}" '
            f'style="display:block">{bg}<path fill="#FFCC00" fill-rule="evenodd" d="{D}"/></svg></body></html>')


with sync_playwright() as pw:
    b = pw.chromium.launch()
    p = b.new_page(viewport={"width": 600, "height": 600}, device_scale_factor=1)
    for folder, size in LEGACY.items():
        p.set_content(svg(size, True))
        p.locator("svg").screenshot(path=f"{RES}/mipmap-{folder}/ic_launcher.png", omit_background=True)
    p.set_content(svg(512, False))
    p.locator("svg").screenshot(path=STORE)
    b.close()

# Google Play wants a 32-bit PNG (with an alpha channel).
Image.open(STORE).convert("RGBA").save(STORE)
