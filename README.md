# Sajda (iOS)

Free prayer-times app for iPhone: official Uzbekistan times, adhan notifications, Quran, hadith, tasbih, qibla.
Push to main builds an unsigned IPA (GitHub Actions) and publishes it as a release; install with Sideloadly or AltStore.

Web version (works on any iPhone via Safari → Share → Add to Home Screen) lives in `web/` and is published to GitHub Pages.
Official times are fetched daily from namoz-vaqti.uz by `scripts/fetch_times.py`.
