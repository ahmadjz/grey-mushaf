const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ";
const duplicateMessage = "تعذّر إنشاء الحساب بهذا البريد. إن كان لك حساب فسجّل الدخول أو استخدم نسيت كلمة المرور.";
const invalidInvite = () => new BadRequestError("رمز الدعوة غير صالح أو انتهت صلاحيته أو استُخدم من قبل");
const ownerId = () => $os.getenv("MUSHAF_OWNER_USER_ID") || "";
const canInvite = (auth) => !!auth && auth.collection().name === "users" && auth.verified() &&
  ownerId() !== "" && auth.id === ownerId();

const createInvite = (e) => {
  if (!canInvite(e.auth)) throw new ForbiddenError("لا يمكنك إنشاء دعوات");
  const code = $security.randomStringWithAlphabet(20, alphabet);
  let expires;
  e.app.runInTransaction((txApp) => {
    const recent = txApp.findRecordsByFilter("invites", "created_by = {:owner} && created >= {:since}", "", 10, 0,
      {owner: e.auth.id, since: new Date(Date.now() - 3600000).toISOString().replace("T", " ")});
    if (recent.length >= 10) throw new TooManyRequestsError("بلغت حد الدعوات، حاول لاحقًا");
    const record = new Record(txApp.findCollectionByNameOrId("invites"));
    record.set("code_hash", $security.sha256(code));
    record.set("created_by", e.auth.id);
    record.set("expires_at", new Date(Date.now() + 604800000).toISOString());
    txApp.save(record);
    expires = new Date(new Date(record.getString("created")).getTime() + 604800000).toISOString();
    record.set("expires_at", expires);
    txApp.save(record);
  });
  e.response.header().set("Cache-Control", "no-store");
  return e.json(201, {code, expires_at: expires});
};

const signup = (e) => {
  const body = e.requestInfo().body;
  const code = typeof body.code === "string" ? body.code.trim().toUpperCase().replace(/[\s-]/g, "") : "";
  if (!ownerId() || !new RegExp(`^[${alphabet}]{20}$`).test(code)) throw invalidInvite();
  let user;
  e.app.runInTransaction((txApp) => {
    let invitation;
    try {
      invitation = txApp.findFirstRecordByFilter("invites", "code_hash = {:hash}", {hash: $security.sha256(code)});
    } catch (_) { throw invalidInvite(); }
    if (invitation.getString("created_by") !== ownerId() || invitation.getString("used_by") !== "" ||
        invitation.getString("used_at") !== "" || new Date(invitation.getString("expires_at")).getTime() <= Date.now()) {
      throw invalidInvite();
    }
    const address = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
    const name = typeof body.name === "string" ? body.name.trim() : "";
    if (!name || name.length > 255 || typeof body.password !== "string") throw new BadRequestError("تحقق من الاسم وكلمة المرور");
    const users = txApp.findCollectionByNameOrId("users");
    user = new Record(users);
    user.setEmail(address);
    try { users.fields.getByName("email").validateValue(e.request.context(), txApp, user); }
    catch (_) { throw new BadRequestError("البريد الإلكتروني غير صالح"); }
    const password = users.fields.getByName("password");
    const length = Array.from(body.password).length;
    // PocketBase's PasswordField uses rune length and defaults max=0 to 71.
    const max = password.max > 0 ? password.max : 71;
    if (length < password.min) throw new BadRequestError(`كلمة المرور يجب أن تكون ${password.min} أحرف على الأقل`);
    if (length > max) throw new BadRequestError(`كلمة المرور يجب ألا تتجاوز ${max} حرفًا`);
    const duplicate = txApp.findRecordsByFilter("users", "email = {:email}", "", 1, 0, {email: address});
    if (duplicate.length) throw new BadRequestError(duplicateMessage);
    user.set("name", name);
    user.setPassword(body.password);
    user.setVerified(false);
    // Validation errors propagate, rolling back both writes. No request fields are imported wholesale.
    try { txApp.save(user); } catch (_) { throw new BadRequestError(duplicateMessage); }
    const now = new Date().toISOString();
    const claim = txApp.db().newQuery(
      "UPDATE invites SET used_by = {:user}, used_at = {:now} WHERE id = {:id} AND used_by = '' AND used_at = '' AND expires_at > {:now}",
    ).bind({user: user.id, now: now.replace("T", " "), id: invitation.id}).execute();
    if (claim.rowsAffected() !== 1) throw invalidInvite();
  });
  let verificationSent = true;
  try { $mails.sendRecordVerification(e.app, user); }
  catch (_) {
    verificationSent = false;
    e.app.logger().error("Verification send failed after invite signup", "userId", user.id);
  }
  e.response.header().set("Cache-Control", "no-store");
  return e.json(201, {verificationSent});
};

const page = (e, reset) => {
  const nonce = $security.randomString(32);
  e.response.header().set("Cache-Control", "no-store");
  e.response.header().set("Referrer-Policy", "no-referrer");
  e.response.header().set("Content-Security-Policy", `default-src 'none'; script-src 'nonce-${nonce}'; style-src 'nonce-${nonce}'; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'`);
  const action = reset ? "confirm-password-reset" : "confirm-verification";
  const title = reset ? "تعيين كلمة المرور" : "تفعيل البريد الإلكتروني";
  return e.html(200, `<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title} · مصحف التثبيت</title>
<style nonce="${nonce}">body{font-family:system-ui,sans-serif;max-width:28rem;margin:4rem auto;padding:1rem;line-height:1.9;color:#222;background:#fafafa}input,button{box-sizing:border-box;width:100%;padding:.9rem;margin:.5rem 0;font:inherit}a{color:inherit}#message{white-space:pre-line}</style></head>
<body><h1>${title}</h1><p>مصحف التثبيت</p><form id="form">${reset ? '<label for="password">كلمة المرور الجديدة</label><input id="password" type="password" autocomplete="new-password" required dir="ltr"><label for="confirm">تأكيد كلمة المرور</label><input id="confirm" type="password" autocomplete="new-password" required dir="ltr">' : '<p>اضغط لتفعيل بريدك الإلكتروني، ثم ارجع إلى التطبيق وسجّل الدخول.</p>'}<button id="submit">${title}</button></form><p id="message" role="status" aria-live="polite"></p><a href="/">العودة لتسجيل الدخول</a>
<script nonce="${nonce}">
const token = location.hash.slice(1);
history.replaceState(null, '', location.pathname);
const form = document.getElementById('form'), message = document.getElementById('message'), button = document.getElementById('submit');
if (!token) { form.hidden = true; message.textContent = 'الرابط غير صالح. افتح الرابط الكامل من رسالة البريد.'; }
form.addEventListener('submit', async (event) => {
  event.preventDefault();
  const body = {token};
  ${reset ? "body.password = document.getElementById('password').value; body.passwordConfirm = document.getElementById('confirm').value; if (body.password !== body.passwordConfirm) { message.textContent = 'كلمتا المرور غير متطابقتين'; return; }" : ""}
  button.disabled = true;
  try {
    const response = await fetch('/api/collections/users/${action}', {method:'POST', credentials:'omit', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)});
    if (response.status === 204) { form.hidden = true; message.textContent = '${reset ? "تم تعيين كلمة المرور. ارجع إلى التطبيق وسجّل الدخول." : "تم تفعيل بريدك الإلكتروني. ارجع إلى التطبيق وسجّل الدخول."}'; }
    else { message.textContent = response.status === 429 ? 'طلبات كثيرة. حاول لاحقًا.' : '${reset ? "الرابط غير صالح أو منتهي الصلاحية، أو كلمة المرور غير مقبولة. اطلب رابطًا جديدًا من نسيت كلمة المرور." : "الرابط غير صالح أو منتهي الصلاحية. أعد إرسال رسالة التفعيل من التطبيق."}'; button.disabled = false; }
  } catch (_) { message.textContent = 'تعذر الاتصال. حاول مجددًا.'; button.disabled = false; }
});
</script></body></html>`);
};

module.exports = {canInvite, createInvite, signup, page};
