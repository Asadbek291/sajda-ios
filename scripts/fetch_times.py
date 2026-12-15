"""Downloads official monthly prayer times from namoz-vaqti.uz into web/times/<slug>-YYYY-MM.json."""
import datetime, json, os, re, sys, urllib.request

SLUGS = ["toshkent-shahri", "andijon-shahri", "buxoro-shahri", "fargona-shahri", "guliston-shahri", "jizzax-shahri",
         "namangan-shahri", "navoiy-shahri", "nukus-shahri", "qarshi-shahri", "qoqon-shahri", "samarqand-shahri",
         "termiz-shahri", "urganch-shahri", "xiva-shahri", "margilon-shahri", "shahrisabz-shahri"]
DATE = re.compile(r"(\d{2})\.(\d{2})\.(\d{4})")
TIME = re.compile(r"\b(\d{1,2}:\d{2})\b")
OUT = os.path.join(os.path.dirname(__file__), "..", "web", "times")


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) SajdaWeb/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.read().decode("utf-8", "replace")
    except Exception as e:  # noqa: BLE001
        print("fail", url, e, file=sys.stderr)
        return None


def parse(html, year, month):
    dates = list(DATE.finditer(html))
    out = {}
    for i, m in enumerate(dates):
        d, mo, y = m.groups()
        if int(y) != year or int(mo) != month:
            continue
        stop = dates[i + 1].start() if i + 1 < len(dates) else min(len(html), m.end() + 2000)
        times = TIME.findall(html[m.end():stop])[:6]
        if len(times) == 6:
            out[f"{year:04d}-{month:02d}-{d}"] = [t.zfill(5) for t in times]
    return out if len(out) >= 20 else None


def main():
    os.makedirs(OUT, exist_ok=True)
    today = datetime.date.today()
    months = [(today.year, today.month)]
    nxt = (today.replace(day=1) + datetime.timedelta(days=32))
    months.append((nxt.year, nxt.month))
    ok = 0
    for slug in SLUGS:
        for y, m in months:
            data = None
            for prefix in ("en/", "", "ru/", "uz/"):
                html = get(f"https://namoz-vaqti.uz/{prefix}namoz-vaqtlari/{slug}/oylik/{y:04d}-{m:02d}")
                if html and (data := parse(html, y, m)):
                    break
            if data:
                with open(os.path.join(OUT, f"{slug}-{y:04d}-{m:02d}.json"), "w") as f:
                    json.dump(data, f, separators=(",", ":"))
                ok += 1
            print(slug, y, m, "ok" if data else "MISSING")
    print("files:", ok)


if __name__ == "__main__":
    main()
