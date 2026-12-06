/// <reference path="../pb_data/types.d.ts" />
// Add the optional third plan without changing the existing immutable actions.
migrate((app) => {
  for (const name of ["plan_actions", "day_log_actions"]) {
    const collection = app.findCollectionByNameOrId(name);
    const field = collection.fields.getByName("kind");
    field.values = [...field.values, "quick"];
    app.save(collection);
  }
}, (app) => {
  // Refuse rollback once quick records exist, rather than silently losing data.
  for (const name of ["plan_actions", "day_log_actions"]) {
    if (app.findRecordsByFilter(name, 'kind = "quick"', "", 1).length) {
      throw new Error("Cannot remove quick kind while quick actions exist");
    }
  }
  for (const name of ["plan_actions", "day_log_actions"]) {
    const collection = app.findCollectionByNameOrId(name);
    const field = collection.fields.getByName("kind");
    field.values = field.values.filter((value) => value !== "quick");
    app.save(collection);
  }
});
