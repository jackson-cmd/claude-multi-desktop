"""Render the README demo from demo.html.

demo.html draws every frame from a time value, so the GIF is rebuilt the same way each time, with no screen
recording. Edit the text or timing in demo.html, then:

    python3 demo/render.py stills 4 8 12.4 16   # a few frames in demo/out/stills, to check the layout
    python3 demo/render.py                       # site/assets/demo.gif, and demo/out/demo.mp4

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
GIF = HERE.parent / "site" / "assets" / "demo.gif"
FPS = 30
SCALE = 1.5  # frames are 1920x1080


def open_page(p):
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": 1280, "height": 720}, device_scale_factor=SCALE)
    page.goto((HERE / "demo.html").as_uri())
    page.wait_for_function("typeof window.setTime === 'function'")
    page.evaluate("document.fonts.ready")
    return browser, page


def shoot(page, t, path):
    page.evaluate(f"window.setTime({t})")
    page.screenshot(path=str(path), clip={"x": 0, "y": 0, "width": 1280, "height": 720})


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
    with tempfile.TemporaryDirectory() as tmp:
        frames = pathlib.Path(tmp)
        with sync_playwright() as p:
            browser, page = open_page(p)
            n = int(page.evaluate("window.DURATION") * FPS)
            for i in range(n):
                shoot(page, i / FPS, frames / f"f{i:04d}.png")
            browser.close()
        src = ["-framerate", str(FPS), "-i", str(frames / "f%04d.png")]
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *src, "-c:v", "libx264", "-pix_fmt", "yuv420p",
                        "-crf", "18", "-preset", "slow", "-movflags", "+faststart", str(OUT / "demo.mp4")], check=True)
        vf = ("fps=15,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];"
              "[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *src, "-vf", vf, "-loop", "0", str(GIF)], check=True)
    for f in (GIF, OUT / "demo.mp4"):
        print(f.relative_to(HERE.parent), round(f.stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "stills":
        stills(sys.argv[2:])
    else:
        video()
