/// <reference path="../pb_data/types.d.ts" />
// Reject malformed payloads before immutable actions enter the sync history.
onRecordValidate((e) => {
  const r = e.record;
  const d = JSON.parse(r.getString("data"));
  const kind = r.getString("kind");
  const integer = (n, min, max) => Number.isInteger(n) && n >= min && n <= max;
  const page = (n) => integer(n, 1, 604);
  const location = (v) => typeof v === "string" && /^\d{1,3}:\d{1,3}:\d{1,3}$/.test(v) && v.split(":").every((n) => Number(n) > 0) && Number(v.split(":")[0]) <= 114;
  const isDate = (v) => typeof v === "string" && /^\d{4}-\d{2}-\d{2}$/.test(v) && !isNaN(new Date(v).getTime()) && new Date(v).toISOString().slice(0, 10) === v;
  const start = (v) => !["start", "startDate", "startAt"].some((k) => k in v) || (page(v.start) && isDate(v.startDate) && Number.isInteger(v.startAt) && v.startAt >= 0);
  let valid = d && typeof d === "object" && !Array.isArray(d);
  if (valid && r.collection().name === "plan_actions" && "removed" in d) {
    valid = Object.keys(d).length === 1 && d.removed === true && (kind === "review" || kind === "hifz" || kind === "quick");
  } else if (valid && r.collection().name === "plan_actions") {
    valid = Array.isArray(d.ranges) && d.ranges.length > 0 && d.ranges.every((a) => Array.isArray(a) && a.length === 2 && page(a[0]) && page(a[1]) && a[0] <= a[1]);
    valid = valid && ((kind === "review" || kind === "quick")
      ? integer(d.amount, 1, 604) && integer(d.days, 1, 7) && start(d)
      : kind === "hifz" && ["page", "half", "quarter", "ayah", "twoAyahs"].includes(d.unit) && integer(d.recent, 0, 604) && (!("days" in d) || integer(d.days, 1, 7)));
  } else if (valid) {
    const date = r.getString("date");
    const parsed = new Date(date);
    valid = /^\d{4}-\d{2}-\d{2}$/.test(date) && !isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === date;
    if (kind === "review" || kind === "quick") valid = valid && Array.isArray(d.pages) && d.pages.length > 0 && d.pages.every(page) && (!("at" in d) || Number.isInteger(d.at));
    else if (kind === "recent") valid = valid && typeof d.done === "boolean";
    else if (kind === "hifz") {
      valid = valid && location(d.start) && location(d.end);
      if (valid) {
        const a = d.start.split(":").map(Number), b = d.end.split(":").map(Number);
        const first = a.findIndex((n, i) => n !== b[i]);
        valid = first === -1 || a[first] < b[first];
      }
    } else valid = false;
  }
  if (!valid) throw new ValidationError("data", "Invalid planner action");
  e.next();
}, "plan_actions", "day_log_actions");
