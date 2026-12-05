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
    <section><h2 dir="ltr">${escape(entry.version)}</h2><ul>${entry.changes.map((change) => `<li>${escape(change)}</li>`).join("")}</ul></section>`).join("");
  const action = config.apk_url === null
    ? `<p class="muted">لا يوجد ملف للتحميل بعد</p>`
    : `<a class="button" href="${escape(config.apk_url.replace(siteUrl(app), ""))}" download>تحميل الإصدار ${escape(config.latest_apk_version)}</a>`;
  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>مصحف التثبيت · تحميل التطبيق</title>
<style>
body{margin:0;font-family:system-ui,sans-serif;background:#f5f5f5;color:#222;line-height:1.75}
main{max-width:448px;margin:0 auto;padding:32px 16px}
h1{font-size:24px;margin:0 0 4px}
h2{font-size:17px;margin:24px 0 4px;text-align:end}
.muted{color:#666}
.button{display:block;text-align:center;background:#444;color:#fff;text-decoration:none;padding:14px;border-radius:12px;font-weight:700;margin:24px 0}
ul{margin:0;padding-inline-start:20px}
@media (prefers-color-scheme:dark){body{background:#121212;color:#eee}.muted{color:#aaa}.button{background:#ddd;color:#111}}
</style>
</head>
<body>
<main>
<h1>مصحف التثبيت</h1>
<p>مصحف التثبيت: مصحف المدينة (١٤٤١) بكلمات باهتة، تُظهر فيه الكلمات التي تنساها وتعلّمها لتراها كلما راجعت، مع ورد يومي لمراجعة المحفوظ والحفظ الجديد وإحصائيات، ومزامنة بين الهاتف والجهاز اللوحي والويب.</p>
<p class="muted">آخر إصدار: <span dir="ltr">${escape(config.latest_apk_version)}</span></p>
${action}
${notes}
</main>
</body>
</html>`;
};

module.exports = { compareVersions, updateFor, validateConfig, configView, downloadPage };
