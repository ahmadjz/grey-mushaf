/// <reference path="../pb_data/types.d.ts" />
const uuidPattern =
  "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$";
const own = "user = @request.auth.id";
const ownCreate =
  '@request.auth.id != "" && @request.auth.collectionName = "users" && @request.body.user = @request.auth.id';

const actionCollection = (users, name, fields, createCheck) =>
  new Collection({
    type: "base",
    name,
    listRule: own,
    viewRule: own,
    createRule: createCheck ? `${ownCreate} && (${createCheck})` : ownCreate,
    updateRule: null,
    deleteRule: null,
    fields: [
      {
        name: "user",
        type: "relation",
        required: true,
        collectionId: users.id,
        cascadeDelete: true,
        maxSelect: 1,
      },
      { name: "uuid", type: "text", required: true, pattern: uuidPattern },
      { name: "device", type: "text", required: true, pattern: uuidPattern },
      { name: "created_at", type: "number", onlyInt: true, min: 0 },
      { name: "seq", type: "number", onlyInt: true, min: 0 },
      ...fields,
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
    ],
    indexes: [
      `CREATE UNIQUE INDEX idx_${name}_uuid ON ${name} (user, uuid)`,
      `CREATE UNIQUE INDEX idx_${name}_seq ON ${name} (user, seq)`,
    ],
  });

migrate(
  (app) => {
    const users = app.findCollectionByNameOrId("users");
    for (const name of ["plan_actions", "day_log_actions"]) {
      app.save(actionCollection(users, name, [
        {name: "kind", type: "select", required: true, maxSelect: 1,
          values: name === "plan_actions" ? ["review", "hifz"] : ["review", "hifz", "recent"]},
        ...(name === "day_log_actions" ? [{name: "date", type: "text", required: true, pattern: "^\\d{4}-\\d{2}-\\d{2}$"}] : []),
        {name: "data", type: "json", required: true, maxSize: 32768},
      ]));
    }
    const settings = app.settings();
    settings.rateLimits.rules = [...settings.rateLimits.rules,
      ...["plan_actions", "day_log_actions"].map((name) => ({
        label: `${name}:create`, maxRequests: 300, duration: 10, audience: "@auth",
      }))];
    app.save(settings);
  },
  (app) => {
    for (const name of ["day_log_actions", "plan_actions"]) app.delete(app.findCollectionByNameOrId(name));
    const settings = app.settings();
    settings.rateLimits.rules = settings.rateLimits.rules.filter((r) => !["plan_actions:create", "day_log_actions:create"].includes(r.label));
    app.save(settings);
  },
);
