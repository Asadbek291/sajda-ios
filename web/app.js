'use strict';
// ---------- state ----------
const COORDS = [[41.2995,69.2401],[40.7821,72.3442],[39.7747,64.4286],[40.3864,71.7864],[40.4897,68.7842],[40.1158,67.8422],[40.9983,71.6726],[40.1039,65.3792],[42.4531,59.6103],[38.8606,65.7891],[40.5286,70.9425],[39.6542,66.9597],[37.2242,67.2783],[41.55,60.6333],[41.3783,60.3639],[41.0167,69.3667],[40.4714,71.7247],[39.0578,66.8342]];
const SLUGS = ['toshkent-shahri','andijon-shahri','buxoro-shahri','fargona-shahri','guliston-shahri','jizzax-shahri','namangan-shahri','navoiy-shahri','nukus-shahri','qarshi-shahri','qoqon-shahri','samarqand-shahri','termiz-shahri','urganch-shahri','xiva-shahri','toshkent-shahri','margilon-shahri','shahrisabz-shahri'];
const DEF = {lang: (navigator.language||'').startsWith('ru') ? 'ru' : 'uz', city: 1, lat: 40.7821, lng: 72.3442, hanafi: true, online: true,
  prayed: {}, fs: 26, tr: true, tasbih: 0, target: 33, tday: {}, dhikr: 0};
const S = Object.assign({}, DEF, JSON.parse(localStorage.getItem('sajda') || '{}'));
const save = () => localStorage.setItem('sajda', JSON.stringify(S));
const t = k => (I18N[S.lang] || I18N.uz)[k] || I18N.uz[k] || k;
const $ = (s, el = document) => el.querySelector(s);
const esc = s => String(s).replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const TZ = 'Asia/Tashkent';
const pad = n => String(n).padStart(2, '0');

// ---------- calendar helpers (Uzbekistan time, UTC+5 without DST) ----------
const OFFSET = 5 * 3600e3;
function ymd(d) { const u = new Date(d.getTime() + OFFSET); return {y: u.getUTCFullYear(), m: u.getUTCMonth() + 1, d: u.getUTCDate(), wd: u.getUTCDay()}; }
const dayKey = d => { const c = ymd(d); return `${c.y}-${pad(c.m)}-${pad(c.d)}`; };
const startOfDay = d => { const c = ymd(d); return new Date(Date.UTC(c.y, c.m - 1, c.d) - OFFSET); };
const hm = d => { const u = new Date(d.getTime() + OFFSET); return pad(u.getUTCHours()) + ':' + pad(u.getUTCMinutes()); };

// ---------- astronomical calculation (Muslim Board of Uzbekistan settings) ----------
const rad = d => d * Math.PI / 180, deg = r => r * 180 / Math.PI;
const fix = (a, b) => { a = a - b * Math.floor(a / b); return a < 0 ? a + b : a; };
function julian(y, m, d) { if (m <= 2) { y -= 1; m += 12; } const A = Math.floor(y / 100), B = 2 - A + Math.floor(A / 4);
  return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + d + B - 1524.5; }
function sunPos(jd) { const D = jd - 2451545, g = fix(357.529 + 0.98560028 * D, 360), q = fix(280.459 + 0.98564736 * D, 360);
  const L = fix(q + 1.915 * Math.sin(rad(g)) + 0.02 * Math.sin(rad(2 * g)), 360), e = 23.439 - 0.00000036 * D;
  const ra = deg(Math.atan2(Math.cos(rad(e)) * Math.sin(rad(L)), Math.cos(rad(L)))) / 15;
  return {decl: deg(Math.asin(Math.sin(rad(e)) * Math.sin(rad(L)))), eqt: q / 15 - fix(ra, 24)}; }
function calc(date) {
  const c = ymd(date), lat = S.lat, lng = S.lng, jd = julian(c.y, c.m, c.d) - lng / 360;
  const mid = x => fix(12 - sunPos(jd + x).eqt, 24);
  const at = (a, x, ccw) => { const dec = sunPos(jd + x).decl;
    let v = (-Math.sin(rad(a)) - Math.sin(rad(dec)) * Math.sin(rad(lat))) / (Math.cos(rad(dec)) * Math.cos(rad(lat)));
    v = Math.max(-1, Math.min(1, v)); const T = deg(Math.acos(v)) / 15; return mid(x) + (ccw ? -T : T); };
  const asr = (f, x) => { const dec = sunPos(jd + x).decl; return at(-deg(Math.atan(1 / (f + Math.tan(rad(Math.abs(lat - dec)))))), x, false); };
  let h = [5, 6, 12, 13, 18, 18];
  for (let i = 0; i < 2; i++) { const p = h.map(v => v / 24);
    h = [at(15.5, p[0], true), at(0.833, p[1], true), mid(p[2]), asr(S.hanafi ? 2 : 1, p[3]), at(0.833, p[4], false), at(15.5, p[5], false)]; }
  h = h.map(v => v + 5 - lng / 15); h[4] += 4 / 60;
  const s0 = startOfDay(date).getTime();
  return h.map(v => new Date(s0 + Math.round(v * 60) * 60e3));
}
function qibla(lat, lng) { const dl = rad(39.8262 - lng), a = rad(lat), b = rad(21.4225);
  return fix(deg(Math.atan2(Math.sin(dl), Math.cos(a) * Math.tan(b) - Math.sin(a) * Math.cos(dl))), 360); }

// ---------- official times (pre-fetched JSON published with the site) ----------
const OFF = JSON.parse(localStorage.getItem('sajda_times') || '{}');
function regionIdx() {
  if (S.city >= 0) return S.city;
  let best = -1, bd = 1e9;
  COORDS.forEach(([la, lo], i) => { const dl = (lo - S.lng) * Math.cos(rad(la)), d = (la - S.lat) ** 2 + dl * dl; if (d < bd) { bd = d; best = i; } });
  return bd < 1 ? best : -1;
}
async function syncTimes(force) {
  const r = regionIdx(); if (!S.online || r < 0) return false;
  const now = new Date(), c = ymd(now); let ok = false;
  for (const add of [0, 1]) {
    let y = c.y, m = c.m + add; if (m > 12) { m = 1; y++; }
    const name = `${SLUGS[r]}-${y}-${pad(m)}`;
    if (!force && OFF[name]) { ok = true; continue; }
    try { const res = await fetch(`times/${name}.json`, {cache: 'no-cache'}); if (res.ok) { OFF[name] = await res.json(); ok = true; } } catch (e) { /* offline */ }
  }
  if (ok) { localStorage.setItem('sajda_times', JSON.stringify(OFF)); S.lastSync = Date.now(); save(); }
  return ok;
}
function times(date) {
  const r = regionIdx();
  if (S.online && r >= 0) {
    const c = ymd(date), month = OFF[`${SLUGS[r]}-${c.y}-${pad(c.m)}`], row = month && month[dayKey(date)];
    if (row && row.length === 6) { const s0 = startOfDay(date).getTime();
      return {t: row.map(x => { const [hh, mm] = x.split(':').map(Number); return new Date(s0 + (hh * 60 + mm) * 60e3); }), official: true}; }
  }
  return {t: calc(date), official: false};
}
function nextPrayer(now) {
  const d = times(now).t; for (const i of [0, 2, 3, 4, 5]) if (d[i] > now) return [i, d[i]];
  return [0, times(new Date(now.getTime() + 864e5)).t[0]];
}
const prayedKey = (d, i) => dayKey(d) + '|' + i;
const isPrayed = (d, i) => !!S.prayed[prayedKey(d, i)];
const prayedCount = d => [0, 2, 3, 4, 5].filter(i => isPrayed(d, i)).length;
function streak() { let n = 0, d = new Date(); if (prayedCount(d) < 5) d = new Date(d - 864e5);
  while (prayedCount(d) === 5) { n++; d = new Date(d - 864e5); } return n; }

// ---------- data files ----------
const cache = {};
async function lines(path) { if (!cache[path]) cache[path] = fetch('data/' + path).then(r => r.text()).then(s => s.split('\n').filter(Boolean)); return cache[path]; }
async function surahs() { let idx = 0; return (await lines('quran/surahs.tsv')).map(l => { const p = l.split('\t');
  const s = {n: +p[0], latin: p[1], ar: p[2], ayahs: +p[3], meccan: p[4] === 'Mecca', first: idx}; idx += s.ayahs; return s; }); }

// ---------- UI ----------
let tab = 'home', sub = null, timer = null;
const ICONS = ['🌄', '🌅', '☀️', '🌤', '🌇', '🌙'];
function toast(msg) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = msg; document.body.appendChild(el); setTimeout(() => el.remove(), 2500); }
function cityName() { return S.city >= 0 ? I18N.cities[S.lang][S.city] : t('gps_city'); }
function dateLine(now) {
  const c = ymd(now), L = S.lang;
  const g = L === 'ru' ? `${c.d} ${I18N.months.ru[c.m - 1]} ${c.y}` : `${c.y}-yil ${c.d}-${I18N.months.uz[c.m - 1]}`;
  let hj = '';
  try { const parts = new Intl.DateTimeFormat('en-u-ca-islamic-umalqura', {timeZone: TZ, day: 'numeric', month: 'numeric', year: 'numeric'}).formatToParts(now);
    const get = k => +(parts.find(p => p.type === k) || {}).value; const hm_ = get('month');
    if (hm_ >= 1 && hm_ <= 12) hj = ` · ${get('day')} ${I18N.hijri[L][hm_ - 1]} ${parseInt((parts.find(p => p.type === 'year') || {}).value)}`;
  } catch (e) { /* no islamic calendar */ }
  return `${I18N.weekdays[L][c.wd]}, ${g}${hj}`;
}
function cd(ms) { const s = Math.max(0, Math.floor(ms / 1000)); return `${Math.floor(s / 3600)}:${pad(Math.floor(s % 3600 / 60))}:${pad(s % 60)}`; }

function renderHome() {
  const now = new Date(), day = times(now), [ni, nt] = nextPrayer(now), sameDay = dayKey(nt) === dayKey(now);
  const standalone = navigator.standalone || matchMedia('(display-mode: standalone)').matches;
  return `
  <section class="hero">
    <div class="row"><div><div class="hello">${t('greeting')}</div><div class="sub">📍 ${esc(cityName())}</div></div><div style="font-size:30px" class="gold">☪</div></div>
    <div class="sub" style="margin-top:8px">${dateLine(now)}</div>
    <div class="sep"></div>
    <div class="row" style="align-items:flex-end"><div><div class="sub">${t('next_prayer')}</div><div class="big">${t('p' + ni)}</div><div class="gold" style="font-weight:700">${hm(nt)}</div></div>
      <div style="text-align:right"><div class="count" id="cd">${cd(nt - now)}</div><div class="sub">${t('remaining')}</div></div></div>
    <div class="src">${day.official ? '✔ ' + t('source_official') : '∑ ' + t('source_calc')}</div>
  </section>
  <section class="card"><h2>${t('today')}</h2>
    ${day.t.map((d, i) => `<div class="prow ${i === ni && sameDay ? 'hl' : ''}"><div class="glyph">${ICONS[i]}</div><div class="name">${t('p' + i)}</div><div class="time">${hm(d)}</div>
      ${i === 1 ? '<div style="width:30px"></div>' : `<button class="chk ${isPrayed(now, i) ? 'on' : ''}" data-pray="${i}" ${d > now ? 'disabled' : ''}>✓</button>`}</div>`).join('')}
  </section>
  <div class="stats"><div class="stat"><b>${prayedCount(now)}/5</b><small>${t('prayed_today')}</small></div>
    <div class="stat"><b>${streak()}</b><small>${t('streak')}</small></div>
    <div class="stat"><b>${S.tday[dayKey(now)] || 0}</b><small>${t('tasbih')}</small></div></div>
  ${standalone ? '' : `<section class="card"><h2>${t('install_title')}</h2><div class="muted">${t('install_body')}</div></section>`}
  <section class="card"><h2>${t('block_title')}</h2><div class="muted">${t('block_body')}</div><p class="muted">${t('web_note')}</p></section>`;
}

async function renderRead() {
  const seg = `<div class="seg"><button data-seg="q" class="${!S.readHadith ? 'on' : ''}">${t('quran')}</button><button data-seg="h" class="${S.readHadith ? 'on' : ''}">${t('hadith')}</button></div>`;
  if (sub && sub.type === 'surah') return renderSurah(sub.s);
  if (sub && sub.type === 'hlist') return renderHadithList(sub);
  if (sub && sub.type === 'hsec') return renderSections(sub.coll);
  if (S.readHadith) {
    return `<h1>${t('hadith')}</h1>${seg}<div class="card list">
      ${['nawawi', 'bukhari', 'muslim'].map(k => `<div class="item" data-book="${k}"><div class="glyph">📚</div><div class="t"><b>${t(k)}</b></div><div>›</div></div>`).join('')}
      <p class="muted">${t('hadith_note')}</p></div>`;
  }
  const list = await surahs(), names = await lines(`quran/names_${S.lang === 'ru' ? 'ru' : 'uz'}.txt`);
  return `<h1>${t('quran')}</h1>${seg}<input type="search" id="q" placeholder="${t('search')}">
  <div class="list" id="slist">${list.map(s => `<div class="item" data-surah="${s.n}" data-k="${esc((s.n + ' ' + s.latin + ' ' + (names[s.n - 1] || '')).toLowerCase())}">
    <div class="star">${s.n}</div><div class="t"><b>${esc(names[s.n - 1] || s.latin)}</b><small>${t(s.meccan ? 'meccan' : 'medinan')} · ${s.ayahs} ${t('ayahs')}</small></div><div class="ar">${s.ar}</div></div>`).join('')}</div>`;
}
async function renderSurah(n) {
  const s = (await surahs())[n - 1], names = await lines(`quran/names_${S.lang === 'ru' ? 'ru' : 'uz'}.txt`);
  const ar = (await lines('quran/ar.txt')).slice(s.first, s.first + s.ayahs);
  const tr = S.tr ? (await lines(`quran/${S.lang === 'ru' ? 'ru' : 'uz'}.txt`)).slice(s.first, s.first + s.ayahs) : [];
  return `<div class="row"><button class="back" data-back>‹ ${t('back')}</button><div class="tools"><button data-fs="-1">A−</button><button data-fs="1">A+</button><button data-tr>${t('translation')}</button></div></div>
  <h1>${esc(names[n - 1] || s.latin)}</h1>
  <div class="card" style="--qfs:${S.fs}px">${n !== 1 && n !== 9 ? `<div class="ar center" style="font-size:${S.fs}px;color:var(--green)">بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ</div>` : ''}
  ${ar.map((a, i) => `<div class="ayah"><div class="n">${n}:${i + 1}</div><div class="ar">${a}</div>${tr[i] ? `<div class="muted">${esc(tr[i])}</div>` : ''}</div>`).join('')}</div>`;
}
async function hadiths(coll) {
  const key = 'h_' + coll; if (cache[key]) return cache[key];
  const ls = await lines(coll === 'nawawi' ? 'hadith/nawawi.tsv' : `hadith/${coll}_ru.tsv`);
  return cache[key] = ls.map(l => { const p = l.split('\t');
    return coll === 'nawawi' ? {n: p[0], sec: 0, ar: p[1] || '', text: p[2] || ''} : {n: p[0], sec: +p[1], ar: '', text: p.slice(2).join('\t').replace(/\\n/g, '\n')}; });
}
async function renderSections(coll) {
  const secs = (await lines(`hadith/${coll}_sections.tsv`)).map(l => l.split('\t'));
  return `<button class="back" data-back>‹ ${t('back')}</button><h1>${t(coll)}</h1><div class="card list">
    ${secs.map(([n, name]) => `<div class="item" data-sec="${n}" data-coll="${coll}"><div class="star">${n}</div><div class="t">${esc(name)}</div><div>›</div></div>`).join('')}</div>`;
}
async function renderHadithList(sb) {
  const all = await hadiths(sb.coll), list = sb.sec == null ? all : all.filter(h => h.sec === sb.sec);
  return `<button class="back" data-back>‹ ${t('back')}</button><h1>${esc(sb.title)}</h1><div class="card">
    ${list.map(h => `<div class="ayah"><div class="n">№ ${esc(h.n)}</div>${h.ar ? `<div class="ar" style="font-size:20px">${esc(h.ar)}</div>` : ''}<div style="white-space:pre-line">${esc(h.text)}</div></div>`).join('')}</div>`;
}

async function renderDhikr() {
  const d = I18N.dhikr[S.dhikr] || I18N.dhikr[0], tg = S.target, prog = tg ? (S.tasbih % tg) / tg : 0, C = 2 * Math.PI * 120;
  const duas = (await lines('quran/duas.tsv')).map(l => l.split('\t'));
  return `<h1>${t('tasbih')}</h1>
  <div class="chips">${I18N.dhikr.map((x, i) => `<button data-dh="${i}" class="${i === S.dhikr ? 'on' : ''}">${esc(S.lang === 'ru' ? x[2] : x[1])}</button>`).join('')}</div>
  <div class="ring" id="ring"><svg viewBox="0 0 270 270"><circle cx="135" cy="135" r="120" fill="none" stroke="rgba(222,184,84,.25)" stroke-width="10"/>
    <circle id="arc" cx="135" cy="135" r="120" fill="none" stroke="#deb854" stroke-width="10" stroke-linecap="round" stroke-dasharray="${C}" stroke-dashoffset="${C * (1 - prog)}" transform="rotate(-90 135 135)"/></svg>
    <div class="center"><div class="a ar">${d[0]}</div><div class="c" id="tc">${S.tasbih}</div><div class="sub" style="font-size:12px;opacity:.7">${t('tap_hint')}</div></div></div>
  <div class="row"><span class="muted">${t('target')}</span><div class="seg" style="flex:1;margin:0">${[33, 99, 100, 0].map(v => `<button data-tg="${v}" class="${v === tg ? 'on' : ''}">${v || '∞'}</button>`).join('')}</div><button class="btn" data-reset>${t('reset')}</button></div>
  <p class="muted center">${t('today_total')}: <b id="tt">${S.tday[dayKey(new Date())] || 0}</b></p>
  <section class="card"><h2>${t('duas')}</h2>${duas.map(p => `<div class="ayah"><div class="ar" style="font-size:20px">${esc(p[2])}</div><div>${esc(S.lang === 'ru' ? p[4] : p[3])}</div><div class="n">${p[0]}:${p[1]}</div></div>`).join('')}</section>`;
}

let heading = null;
function renderQibla() {
  const q = qibla(S.lat, S.lng);
  return `<h1>${t('qibla_title')}</h1>
  <div class="compass" id="compass"><div class="dial" id="dial">${['N', 'E', 'S', 'W'].map((x, i) => `<span style="transform:rotate(${i * 90}deg)">${x}</span>`).join('')}</div>
    <div class="needle" id="needle" style="transform:rotate(${q}deg)"><svg viewBox="0 0 300 300" style="width:100%;height:100%"><rect x="147" y="60" width="6" height="90" fill="#deb854"/><path d="M150 30 L168 66 L132 66Z" fill="#deb854"/><rect x="138" y="8" width="24" height="20" rx="2" fill="#deb854"/></svg></div>
    <div style="position:absolute;left:143px;top:143px;width:14px;height:14px;border-radius:50%;background:#deb854"></div></div>
  <div class="center"><div style="font:700 40px ui-rounded,-apple-system,sans-serif">${Math.round(q)}°</div><div class="muted">${t('qibla_from_north')}</div>
  <div id="facing" style="color:var(--green);font-weight:700;min-height:24px"></div>
  <button class="btn primary" id="cbtn">${t('compass_btn')}</button><p class="muted">${t('qibla_hint')}</p></div>`;
}
function onOrient(e) {
  const h = e.webkitCompassHeading != null ? e.webkitCompassHeading : (e.absolute && e.alpha != null ? 360 - e.alpha : null);
  if (h == null) return; heading = h;
  const q = qibla(S.lat, S.lng), dial = $('#dial'), needle = $('#needle'); if (!dial) return;
  dial.style.transform = `rotate(${-h}deg)`; needle.style.transform = `rotate(${q - h}deg)`;
  const diff = Math.abs(((q - h) % 360 + 540) % 360 - 180), on = diff < 4;
  $('#compass').classList.toggle('on', on); $('#facing').textContent = on ? '✔ ' + t('qibla_facing') : '';
  if (on && navigator.vibrate) navigator.vibrate(30);
}
async function startCompass() {
  try { if (typeof DeviceOrientationEvent !== 'undefined' && DeviceOrientationEvent.requestPermission) {
      const r = await DeviceOrientationEvent.requestPermission(); if (r !== 'granted') { toast(t('no_compass')); return; } }
    window.addEventListener('deviceorientationabsolute', onOrient); window.addEventListener('deviceorientation', onOrient); $('#cbtn').style.display = 'none';
  } catch (e) { toast(t('no_compass')); }
}

function renderSettings() {
  const last = S.lastSync ? new Date(S.lastSync) : null;
  return `<h1>${t('tab_settings')}</h1>
  <section class="card"><h2>${t('lang')}</h2><div class="seg"><button data-lang="uz" class="${S.lang === 'uz' ? 'on' : ''}">O‘zbekcha</button><button data-lang="ru" class="${S.lang === 'ru' ? 'on' : ''}">Русский</button></div></section>
  <section class="card"><h2>${t('city')}</h2><select id="city">${I18N.cities[S.lang].map((c, i) => `<option value="${i}" ${i === S.city ? 'selected' : ''}>${esc(c)}</option>`).join('')}${S.city < 0 ? `<option value="-1" selected>${t('gps_city')}</option>` : ''}</select>
    <p><button class="btn" id="gps">📍 ${t('use_gps')}</button></p></section>
  <section class="card"><h2>${t('online')}</h2>
    <label class="switch"><span>${t('online')}<br><small class="muted">${t('online_sub')}</small></span><input type="checkbox" id="online" ${S.online ? 'checked' : ''}></label>
    <button class="btn primary" id="sync">↻ ${t('sync_now')}</button>
    <p class="muted">${t('synced_at')}: ${last ? `${pad(last.getDate())}.${pad(last.getMonth() + 1)}.${last.getFullYear()} ${pad(last.getHours())}:${pad(last.getMinutes())}` : t('never')}</p></section>
  <section class="card"><h2>${t('calc')}</h2><label class="switch"><span>${t('hanafi')}</span><input type="checkbox" id="hanafi" ${S.hanafi ? 'checked' : ''}></label></section>
  <section class="card"><h2>${t('about')}</h2><p class="muted">${t('about_body')}</p><p class="muted">${t('web_note')}</p><p class="muted">Sajda Web 1.0</p></section>`;
}

async function render() {
  clearInterval(timer);
  document.documentElement.lang = S.lang;
  document.querySelectorAll('[data-t]').forEach(el => el.textContent = t(el.dataset.t));
  document.querySelectorAll('nav button').forEach(b => b.classList.toggle('on', b.dataset.tab === tab));
  const v = $('#view');
  v.innerHTML = tab === 'home' ? renderHome() : tab === 'read' ? await renderRead() : tab === 'dhikr' ? await renderDhikr() : tab === 'qibla' ? renderQibla() : renderSettings();
  if (tab === 'home') timer = setInterval(() => { const now = new Date(), [, nt] = nextPrayer(now), el = $('#cd'); if (!el) return;
    if (nt - now <= 0) render(); else el.textContent = cd(nt - now); }, 1000);
  if (tab === 'qibla' && heading != null) onOrient({webkitCompassHeading: heading});
}

document.addEventListener('click', async e => {
  const el = e.target.closest('button,[data-surah],[data-book],[data-sec]'); if (!el) return;
  const d = el.dataset;
  if (d.tab) { tab = d.tab; sub = null; window.scrollTo(0, 0); return render(); }
  if (d.pray) { const k = prayedKey(new Date(), +d.pray); if (S.prayed[k]) delete S.prayed[k]; else S.prayed[k] = 1; save(); return render(); }
  if (d.seg) { S.readHadith = d.seg === 'h'; save(); sub = null; return render(); }
  if (d.surah) { sub = {type: 'surah', s: +d.surah}; window.scrollTo(0, 0); return render(); }
  if (d.book) { sub = d.book === 'nawawi' ? {type: 'hlist', coll: 'nawawi', sec: null, title: t('nawawi')} : {type: 'hsec', coll: d.book}; window.scrollTo(0, 0); return render(); }
  if (d.sec) { const secs = (await lines(`hadith/${d.coll}_sections.tsv`)).map(l => l.split('\t')), s = secs.find(x => x[0] === d.sec);
    sub = {type: 'hlist', coll: d.coll, sec: +d.sec, title: s ? s[1] : '', parent: d.coll}; window.scrollTo(0, 0); return render(); }
  if (d.back !== undefined) { sub = sub && sub.parent ? {type: 'hsec', coll: sub.parent} : null; return render(); }
  if (d.fs) { S.fs = Math.max(18, Math.min(44, S.fs + 2 * +d.fs)); save(); return render(); }
  if (d.tr !== undefined) { S.tr = !S.tr; save(); return render(); }
  if (d.dh) { S.dhikr = +d.dh; S.tasbih = 0; save(); return render(); }
  if (d.tg) { S.target = +d.tg; save(); return render(); }
  if (d.reset !== undefined) { S.tasbih = 0; save(); return render(); }
  if (d.lang) { S.lang = d.lang; save(); return render(); }
  if (el.id === 'cbtn') return startCompass();
  if (el.id === 'sync') { const ok = await syncTimes(true); toast(t(ok ? 'sync_ok' : 'sync_fail')); return render(); }
  if (el.id === 'gps') { navigator.geolocation.getCurrentPosition(async p => { S.lat = p.coords.latitude; S.lng = p.coords.longitude; S.city = -1; save(); await syncTimes(true); render(); },
    () => toast('GPS ✗'), {enableHighAccuracy: false, timeout: 15000}); }
});
document.addEventListener('pointerdown', e => {
  if (!e.target.closest('#ring')) return;
  S.tasbih++; const k = dayKey(new Date()); S.tday = {[k]: (S.tday[k] || 0) + 1}; save();
  const tg = S.target, C = 2 * Math.PI * 120; $('#tc').textContent = S.tasbih; $('#tt').textContent = S.tday[k];
  $('#arc').setAttribute('stroke-dashoffset', C * (1 - (tg ? (S.tasbih % tg) / tg : 0)));
  if (navigator.vibrate) navigator.vibrate(tg && S.tasbih % tg === 0 ? 200 : 15);
});
document.addEventListener('input', e => { if (e.target.id === 'q') { const q = e.target.value.toLowerCase().trim();
  document.querySelectorAll('#slist .item').forEach(it => it.style.display = !q || it.dataset.k.includes(q) ? '' : 'none'); } });
document.addEventListener('change', async e => {
  const id = e.target.id;
  if (id === 'city') { const i = +e.target.value; if (i >= 0) { S.city = i; S.lat = COORDS[i][0]; S.lng = COORDS[i][1]; save(); await syncTimes(true); render(); } }
  if (id === 'online') { S.online = e.target.checked; save(); if (S.online) await syncTimes(true); render(); }
  if (id === 'hanafi') { S.hanafi = e.target.checked; save(); render(); }
});
document.addEventListener('visibilitychange', () => { if (!document.hidden && tab === 'home') render(); });

if ('serviceWorker' in navigator) navigator.serviceWorker.register('sw.js').catch(() => {});
render(); syncTimes(false).then(ok => { if (ok && tab === 'home') render(); });
