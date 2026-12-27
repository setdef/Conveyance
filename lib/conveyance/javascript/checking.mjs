// Finds which .js files of a project TypeScript checks, and what has it check them: a
// settings file of TypeScript's, such as jsconfig.json, or a script in package.json.

import { readFileSync, readdirSync, realpathSync, statSync } from "node:fs";
import { join, sep } from "node:path";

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

  // For each of the paths that TypeScript checks, the file that has it do so.
  return (paths) => {
    const project = view(root, paths);
    const checkedBy = (file) => {
      if (project.read(HERE + file) === undefined) return paths;

      const { fileNames, options, errors } = parseSettings(HERE + file, project);
      if (options.checkJs) return fileNames.map((name) => name.slice(HERE.length));

      // What can't be read can have it check them.
      return options.checkJs === undefined && errors.some(({ code }) => UNREAD.has(code)) ? paths : [];
    };
    const causes = settings.map((file) => [file, checkedBy(file)]);
    if (SCRIPT.test(project.read(HERE + MANIFEST))) causes.push([MANIFEST, paths]);
    return new Map(causes.reverse().flatMap(([cause, files]) => files.map((path) => [path, cause])));
  };
};
