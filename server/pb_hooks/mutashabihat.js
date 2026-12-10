// An explicit allowlist keeps staging, private mushaf assets and the SPA out of this API.
const root = () => ($os.getenv("MUSHAF_WEB_DIR") || "/pb/web") + "/mutashabihat";
const version = (value) => /^[1-9][0-9]{0,9}$/.test(value) && Number(value) <= 2147483647;
const regularPath = (path) => {
  const parts = path.split("/").filter(Boolean);
  let parent = "/";
  for (let i = 0; i < parts.length; i++) {
    const part = parts[i];
    if (part === "." || part === "..") return false;
    const entry = $os.readDir(parent).find((file) => file.name() === part);
    if (!entry || !(i === parts.length - 1 ? entry.type().isRegular() : entry.type().isDir())) return false;
    parent += part + "/";
  }
  return true;
};
const serve = (e) => {
  const path = e.request.pathValue("path");
  const match = /^releases\/([1-9][0-9]{0,9})\/mutashabihat\.json$/.exec(path);
  if (path !== "version.json" && (!match || !version(match[1]))) throw new NotFoundError();
  const directory = root();
  try {
    if (!regularPath(directory + "/" + path)) throw new Error("Invalid file path");
  } catch (_) { throw new NotFoundError(); }
  e.response.header().set("Content-Type", "application/json");
  e.response.header().set("X-Content-Type-Options", "nosniff");
  e.response.header().set("Cache-Control", path === "version.json" ? "no-store" : "public, max-age=31536000, immutable");
  return $apis.static(directory, false)(e);
};
module.exports = { serve };
