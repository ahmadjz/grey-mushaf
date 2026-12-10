const directory = () => ($os.getenv("MUSHAF_WEB_DIR") || "/pb/web") + "/tutorials";
const escape = (value) => String(value).replace(/&/g, "&amp;").replace(/</g, "&lt;")
  .replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");

// Read on every request: publishing the list never needs a hook/app restart.
const entries = () => {
  const dir = directory();
  const list = JSON.parse(toString($os.readFile(dir + "/manifest.json")));
  if (!Array.isArray(list)) throw new Error("Invalid tutorials list");
  const files = new Map($os.readDir(dir).map((file) => [file.name(), file]));
  const seen = new Set();
  for (const entry of list) {
    if (!entry || typeof entry.file !== "string" ||
        !/^[a-z0-9][a-z0-9-]{0,99}\.mp4$/.test(entry.file) || seen.has(entry.file)) {
      throw new Error("Invalid tutorial filename");
    }
    seen.add(entry.file);
    for (const [field, limit] of [["title", 160], ["description", 600]]) {
      if (typeof entry[field] !== "string" || !entry[field].trim() ||
          entry[field].length > limit || /[٠-٩۰-۹]/.test(entry[field])) {
        throw new Error("Invalid tutorial text");
      }
    }
    const file = files.get(entry.file);
    // DirEntry.Type does not follow symlinks. Zero means a regular file.
    if (!file || !file.type().isRegular()) {
      throw new Error("Invalid tutorial file: " + entry.file);
    }
  }
  return list;
};

const unavailable = (e) => e.html(503, '<!doctype html><html lang="ar" dir="rtl"><meta charset="utf-8"><title>شروحات</title><p>تعذر تحميل الشروحات. حاول مجددًا لاحقًا.</p></html>');

const page = (e) => {
  e.response.header().set("Cache-Control", "no-cache");
  let list;
  try { list = entries(); } catch (error) {
    console.warn("Tutorials list unavailable:", String(error));
    return unavailable(e);
  }
  const cards = list.map((entry) => {
    const url = "/tutorials/videos/" + entry.file;
    return `<article><h2>${escape(entry.title)}</h2><p>${escape(entry.description)}</p>
<video controls playsinline preload="none" aria-label="${escape(entry.title)}"><source src="${url}" type="video/mp4">متصفحك لا يدعم عرض الفيديو. يمكنك تحميله أدناه.</video>
<a class="button" href="${url}?download=1" download="${entry.file}">تحميل الفيديو</a></article>`;
  }).join("\n");
  return e.html(200, `<!doctype html>
<html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>مصحف التثبيت · شروحات</title><style>
:root{color-scheme:light dark;--bg:#f4f4f2;--card:#fff;--text:#1c1c1c;--muted:#666;--line:#e4e4e0}
@media(prefers-color-scheme:dark){:root{--bg:#111;--card:#1b1b1b;--text:#ececec;--muted:#aaa;--line:#333}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:16px/1.8 system-ui,Tahoma,sans-serif}
main{max-width:640px;margin:auto;padding:24px 16px 48px}h1{margin:12px 0}h2{font-size:21px;margin:0}p{color:var(--muted)}
article{background:var(--card);border:1px solid var(--line);border-radius:20px;padding:20px;margin:20px 0}
video{display:block;width:100%;max-height:70vh;aspect-ratio:860/1864;background:#000;object-fit:contain;margin:16px auto}
a{color:inherit}.button{display:block;text-align:center;padding:12px;border:1px solid var(--line);border-radius:12px;font-weight:700;text-decoration:none}
</style></head><body><main><a href="/app">تحميل التطبيق</a><h1>شروحات</h1>
<p>تعلّم استخدام مصحف التثبيت خطوةً خطوةً. يمكنك مشاهدة الفيديو أو تحميله للمشاهدة لاحقًا.</p>
${cards || '<p>ستُضاف الشروحات قريبًا.</p>'}</main></body></html>`);
};

const video = (e) => {
  const filename = e.request.pathValue("path");
  if (!/^[a-z0-9][a-z0-9-]{0,99}\.mp4$/.test(filename)) throw new NotFoundError();
  let list;
  try { list = entries(); } catch (error) {
    console.warn("Tutorials list unavailable:", String(error));
    return unavailable(e);
  }
  if (!list.some((entry) => entry.file === filename)) throw new NotFoundError();
  e.response.header().set("Content-Type", "video/mp4");
  e.response.header().set("X-Content-Type-Options", "nosniff");
  e.response.header().set("Cache-Control", "no-cache");
  if (e.request.url.query().get("download") === "1") {
    e.response.header().set("Content-Disposition", `attachment; filename="${filename}"`);
  }
  // The explicit static route streams files and handles HEAD and byte ranges.
  return $apis.static(directory(), false)(e);
};

module.exports = { page, video };
