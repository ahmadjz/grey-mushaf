/// <reference path="../pb_data/types.d.ts" />
routerAdd("GET", "/api/mushaf/account-capabilities", (e) => {
  e.response.header().set("Cache-Control", "no-store");
  return e.json(200, {canInvite: require(`${__hooks}/account.js`).canInvite(e.auth)});
}, $apis.requireAuth("users"));
routerAdd("POST", "/api/mushaf/invites", (e) => require(`${__hooks}/account.js`).createInvite(e), $apis.requireAuth("users"));
routerAdd("POST", "/api/mushaf/signup", (e) => require(`${__hooks}/account.js`).signup(e), $apis.bodyLimit(4096));
routerAdd("GET", "/auth/verify", (e) => require(`${__hooks}/account.js`).page(e, false));
routerAdd("GET", "/auth/reset-password", (e) => require(`${__hooks}/account.js`).page(e, true));
