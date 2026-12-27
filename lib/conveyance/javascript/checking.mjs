// Finds which .js files of a project TypeScript checks, and what has it check them: a
// settings file of TypeScript's, such as jsconfig.json, or a script in package.json.

import { existsSync, readFileSync, readdirSync, realpathSync, statSync } from "node:fs";
import { dirname, join, sep } from "node:path";

// To TypeScript, the project is in this folder, and nothing is above it.
const HERE = "/project/";

const SETTINGS = /[jt]sconfig.*\.json$/i;
const MANIFEST = "package.json";
const PASSED_OVER = new Set(["node_modules", ".git"]);

// What TypeScript says of settings that extend others which it can't read. TypeScript
// 4.9 gives the last one when they extend several.
const UNREAD = new Set([5083, 6053, 5024]);

const SCRIPT = /--checkJs\b/i;

// What is in a folder, or nothing when it can't be read. The folders that comments are
// in have been read already.
const entriesOf = (folder) => {
  try {
    return readdirSync(folder, { withFileTypes: true });
  } catch {
    return [];
  }
};

// The settings files, by their paths from the root. People also keep them in a folder
// such as .config. A folder with a manifest is a project by itself.
const settingsIn = (root, folder = "") => {
  const entries = entriesOf(join(root, folder));
  if (folder && entries.some(({ name }) => name === MANIFEST)) return [];

  const [folders, files] = [true, false].map((wanted) => entries.filter((entry) => entry.isDirectory() === wanted).map(({ name }) => name).sort());
  return [
    ...files.filter((name) => SETTINGS.test(name)).map((name) => folder + name),
    ...folders.filter((name) => !PASSED_OVER.has(name)).flatMap((name) => settingsIn(root, `${folder}${name}/`)),
  ];
};

// The settings files in the folders above, by their paths from the root. They can cover
// the project, and Conveyance reads nothing there. What is above a repository isn't
// about the projects in it.
const settingsAbove = (folder, up = "../") => {
  const parent = dirname(folder);
  if (parent === folder || existsSync(join(folder, ".git"))) return [];

  const names = entriesOf(parent).map(({ name }) => name).filter((name) => SETTINGS.test(name)).sort();
  return [...names.map((name) => up + name), ...settingsAbove(parent, `${up}../`)];
};

// The project as TypeScript sees it while it reads settings. The files of the run are
// all that it lists, and it reads nothing outside the project.
const view = (root, paths) => {
  const onDisk = (path) => {
    if (!path.startsWith(HERE)) return undefined;

    try {
      const real = realpathSync(join(root, path.slice(HERE.length)));
      return real.startsWith(root + sep) ? real : undefined;
    } catch {
      return undefined;
    }
  };
  const is = (kind) => (path) => {
    const real = onDisk(path);
    return real !== undefined && statSync(real)[kind]();
  };
  const files = is("isFile");
  return {
    isFile: files,
    isFolder: is("isDirectory"),
    read: (path) => (files(path) ? readFileSync(onDisk(path), "utf8") : undefined),
    list: (folder) => {
      const start = `${folder}/`.replace(/\/+$/, "/");
      const below = paths.map((path) => HERE + path).filter((path) => path.startsWith(start)).map((path) => path.slice(start.length).split("/"));
      const names = (wanted) => [...new Set(below.filter((parts) => (parts.length > 1) === wanted).map(([name]) => name))].sort();
      return { files: names(false), directories: names(true) };
    },
  };
};

export default (folder, parseSettings) => {
  const root = realpathSync(folder);
  const settings = settingsIn(root);
  const above = settingsAbove(root);

  // For each of the paths that TypeScript checks, the file that has it do so, as
  // `checked`, or one that can, for all that Conveyance can read, as `unsure`. And the
  // paths where it reports what nothing uses, if it checks them.
  return (paths) => {
    const project = view(root, paths);
    const causes = new Map();
    const unused = new Set();
    const unknown = [];
    const unchecked = [];
    const check = (files, cause) => files.filter((path) => !causes.has(path)).forEach((path) => causes.set(path, cause));

    for (const file of settings) {
      if (project.read(HERE + file) === undefined) {
        unknown.push(file);
        continue;
      }

      const { fileNames, options, errors } = parseSettings(HERE + file, project);
      const covered = fileNames.map((name) => name.slice(HERE.length));
      if (options.checkJs) check(covered, { checked: file });
      else if (options.checkJs === false) unchecked.push(file.slice(0, file.lastIndexOf("/") + 1));
      else if (errors.some(({ code }) => UNREAD.has(code))) unknown.push(file);
      if (options.noUnusedLocals) covered.forEach((path) => unused.add(path));
    }
    if (SCRIPT.test(project.read(HERE + MANIFEST))) check(paths, { checked: MANIFEST });

    // What can't be read can have it check them, unless the project says that it doesn't.
    const open = paths.filter((path) => !unchecked.some((folder) => path.startsWith(folder)));
    for (const file of [...unknown, ...above]) check(open, { unsure: file });
    return { causes, unused };
  };
};
