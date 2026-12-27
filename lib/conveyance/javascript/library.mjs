// Reads files with TypeScript up to 6, whose API is a JavaScript library. What
// `parse` returns is all that reader.mjs asks of a version, besides `ts`, which
// has the functions and constants that are about the syntax alone. checking.mjs
// asks for `parseSettings`.

import { createRequire } from "node:module";
import { join } from "node:path";
import { compileFunction } from "node:vm";

const require = createRequire(import.meta.url);

// The library from its text, for one that isn't in a file of its own.
const run = (text, folder) => {
  const module = { exports: {} };
  const filename = join(folder, "lib", "typescript.js");
  compileFunction(text, ["exports", "require", "module", "__filename"], { filename })(module.exports, require, module, filename);
  return module.exports;
};

export default ({ folder, library }) => {
  const ts = library === null ? require(folder) : run(library, folder);
  // Each file is a program by itself, so that two scripts don't share their
  // globals, and nothing is looked for on the disk.
  const options = {
    allowJs: true, noLib: true, noResolve: true, types: [], target: ts.ScriptTarget.ESNext, module: ts.ModuleKind.ESNext,
  };

  const parse = (path, text) => {
    const file = ts.createSourceFile(path, text, ts.ScriptTarget.ESNext, true);
    const program = ts.createProgram([path], options, {
      getSourceFile: (name) => (name === path ? file : undefined),
      fileExists: (name) => name === path,
      readFile: () => undefined,
      writeFile: () => undefined,
      getDefaultLibFileName: () => "",
      getCurrentDirectory: () => "",
      getCanonicalFileName: (name) => name,
      useCaseSensitiveFileNames: () => true,
      getNewLine: () => "\n",
    });
    const checker = program.getTypeChecker();
    const symbolAt = (name) => (ts.isShorthandPropertyAssignment(name.parent) ? checker.getShorthandAssignmentValueSymbol(name.parent) : checker.getSymbolAtLocation(name));

    return {
      file,
      // Whether a comment at the top has TypeScript check the file, or not check it.
      directive: file.checkJsDirective?.enabled,
      mistakes: program.getSyntacticDiagnostics(file).map(({ start, messageText }) => ({ start, message: ts.flattenDiagnosticMessageText(messageText, " ") })),
      startOf: (comment) => comment.getStart(file),
      // The checker's getSymbolAtLocation gives nothing for a CommonJS module.
      symbolOf: (node) => node.symbol,
      symbolsInScope: (meaning) => checker.getSymbolsInScope(file, meaning),
      // In `{ pay }`, the name is that of a property too. These are what it is the
      // value of.
      symbolsAt: (names) => names.map(symbolAt),
      aliased: (symbol) => checker.getAliasedSymbol(symbol),
      properties: (node) => checker.getTypeAtLocation(node).getProperties(),
      called: (calls) => calls.map((call) => checker.getResolvedSignature(call)?.declaration),
    };
  };

  const parseSettings = (path, project) => ts.getParsedCommandLineOfConfigFile(path, {}, {
    fileExists: project.isFile,
    readFile: project.read,
    directoryExists: project.isFolder,
    readDirectory: (folder, extensions, excludes, includes, depth) => ts.matchFiles(folder, extensions, excludes, includes, true, "/", depth, project.list, (each) => each),
    getCurrentDirectory: () => "/",
    useCaseSensitiveFileNames: true,
  });

  return { ts, parse, parseSettings };
};
