// node tasks/npm_registry.cjs ROUTES
//
// An npm registry on this computer alone, which serves the files that the JSON
// file ROUTES names for each path, and can't be published to. It prints its
// port, and stops when its input ends.

const fs = require("node:fs");
const http = require("node:http");

const server = http.createServer((request, response) => {
  const route = decodeURIComponent(request.url.split("?")[0]).slice(1);
  const routes = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
  if (request.method !== "GET" || !Object.hasOwn(routes, route)) {
    response.writeHead(404, { "content-type": "application/json" });
    response.end('{"error":"not found"}');
    return;
  }
  response.end(fs.readFileSync(routes[route]));
});

server.listen(0, "127.0.0.1", () => console.log(server.address().port));
process.stdin.on("end", () => process.exit()).resume();
