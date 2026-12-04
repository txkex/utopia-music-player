"""Turns screen recordings from the iPod into looping GIFs for the page and README.

    python scripts/clips_to_gifs.py [start_seconds] [length_seconds]      (defaults: 1 and 4)

Put the recordings (.MP4 / .MOV) in recordings/ and name each one after its theme, e.g. cosmic.mp4, lofi-rain.mp4.
Each becomes docs/img/theme-<name>.gif, 180 px wide (half of the iPod's 320-point screen at 2x is 320 px; 180 keeps files small),
15 frames per second, with one palette made for that clip so colors stay true. Needs: pip install imageio-ffmpeg
"""
import os, subprocess, sys
import imageio_ffmpeg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC, OUT = os.path.join(ROOT, "recordings"), os.path.join(ROOT, "docs", "img")
FF = imageio_ffmpeg.get_ffmpeg_exe()
start = sys.argv[1] if len(sys.argv) > 1 else "1"
length = sys.argv[2] if len(sys.argv) > 2 else "4"

os.makedirs(OUT, exist_ok=True)
clips = [f for f in sorted(os.listdir(SRC)) if f.lower().endswith((".mp4", ".mov", ".m4v"))] if os.path.isdir(SRC) else []
if not clips:
    sys.exit(f"No recordings in {SRC}")
for f in clips:
    name = os.path.splitext(f)[0].lower().replace(" ", "-")
    dst = os.path.join(OUT, f"theme-{name}.gif")
    vf = "fps=15,scale=180:-1:flags=lanczos"
    graph = f"[0:v]{vf},split[a][b];[a]palettegen=max_colors=255:stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle"
    subprocess.run([FF, "-v", "error", "-y", "-ss", start, "-t", length, "-i", os.path.join(SRC, f), "-filter_complex", graph, "-loop", "0", dst], check=True)
    print(f"{dst}  {os.path.getsize(dst) // 1024} KB")
