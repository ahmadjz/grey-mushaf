const CONFIG_ID = "appconfig000001";
const VERSION = /^(\d{1,4})\.(\d{1,4})\.(\d{1,4})$/;
const DATE = /^\d{4}-\d{2}-\d{2}$/;
const MAX_ENTRIES = 200;
const MAX_CHANGES = 50;
const MAX_CHANGE_LENGTH = 500;

const parseVersion = (text) => {
  const match = VERSION.exec(String(text ?? ""));
  return match ? [Number(match[1]), Number(match[2]), Number(match[3])] : null;
};

const compareVersions = (a, b) => {
  const left = parseVersion(a);
  const right = parseVersion(b);
  for (let index = 0; index < 3; index++) {
    if (left[index] !== right[index]) return left[index] < right[index] ? -1 : 1;
  }
  return 0;
};

const updateFor = (caller, config) => {
  if (caller === null || !config.hasApk) return "none";
  if (compareVersions(caller, config.min) < 0) return "required";
  if (compareVersions(caller, config.latest) < 0) return "optional";
  return "none";
};

const readChangelog = (record) => {
  try {
    const entries = JSON.parse(record.getString("changelog") || "[]");
    return Array.isArray(entries) ? entries : [];
  } catch (_) {
    return [];
  }
};

const isDay = (text) => {
  if (typeof text !== "string" || !DATE.test(text)) return false;
  const day = new Date(`${text}T00:00:00Z`);
  return !Number.isNaN(day.getTime()) && day.toISOString().slice(0, 10) === text;
};

const isEntry = (entry) =>
  entry !== null && typeof entry === "object" && !Array.isArray(entry) &&
  parseVersion(entry.version) !== null &&
  isDay(entry.date) &&
  Array.isArray(entry.changes) && entry.changes.length > 0 && entry.changes.length <= MAX_CHANGES &&
  entry.changes.every((change) => typeof change === "string" && change.trim() !== "" && change.length <= MAX_CHANGE_LENGTH);

const validateConfig = (record) => {
  const latest = record.getString("latest_apk_version");
  const min = record.getString("min_supported_apk_version");
  if (parseVersion(latest) === null || parseVersion(min) === null) throw new BadRequestError("رقم الإصدار غير صالح");
  if (compareVersions(min, latest) > 0) throw new BadRequestError("أقل إصدار مدعوم أحدث من آخر إصدار");
  const original = record.original();
  const isNewApk = record.getUnsavedFiles("apk").length > 0;
  if (latest !== original.getString("latest_apk_version") && !isNewApk) throw new BadRequestError("ارفع ملف التطبيق مع رقم الإصدار الجديد");
  if (isNewApk && compareVersions(latest, original.getString("latest_apk_version")) < 0) throw new BadRequestError("لا يمكن نشر إصدار أقدم من المنشور");
  if (original.getString("apk") !== "" && record.getString("apk") === "" && !isNewApk) throw new BadRequestError("لا يمكن حذف ملف التطبيق المنشور");
  let entries;
  try {
    entries = JSON.parse(record.getString("changelog") || "[]");
  } catch (_) {
    throw new BadRequestError("سجل التغييرات غير صالح");
  }
  if (!Array.isArray(entries) || entries.length > MAX_ENTRIES || !entries.every(isEntry)) throw new BadRequestError("سجل التغييرات غير صالح");
  if (new Set(entries.map((entry) => entry.version)).size !== entries.length) throw new BadRequestError("رقم إصدار مكرر في سجل التغييرات");
  if (isNewApk && !entries.some((entry) => entry.version === latest)) throw new BadRequestError("أضف ما تغيّر في هذا الإصدار إلى سجل التغييرات");
};

const siteUrl = (app) => app.settings().meta.appURL.replace(/\/+$/, "");

const newestFirst = (entries) => entries
  .filter((entry) => parseVersion(entry.version) !== null)
  .sort((a, b) => compareVersions(b.version, a.version))
  .map((entry) => ({ version: entry.version, date: entry.date, changes: entry.changes }));

const configView = (app, callerVersion) => {
  if (callerVersion !== null && parseVersion(callerVersion) === null) throw new BadRequestError("رقم الإصدار غير صالح");
  const record = app.findRecordById("app_config", CONFIG_ID);
  const latest = record.getString("latest_apk_version");
  const min = record.getString("min_supported_apk_version");
  const apk = record.getString("apk");
  const site = siteUrl(app);
  return {
    latest_apk_version: latest,
    min_supported_apk_version: min,
    update: updateFor(callerVersion, { latest, min, hasApk: apk !== "" }),
    download_url: `${site}/app`,
    apk_url: apk === "" ? null : `${site}/api/files/app_config/${CONFIG_ID}/${encodeURIComponent(apk)}`,
    changelog: newestFirst(readChangelog(record)).filter((entry) => callerVersion === null || compareVersions(entry.version, callerVersion) > 0),
  };
};

const escape = (text) => String(text)
  .replace(/&/g, "&amp;")
  .replace(/</g, "&lt;")
  .replace(/>/g, "&gt;")
  .replace(/"/g, "&quot;")
  .replace(/'/g, "&#39;");

const downloadPage = (app) => {
  const config = configView(app, null);
  const notes = config.changelog.map((entry) => `
    <section><h3 dir="ltr">${escape(entry.version)}</h3><ul>${entry.changes.map((change) => `<li>${escape(change)}</li>`).join("")}</ul></section>`).join("");
  const action = config.apk_url === null
    ? `<p class="muted">لا يوجد ملف للتحميل بعد</p>`
    : `<a class="button" href="${escape(config.apk_url.replace(siteUrl(app), ""))}" download>تحميل الإصدار ${escape(config.latest_apk_version)}</a>`;
  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>مصحف التثبيت · تحميل التطبيق</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'%3E%3Crect width='1024' height='1024' rx='224' fill='%23fff'/%3E%3Cg fill='none' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M512 326 Q372 238 184 274 V716 Q368 680 512 766 Q656 680 840 716 V274 Q652 238 512 326 Z' stroke='%23747474' stroke-width='48'/%3E%3Cpath d='M594 512 Q674 474 760 482' stroke='%23171717' stroke-width='40'/%3E%3C/g%3E%3C/svg%3E">
<style>
:root{--bg:#f4f4f2;--card:#fff;--text:#1c1c1c;--muted:#666;--line:#e4e4e0;--accent:#1c1c1c;--on-accent:#fff}
@media (prefers-color-scheme:dark){:root{--bg:#111;--card:#1b1b1b;--text:#ececec;--muted:#a3a3a3;--line:#2c2c2c;--accent:#ececec;--on-accent:#111}}
*{box-sizing:border-box}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif;background:var(--bg);color:var(--text);line-height:1.8}
main{max-width:480px;margin:0 auto;padding:40px 16px 48px}
.hero{background:var(--card);border:1px solid var(--line);border-radius:24px;padding:32px 24px 24px;text-align:center;box-shadow:0 8px 32px rgba(0,0,0,.06)}
.icon{display:block;width:104px;height:104px;margin:0 auto 16px;border-radius:24px;box-shadow:0 4px 16px rgba(0,0,0,.14);overflow:hidden}
h1{font-size:28px;margin:0 0 8px;letter-spacing:0}
.hero p{margin:0 0 16px;color:var(--muted);font-size:15.5px}
.version{display:inline-block;font-size:13px;color:var(--muted);border:1px solid var(--line);border-radius:999px;padding:2px 12px}
.button{display:block;text-align:center;background:var(--accent);color:var(--on-accent);text-decoration:none;padding:15px;border-radius:14px;font-weight:700;font-size:17px;margin:20px 0 4px}
.button:hover{opacity:.9}
.button.secondary{background:transparent;color:var(--text);border:1px solid var(--line);margin-top:8px}
.note{font-size:13px;color:var(--muted);margin:8px 0 0}
.muted{color:var(--muted)}
.notes{margin-top:24px;background:var(--card);border:1px solid var(--line);border-radius:20px;padding:8px 24px 16px}
.notes h2{font-size:15px;color:var(--muted);margin:16px 0 0;font-weight:600}
section{border-top:1px solid var(--line);padding:12px 0 4px}
section:first-of-type{border-top:0}
h3{font-size:16px;margin:0 0 4px;text-align:start}
ul{margin:0;padding-inline-start:20px}
footer{text-align:center;font-size:13px;color:var(--muted);margin-top:24px}
footer a{color:inherit}
</style>
</head>
<body>
<main>
<div class="hero">
<svg class="icon" viewBox="0 0 1024 1024" role="img" aria-label="أيقونة مصحف التثبيت"><rect width="1024" height="1024" fill="#fff"/><g fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="M512 326 Q372 238 184 274 V716 Q368 680 512 766 Q656 680 840 716 V274 Q652 238 512 326 Z" stroke="#747474" stroke-width="48"/><path d="M512 326 V766" stroke="#747474" stroke-width="40"/><path d="M264 374 Q350 366 430 404 M264 482 Q350 474 430 512 M264 590 Q350 582 430 620 M594 404 Q674 366 760 374 M594 620 Q674 582 760 590" stroke="#a6a6a6" stroke-width="36"/><path d="M594 512 Q674 474 760 482" stroke="#171717" stroke-width="40"/></g></svg>
<h1>مصحف التثبيت</h1>
<p>مصحف التثبيت: مصحف المدينة (١٤٤١) بكلمات باهتة، تُظهر فيه الكلمات التي تنساها وتعلّمها لتراها كلما راجعت، مع ورد يومي لمراجعة المحفوظ والحفظ الجديد وإحصائيات، ومزامنة بين الهاتف والجهاز اللوحي والويب.</p>
<span class="version">آخر إصدار: <span dir="ltr">${escape(config.latest_apk_version)}</span> · أندرويد</span>
${action}
<a class="button secondary" href="https://t.me/thabit_mushaf">تحميل من تيليجرام</a>
<a class="button secondary" href="/">جرّبه في المتصفح مباشرة</a>
<p class="note">بلا حساب، وتسجيل الدخول اختياري لمزامنة علاماتك</p>
<a href="/tutorials">شروحات</a>
</div>
${notes === "" ? "" : `<div class="notes"><h2>ما الجديد</h2>${notes}</div>`}
<footer>تم التطوير من قبل أحمد جمعة زبادنة · <a href="https://ahmadjz.tech" dir="ltr">ahmadjz.tech</a></footer>
</main>
</body>
</html>`;
};

module.exports = { compareVersions, updateFor, validateConfig, configView, downloadPage };
