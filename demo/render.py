"""Render the README demo from demo.html.

demo.html draws every frame from a time value, so the demo is rebuilt the same way each time, with no screen
recording. Its stage is 860 px wide, the width the README and the website show it at, and each frame is taken at
twice that resolution so the text stays sharp on Retina screens. Edit the text or timing in demo.html, then:

    python3 demo/render.py stills 4 8 10 12 13.3 15.2 19.5 23.3 26.1 27.3   # a few frames in demo/out/stills, to check the layout
    python3 demo/render.py                       # site/assets/demo.gif (README), demo.mp4 and demo-poster.png (website)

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
GIF_SCALE, GIF_FPS = 1.5, 10  # the GIF is drawn at 1290x780, 10 frames a second, to stay under 3 MB
POSTER_AT = 15.2  # seconds: the reply has come back and the Personal session takes over


def open_page(p, scale=SCALE):
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": W, "height": H}, device_scale_factor=scale)
    page.goto((HERE / "demo.html").as_uri())
    page.wait_for_function("typeof window.setTime === 'function'")
    page.evaluate("document.fonts.ready")
    return browser, page


def shoot(page, t, path):
    page.evaluate(f"window.setTime({t})")
    page.screenshot(path=str(path), clip={"x": 0, "y": 0, "width": W, "height": H})


def stills(times):
    d = OUT / "stills"
    d.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser, page = open_page(p)
        for t in times:
            shoot(page, float(t), d / f"t{float(t):05.2f}.png")
        browser.close()
    print(d)


def video():
    OUT.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as gtmp:
        frames, gframes = pathlib.Path(tmp), pathlib.Path(gtmp)
        with sync_playwright() as p:
            browser, page = open_page(p)
            n = int(page.evaluate("window.DURATION") * FPS)
            for i in range(n):
                shoot(page, i / FPS, frames / f"f{i:04d}.png")
            shoot(page, POSTER_AT, POSTER)
            browser.close()
            # The GIF gets frames of its own, drawn at its size: scaling the large frames down blends the colours
            # of text edges, which makes every frame differ and the GIF twice as large.
            browser, page = open_page(p, GIF_SCALE)
            for i in range(int(page.evaluate("window.DURATION") * GIF_FPS)):
                shoot(page, i / GIF_FPS, gframes / f"f{i:04d}.png")
            browser.close()
        src = ["-framerate", str(FPS), "-i", str(frames / "f%04d.png")]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *src, "-c:v", "libx264", "-pix_fmt", "yuv420p",
                        "-crf", "20", "-preset", "slow", "-movflags", "+faststart", str(MP4)], check=True)
        # Flat interface colours: no dithering, which would put grain on the text.
        vf = ("split[a][b];[a]palettegen=max_colors=256:stats_mode=full[p];"
              "[b][p]paletteuse=dither=none:diff_mode=rectangle")
        gsrc = ["-framerate", str(GIF_FPS), "-i", str(gframes / "f%04d.png")]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *gsrc, "-vf", vf, "-loop", "0", str(GIF)], check=True)
    for f in (GIF, MP4, POSTER):
        print(f.relative_to(HERE.parent), round(f.stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "stills":
        stills(sys.argv[2:])
    else:
        video()
