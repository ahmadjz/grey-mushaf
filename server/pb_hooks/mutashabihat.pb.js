/// <reference path="../pb_data/types.d.ts" />
routerAdd("GET", "/datasets/mutashabihat/{path...}", (e) => require(`${__hooks}/mutashabihat.js`).serve(e));
routerAdd("HEAD", "/datasets/mutashabihat/{path...}", (e) => require(`${__hooks}/mutashabihat.js`).serve(e));
