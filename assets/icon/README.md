# App icon

The launcher icon is a yellow map pin with the cedi sign (₵) in its head, standing on a small ring, on a black background. It means "money collected on the spot". Ben picked it on 15 December 2026: symbol 3 (pin with ₵), version C (pin on the spot), black background.

## Files

| File | What it is |
|---|---|
| `assets/icon/app_icon.svg` | Source artwork on the 108×108 adaptive-icon canvas. The launcher shows only the middle 72×72 (18 to 90). |
| `assets/icon/app_icon_512.png` | 512 px store icon (Google Play listing). It is a full square; Play rounds the corners itself. |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | Adaptive icon for Android 8 and later: black background, yellow foreground and a monochrome layer. |
| `android/app/src/main/res/drawable/ic_launcher_foreground.xml` | The yellow pin as a vector. |
| `android/app/src/main/res/drawable/ic_launcher_monochrome.xml` | The same shape in one colour. When themed icons are on (Android 13+), Android tints it to match the wallpaper. |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | Round PNGs for launchers that don't use the adaptive icon. |
| `android/app/src/main/res/drawable/splash_mark.xml` | The round icon on the splash screen before Android 12. Android 12 and later draw the launcher icon themselves, on the colour set in `values-v31` and `values-night-v31`. |
| `android/app/src/main/res/values/colors.xml` | The icon background (#111111) and the splash colours (#FFFFFF light, #121212 dark). |

The symbol stays within 29 units of the centre, inside Android's 33-unit safe circle, so no launcher shape crops it.

## Changing the icon

The shape is defined in `tool/icon/build_icon.py`. It builds the pin, the ₵ and the ring, and merges them into one filled outline. It needs Python 3 and `pip install shapely`.

1. Edit the measurements in `build_icon.py`, then run `python3 tool/icon/build_icon.py` from the repo root. This rewrites the three vector drawables, `app_icon.svg` and `tool/icon/glyph.d`.
2. Run `python3 tool/icon/render_pngs.py` to redraw the PNGs. It needs `pip install playwright pillow` and `playwright install chromium`.
