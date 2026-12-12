/// <reference path="../pb_data/types.d.ts" />
// Serve mushaf assets only through their dedicated no-store route, never a stale public copy.

routerAdd("GET", "/{path...}", (e) => {
  const parts = [];
  for (const part of e.request.pathValue("path").toLowerCase().split("/")) {
    if (part === "" || part === ".") continue;
    if (part === "..") parts.pop();
    else parts.push(part);
  }
  const path = parts.join("/");
  if (path === "api" || path.startsWith("api/") || path.startsWith("assets/assets")) {
    throw new NotFoundError();
  }
  e.response.header().set("Cache-Control", "no-cache");
  const fallback = path !== "assets" && !path.startsWith("assets/");
  return $apis.static(($os.getenv("MUSHAF_WEB_DIR") || "/pb/web") + "/public", fallback)(e);
});

routerAdd("GET", "/assets/assets/{path...}", (e) => {
  e.response.header().set("Cache-Control", "private, no-store");
  if (e.request.pathValue("path").split("/").some((part) => part === "..")) {
    throw new NotFoundError();
  }
  const root = ($os.getenv("MUSHAF_WEB_DIR") || "/pb/web") + "/private";
  let directory = root.startsWith("/") ? "/" : ".";
  let entry;
  // Check the configured root too: readDir(root) alone would follow a root link.
  for (const part of root.split("/")) {
    if (part === "" || part === ".") continue;
    if (part === "..") throw new NotFoundError();
    try { entry = $os.readDir(directory).find((file) => file.name() === part); }
    catch (_) { throw new NotFoundError(); }
    if (!entry || !entry.type().isDir()) throw new NotFoundError();
    directory += "/" + part;
  }
  entry = null;
  // DirEntry.Type does not follow links: refuse them before static opens the file.
  for (const part of e.request.pathValue("path").split("/")) {
    if (part === "" || part === ".") continue;
    try { entry = $os.readDir(directory).find((file) => file.name() === part); }
    catch (_) { throw new NotFoundError(); }
    if (!entry || (!entry.type().isRegular() && !entry.type().isDir())) {
      throw new NotFoundError();
    }
    directory += "/" + part;
  }
  // Serve files only, so static cannot follow an implicit index.html link.
  if (!entry || !entry.type().isRegular()) throw new NotFoundError();
  return $apis.static(root, false)(e);
});

routerAdd(
  "POST",
  "/api/mushaf/session",
  (e) => {
    e.response.header().set("Cache-Control", "no-store");
    const token = e.request.header.get("Authorization").replace(/^Bearer\s+/i, "");
    const secondsLeft = Math.floor($security.parseUnverifiedJWT(token).exp - Date.now() / 1000);
    if (secondsLeft <= 0) throw new UnauthorizedError("Sign in again.");
    e.setCookie(
      new Cookie({
        name: "mushaf_session",
        value: token,
        maxAge: secondsLeft,
        path: "/",
        secure: true,
        httpOnly: true,
        sameSite: 3,
      }),
    );
    return e.noContent(204);
  },
  $apis.requireAuth("users"),
);

routerAdd("DELETE", "/api/mushaf/session", (e) => {
  e.response.header().set("Cache-Control", "no-store");
  e.setCookie(
    new Cookie({ name: "mushaf_session", value: "", path: "/", maxAge: -1, secure: true, httpOnly: true, sameSite: 3 }),
  );
  return e.noContent(204);
});
