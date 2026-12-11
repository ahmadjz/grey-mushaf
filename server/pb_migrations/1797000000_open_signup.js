/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  // Refuse even expired/used records, before changing users, settings or collections.
  const invites = app.findCollectionByNameOrId("invites");
  if (app.findRecordsByFilter(invites.id, "", "", 1, 0).length !== 0) {
    throw new Error("Open signup refuses to delete any invite records; an owner decision is required");
  }
  app.delete(invites);
  const users = app.findCollectionByNameOrId("users");
  users.authRule = "";
  users.verificationTemplate.body = users.verificationTemplate.body.replace(
    "بعد التفعيل، ارجع إلى التطبيق وسجّل الدخول.",
    "تأكيد البريد اختياري. يمكنك تسجيل الدخول والقراءة والمزامنة الآن.",
  );
  app.save(users);
  const settings = app.settings();
  settings.rateLimits.rules = settings.rateLimits.rules.filter((rule) => rule.label !== "POST /api/mushaf/invites");
  app.save(settings);
}, () => {
  throw new Error("Open signup requires a forward recovery plan; automatic rollback is refused");
});
