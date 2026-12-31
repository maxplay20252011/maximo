"""gold_check: the 7-day performance loop that feeds each skill's gold/LESSONS.md and gold/ANTI.md.

  python gold_check.py register <slug> <videoId|url> <YYYY-MM-DD> <skill>    after the user uploads
  python gold_check.py due                                                    videos >= 7 days, not checked
  python gold_check.py ingest <stats file> [--date YYYY-MM-DD]                rank + write perf.json
  python gold_check.py show                                                   the registry + verdicts

<stats file> = the channel's Shorts with their numbers, either
  - a vidIQ `vidiq_channel_analytics` result saved as JSON (dimensions ["video"], filters "creatorContentType==shorts",
    metrics engagedViews, views, averageViewPercentage, averageViewDuration; window = the 90 days before the check), or
  - a YouTube Studio export CSV (Analytics > Advanced mode > Content: Shorts, last 90 days > Export > CSV,
    the "Table data.csv" file). Free.
Ranking: engaged views (views when missing) among every Short in the file. Top 20 % = GOLD, bottom 20 % = ANTI.
Writes <skills dir>/<skill>/gold/videos/<slug>/perf.json and prints what to write next.
"""
import argparse
import csv
import json
import os
import re
from datetime import date, timedelta
from pathlib import Path

SKILL_NAMES = ("cartoon-3d-short", "minecraft-story", "minecraft-shorts")


def vid_of(s):
    m = re.search(r"(?:v=|shorts/|youtu\.be/)([A-Za-z0-9_-]{11})", s)
    return m.group(1) if m else s


def num(x):
    try:
        return float(str(x).replace(",", "").replace("%", "").strip())
    except ValueError:
        return None


def read_stats(path):
    """-> {videoId: {"views", "engaged", "avgPct", "avgDur", "title"}} from a vidIQ JSON or a Studio CSV"""
    p = Path(path)
    out = {}
    if p.suffix.lower() == ".csv":
        with p.open(encoding="utf-8-sig") as fh:
            for row in csv.DictReader(fh):
                low = {k.lower().strip(): v for k, v in row.items() if k}
                vid = low.get("content") or low.get("video") or ""
                if not re.fullmatch(r"[A-Za-z0-9_-]{11}", vid or ""):
                    continue  # the "Total" row

                def g(*names):
                    return next((num(low[k]) for k in low for n in names if k.startswith(n)), None)

                out[vid] = {"views": g("views"), "engaged": g("engaged views"), "avgPct": g("average percentage viewed"),
                            "avgDur": low.get("average view duration"), "title": low.get("video title", "")}
        return out
    d = json.loads(p.read_text(encoding="utf-8"))
    rows = d.get("rows") if isinstance(d, dict) else d
    heads = [h.get("name") if isinstance(h, dict) else h for h in (d.get("columnHeaders") or d.get("headers") or [])] \
        if isinstance(d, dict) else []
    for r in rows or []:
        if isinstance(r, list):
            r = dict(zip(heads, r))
        vid = r.get("video") or r.get("videoId") or r.get("id")
        if not vid:
            continue
        out[vid] = {"views": num(r.get("views")), "engaged": num(r.get("engagedViews")),
                    "avgPct": num(r.get("averageViewPercentage")), "avgDur": r.get("averageViewDuration"),
                    "title": r.get("title", "")}
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--registry", type=Path,
                    default=Path(os.environ.get("GOLD_REGISTRY", Path.cwd() / "gold" / "published.json")),
                    help="registry JSON (default: $GOLD_REGISTRY or ./gold/published.json)")
    ap.add_argument("--skills-dir", type=Path,
                    default=Path(os.environ.get("CLAUDE_SKILLS_DIR", Path(__file__).resolve().parents[2])),
                    help="folder holding the skills (default: $CLAUDE_SKILLS_DIR or the installed skills directory)")
    ap.add_argument("--date", type=date.fromisoformat, default=date.today(), help="today, YYYY-MM-DD")
    sub = ap.add_subparsers(dest="cmd")
    r = sub.add_parser("register", help="register an upload")
    r.add_argument("slug")
    r.add_argument("video", help="video id or URL")
    r.add_argument("uploaded", type=date.fromisoformat, help="upload date YYYY-MM-DD")
    r.add_argument("skill", choices=SKILL_NAMES)
    sub.add_parser("due", help="list videos due for the 7-day check")
    i = sub.add_parser("ingest", help="rank registered videos from a stats file")
    i.add_argument("stats", type=Path, help="vidIQ JSON or YouTube Studio CSV")
    sub.add_parser("show", help="print the registry")
    a = ap.parse_args()

    reg_path = a.registry
    reg = json.loads(reg_path.read_text(encoding="utf-8")) if reg_path.exists() else {}
    today = a.date

    def save():
        reg_path.parent.mkdir(parents=True, exist_ok=True)
        reg_path.write_text(json.dumps(reg, indent=1), encoding="utf-8")

    if a.cmd == "register":
        keep = {k: v for k, v in reg.get(a.slug, {}).items() if k not in ("videoId", "uploaded", "skill")}
        reg[a.slug] = {"videoId": vid_of(a.video), "uploaded": str(a.uploaded), "skill": a.skill, **keep}
        save()
        print(f"registered {a.slug} {reg[a.slug]['videoId']} uploaded {a.uploaded} ({a.skill}); "
              f"7-day check due {a.uploaded + timedelta(days=7)}")
    elif a.cmd == "due":
        due = [(s, v) for s, v in reg.items()
               if "verdict" not in v and date.fromisoformat(v["uploaded"]) + timedelta(days=7) <= today]
        if not due:
            print("nothing due" + ("" if reg else " (no video registered: after each upload run `register`)"))
            return
        print("due for the 7-day check: " + ", ".join(
            f"{s} ({v['videoId']}, day {(today - date.fromisoformat(v['uploaded'])).days})" for s, v in due))
        print(f"get the channel's Shorts table (vidIQ channel_analytics, or a free Studio CSV export, 90 days to "
              f"{today}), save it, then: python gold_check.py ingest <file>")
    elif a.cmd == "ingest":
        stats = read_stats(a.stats)
        if not stats:
            raise SystemExit(f"no video rows in {a.stats}")

        def key(v):
            return (v["engaged"] if v["engaged"] is not None else v["views"]) or 0

        ranked = sorted(stats, key=lambda k: key(stats[k]), reverse=True)
        n = len(ranked)
        done = 0
        for slug, v in reg.items():
            if v["videoId"] not in stats or "verdict" in v:
                continue
            age = (today - date.fromisoformat(v["uploaded"])).days
            if age < 7:
                print(f"{slug}: day {age}, too early (keep for later)")
                continue
            idx = ranked.index(v["videoId"])
            pct = 100 * (1 - idx / max(1, n - 1)) if n > 1 else 100.0  # 100 = best Short in the file
            verdict = "GOLD" if pct >= 80 else "ANTI" if pct <= 20 else "normal"
            s = stats[v["videoId"]]
            perf = {"measured": str(today), "day": age, "views": s["views"], "engaged_views": s["engaged"],
                    "avg_view_pct": s["avgPct"], "avg_view_duration": s["avgDur"], "channel_pct": round(pct, 1),
                    "rank": f"{idx + 1}/{n}", "verdict": verdict, "source": a.stats.name}
            gold = a.skills_dir / v["skill"] / "gold"
            folder = gold / "videos" / slug
            folder.mkdir(parents=True, exist_ok=True)
            (folder / "perf.json").write_text(json.dumps(perf, indent=1), encoding="utf-8")
            v.update({"verdict": verdict, "channel_pct": perf["channel_pct"], "measured": str(today)})
            done += 1
            print(f"{slug}: {verdict} (rank {idx + 1}/{n}, channel pct {pct:.0f}, engaged {s['engaged']}, "
                  f"avg viewed {s['avgPct']} %) -> {folder / 'perf.json'}")
            if verdict == "GOLD":
                print(f"  next: write <= 3 lines to {gold / 'LESSONS.md'}: '- [aspect] rule -> proof ({slug}, beat, metric)'")
            elif verdict == "ANTI":
                print(f"  next: write 1 line to {gold / 'ANTI.md'}: '- {slug}: what to avoid -> metric'")
        save()
        missing = [s for s, v in reg.items() if "verdict" not in v and v["videoId"] not in stats]
        print(f"{done} checked" + (f"; not in the file: {', '.join(missing)}" if missing else ""))
    else:
        for s, v in sorted(reg.items(), key=lambda x: x[1]["uploaded"]):
            print(f"{s:24s} {v['videoId']} {v['uploaded']} {v['skill']:18s} {v.get('verdict', '-')} {v.get('channel_pct', '')}")
        if not reg:
            print("(empty: register each upload)")


if __name__ == "__main__":
    main()
