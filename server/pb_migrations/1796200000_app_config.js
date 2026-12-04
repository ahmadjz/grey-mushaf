/// <reference path="../pb_data/types.d.ts" />
const CONFIG_ID = "appconfig000001";
const VERSION_PATTERN = "^\\d{1,4}\\.\\d{1,4}\\.\\d{1,4}$";

migrate(
  (app) => {
    const config = new Collection({
      type: "base",
      name: "app_config",
      listRule: null,
      viewRule: "",
      createRule: null,
      updateRule: null,
      deleteRule: null,
      fields: [
        { name: "latest_apk_version", type: "text", required: true, pattern: VERSION_PATTERN, max: 14 },
        { name: "min_supported_apk_version", type: "text", required: true, pattern: VERSION_PATTERN, max: 14 },
        { name: "changelog", type: "json", maxSize: 200000 },
        { name: "apk", type: "file", maxSelect: 1, maxSize: 157286400 },
        { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
      ],
    });
    app.save(config);
    const record = new Record(config);
    record.id = CONFIG_ID;
    record.set("latest_apk_version", "1.0.0");
    record.set("min_supported_apk_version", "1.0.0");
    record.set("changelog", []);
    app.save(record);
  },
  (app) => {
    app.delete(app.findCollectionByNameOrId("app_config"));
  },
);
