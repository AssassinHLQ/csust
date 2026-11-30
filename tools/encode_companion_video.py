import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess

CLIPS = {
    "arona_frames": (12, 389),
    "arona_frames_b": (12, 180),
    "arona_frames_c": (12, 90),
    "plana_frames": (15, 443),
    "plana_frames_b": (15, 300),
    "plana_frames_c": (15, 299),
}
FILTER = (
    "[0:v]format=rgba,pad=ceil(iw/2)*2:ceil(ih/2)*2:0:0:color=black@0,split=2[rgb][a];"
    "[rgb]format=yuv420p[left];[a]alphaextract,format=yuv420p[right];"
    "[left][right]hstack[out]"
)


def encode(assets, clip, fps, count, ffmpeg):
    source = assets / clip
    expected = [f"f_{index:04d}.png" for index in range(1, count + 1)]
    if sorted(path.name for path in source.glob("f_*.png")) != expected:
        raise ValueError(f"{source}: expected {count} consecutive frames")
    target = assets / "companion_video" / (clip.replace("_frames", "") + ".ogv")
    temporary = target.with_suffix(".tmp.ogv")
    try:
        subprocess.run([
            ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
            "-filter_complex_threads", "2", "-framerate", str(fps),
            "-i", str(source / "f_%04d.png"), "-filter_complex", FILTER,
            "-map", "[out]", "-an", "-c:v", "libtheora", "-q:v", "8", str(temporary),
        ], check=True, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        subprocess.run([
            ffmpeg, "-hide_banner", "-loglevel", "error", "-xerror",
            "-i", str(temporary), "-map", "0:v:0", "-f", "null", "-",
        ], check=True, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        temporary.replace(target)
    finally:
        temporary.unlink(missing_ok=True)
    return target.name, target.stat().st_size


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Encode the companion PNGs as OGV with a side-by-side alpha mask.")
    parser.add_argument("--assets", type=Path, default=Path("assets"))
    parser.add_argument("--ffmpeg", default="ffmpeg")
    args = parser.parse_args()
    assets = args.assets
    (assets / "companion_video").mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(3) as pool:
        jobs = [pool.submit(encode, assets, clip, fps, count, args.ffmpeg)
                for clip, (fps, count) in CLIPS.items()]
        for job in jobs:
            name, size = job.result()
            print(f"{name}: {size:,} bytes", flush=True)
