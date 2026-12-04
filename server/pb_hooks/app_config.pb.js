/// <reference path="../pb_data/types.d.ts" />
routerAdd("GET", "/api/mushaf/config", (e) => {
  const version = e.request.url.query().get("version");
  e.response.header().set("Cache-Control", "no-store");
  return e.json(200, require(`${__hooks}/app_config.js`).configView(e.app, version === "" ? null : version));
});

routerAdd("GET", "/app", (e) => {
  e.response.header().set("Cache-Control", "no-cache");
  return e.html(200, require(`${__hooks}/app_config.js`).downloadPage(e.app));
});

routerAdd("GET", "/app/", (e) => {
  e.response.header().set("Cache-Control", "no-cache");
  return e.html(200, require(`${__hooks}/app_config.js`).downloadPage(e.app));
});

onRecordUpdateRequest((e) => {
  require(`${__hooks}/app_config.js`).validateConfig(e.record);
  e.next();
}, "app_config");
