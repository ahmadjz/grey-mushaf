/// <reference path="../pb_data/types.d.ts" />
routerAdd("GET", "/tutorials", (e) => require(`${__hooks}/tutorials.js`).page(e));
routerAdd("GET", "/tutorials/", (e) => require(`${__hooks}/tutorials.js`).page(e));
routerAdd("GET", "/tutorials/videos/{path...}", (e) => require(`${__hooks}/tutorials.js`).video(e));
routerAdd("HEAD", "/tutorials/videos/{path...}", (e) => require(`${__hooks}/tutorials.js`).video(e));
