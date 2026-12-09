/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const users = app.findCollectionByNameOrId("users");
  users.createRule = null;
  users.deleteRule = null;
  users.verificationTemplate = {
    subject: "تفعيل بريدك في مصحف التثبيت",
    body: '<div lang="ar" dir="rtl" style="text-align:right"><p>مرحبًا بك في مصحف التثبيت.</p><p><a class="btn" href="{APP_URL}/auth/verify#{TOKEN}">تفعيل البريد الإلكتروني</a></p><p>بعد التفعيل، ارجع إلى التطبيق وسجّل الدخول.</p><p>تحقق من مجلد الرسائل غير المرغوب فيها إذا لم تصلك رسائلنا.</p><p>إن لم تطلب إنشاء الحساب، فتجاهل هذه الرسالة.</p></div>',
  };
  users.resetPasswordTemplate = {
    subject: "استعادة كلمة المرور في مصحف التثبيت",
    body: '<div lang="ar" dir="rtl" style="text-align:right"><p>لتعيين كلمة مرور جديدة:</p><p><a class="btn" href="{APP_URL}/auth/reset-password#{TOKEN}">تعيين كلمة المرور</a></p><p>تحقق من مجلد الرسائل غير المرغوب فيها إذا لم تصلك رسائلنا.</p><p>إن لم تطلب استعادة كلمة المرور، فتجاهل هذه الرسالة.</p></div>',
  };
  app.save(users);
  app.save(new Collection({
    type: "base", name: "invites",
    listRule: null, viewRule: null, createRule: null, updateRule: null, deleteRule: null,
    fields: [
      {name: "code_hash", type: "text", required: true, pattern: "^[a-f0-9]{64}$", hidden: true},
      {name: "created_by", type: "relation", required: true, collectionId: users.id, maxSelect: 1},
      {name: "expires_at", type: "date", required: true},
      {name: "used_at", type: "date"},
      {name: "used_by", type: "relation", collectionId: users.id, maxSelect: 1},
      {name: "created", type: "autodate", onCreate: true, onUpdate: false},
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_invites_code ON invites (code_hash)",
      "CREATE INDEX idx_invites_creator_created ON invites (created_by, created)",
    ],
  }));
  const settings = app.settings();
  settings.meta.appName = "مصحف التثبيت";
  const limits = [
    ["POST /api/mushaf/signup", 10, 600],
    ["POST /api/mushaf/invites", 10, 3600],
    ["users:requestVerification", 10, 600],
    ["users:requestPasswordReset", 10, 600],
    ["users:confirmVerification", 30, 600],
    ["users:confirmPasswordReset", 30, 600],
  ];
  settings.rateLimits.enabled = true;
  settings.rateLimits.rules = [...settings.rateLimits.rules,
    ...limits.map(([label, maxRequests, duration]) => ({label, maxRequests, duration, audience: ""}))];
  app.save(settings);
}, () => {
  // Auth settings and consumed invites must not silently revert or disappear.
  throw new Error("Invite signup migration requires an explicit recovery plan to roll back");
});
