"""Render the README demo from demo.html.

demo.html draws every frame from a time value, so the demo is rebuilt the same way each time, with no screen
recording. Its scenes are timed in scene seconds; played back, it stops on each step long enough to read it (HOLDS in
demo.html), so the video runs about 75 seconds. Its stage is 860 px wide, the width the README and the website show it at, and each frame is taken at
twice that resolution so the text stays sharp on Retina screens. Edit the text or timing in demo.html, then:

    python3 demo/render.py stills 4 8 10 12 13.3 15.2 18.6 20.6 24.5 28.3 31.1 32.3   # scene seconds, in demo/out/stills
    python3 demo/render.py                       # site/assets/demo.gif (README), demo.mp4 and demo-poster.png (website)
    python3 demo/render.py shots                 # the pictures in the manual, site/assets/manual/*.png
    python3 demo/render.py card                  # the share card, site/assets/social.png, from .github/social-card.html

Needs Python with Playwright (pip install playwright, then: playwright install chromium) and ffmpeg.
The README loads the GIF from the website, so a new GIF shows there once the change is on main.
"""
import pathlib
import subprocess
import sys
import tempfile

from playwright.sync_api import sync_playwright

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "out"
ASSETS = HERE.parent / "site" / "assets"
GIF, MP4, POSTER = ASSETS / "demo.gif", ASSETS / "demo.mp4", ASSETS / "demo-poster.png"
W, H = 860, 520
FPS = 30
SCALE = 2  # frames are 1720x1040
GIF_SCALE, GIF_FPS = 1.5, 7  # the GIF is drawn at 1290x780, 7 frames a second, to stay under 3 MB
POSTER_AT = 15.2  # scene seconds: the reply has come back and the Personal session takes over
MANUAL = ASSETS / "manual"
# The manual's pictures: file name, scene second, the parts of the stage it shows (captions hidden).
SHOTS = [
    ("add-account-terminal", 2.6, ["term"]),
    ("two-windows", 8.0, ["w1", "w2", "shared"]),
    ("copy-session-name", 10.1, ["item", "menu", "submenu"]),
    ("paste-request", 12.45, ["w2"]),
    ("take-over", 16.1, ["w1", "w2"]),
    ("keep-separate", 18.6, ["sepset"]),
    ("separate-accounts", 20.6, ["w1", "w2", "own", "rest"]),
    ("menu-usage", 23.4, ["item", "menu"]),
    ("usage-limits", 28.3, ["set"]),
    ("limit-reached", 30.45, ["alert"]),
    ("resume-sessions", 32.25, ["item", "menu"]),
]


def open_page(p, scale=SCALE):
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": W, "height": H}, device_scale_factor=scale)
    page.goto((HERE / "demo.html").as_uri())
    page.wait_for_function("typeof window.setTime === 'function'")
    page.evaluate("document.fonts.ready")
    return browser, page


def shoot(page, t, path, scene=False):
    page.evaluate(f"window.{'setScene' if scene else 'setTime'}({t})")
    page.screenshot(path=str(path), clip={"x": 0, "y": 0, "width": W, "height": H})


def stills(times):
    d = OUT / "stills"
    d.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser, page = open_page(p)
        for t in times:
            shoot(page, float(t), d / f"t{float(t):05.2f}.png", scene=True)
        browser.close()
    print(d)


def shots(pad=14):
    MANUAL.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser, page = open_page(p)
        page.add_style_tag(content=".cap { display: none !important; }")
        for name, t, parts in SHOTS:
            # Lay the whole stage out first: the menus are placed from where the other parts are.
            page.evaluate("document.querySelectorAll('#stage > .abs').forEach(el => { el.style.display = ''; })")
            page.evaluate(f"window.setScene({t})")
            keep = parts + ["cursor"] + (["menubar"] if "item" in parts else [])
            page.evaluate("keep => document.querySelectorAll('#stage > .abs').forEach(el => {"
                          " el.style.display = keep.includes(el.id) ? '' : 'none'; })", keep)
            boxes = [page.evaluate(f"(() => {{ const r = document.getElementById('{i}').getBoundingClientRect();"
                                   f" return [r.left, r.top, r.right, r.bottom]; }})()") for i in parts]
            x0 = max(0, min(b[0] for b in boxes) - pad); y0 = max(0, min(b[1] for b in boxes) - pad)
            x1 = min(W, max(b[2] for b in boxes) + pad); y1 = min(H, max(b[3] for b in boxes) + pad)
            out = MANUAL / f"{name}.png"
            page.screenshot(path=str(out), clip={"x": x0, "y": y0, "width": x1 - x0, "height": y1 - y0})
            print(out.relative_to(HERE.parent), round(x1 - x0), "x", round(y1 - y0))
        browser.close()


def card():
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={"width": 1280, "height": 640}, device_scale_factor=2)
        page.goto((HERE.parent / ".github" / "social-card.html").as_uri())
        page.screenshot(path=str(ASSETS / "social.png"))
        browser.close()
    print("site/assets/social.png 2560 x 1280")


def video():
    OUT.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as gtmp:
        frames, gframes = pathlib.Path(tmp), pathlib.Path(gtmp)
        with sync_playwright() as p:
            browser, page = open_page(p)
            n = int(page.evaluate("window.DURATION") * FPS)
            for i in range(n):
                shoot(page, i / FPS, frames / f"f{i:04d}.png")
            shoot(page, POSTER_AT, POSTER, scene=True)
            browser.close()
            # The GIF gets frames of its own, drawn at its size: scaling the large frames down blends the colours
            # of text edges, which makes every frame differ and the GIF twice as large.
            # While the demo holds still, one frame is shown for the whole pause instead of the same frame many times.
            browser, page = open_page(p, GIF_SCALE)
            shown, last = [], None
            for i in range(int(page.evaluate("window.DURATION") * GIF_FPS)):
                t = page.evaluate(f"window.sceneTime({i / GIF_FPS})")
                if t == last:
                    shown[-1][1] += 1 / GIF_FPS
                    continue
                f = gframes / f"f{i:04d}.png"
                shoot(page, i / GIF_FPS, f)
                shown.append([f, 1 / GIF_FPS])
                last = t
            browser.close()
            listing = gframes / "frames.txt"
            listing.write_text("".join(f"file '{f.name}'\nduration {d:.3f}\n" for f, d in shown)
                               + f"file '{shown[-1][0].name}'\n")
        src = ["-framerate", str(FPS), "-i", str(frames / "f%04d.png")]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *src, "-c:v", "libx264", "-pix_fmt", "yuv420p",
                        "-crf", "23", "-preset", "slow", "-movflags", "+faststart", str(MP4)], check=True)
        # Flat interface colours: no dithering, which would put grain on the text.
        vf = ("split[a][b];[a]palettegen=max_colors=144:stats_mode=full[p];"
              "[b][p]paletteuse=dither=none:diff_mode=rectangle")
        gsrc = ["-f", "concat", "-safe", "0", "-i", str(listing)]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *gsrc, "-vf", vf, "-fps_mode", "vfr", "-loop", "0",
                        str(GIF)], check=True)
    for f in (GIF, MP4, POSTER):
        print(f.relative_to(HERE.parent), round(f.stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "stills":
        stills(sys.argv[2:])
    elif len(sys.argv) > 1 and sys.argv[1] == "shots":
        shots()
    elif len(sys.argv) > 1 and sys.argv[1] == "card":
        card()
    else:
        video()
