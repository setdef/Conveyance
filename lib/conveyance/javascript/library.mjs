// Reads files with TypeScript up to 6, whose API is a JavaScript library. What
// `parse` returns is all that reader.mjs asks of a version, besides `ts`, which
// has the functions and constants that are about the syntax alone. checking.mjs
// asks for `parseSettings`.

import { createRequire } from "node:module";
import { join } from "node:path";
import { compileFunction } from "node:vm";
import utilities from "./utilities.mjs";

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

  // The members of a type that can be one of several, or the type.
  const membersOf = (type) => (type.isUnion() ? type.types.flatMap(membersOf) : [type]);
  const UTILITIES = "/utilities.d.ts";

  const parse = (path, text) => {
    const beside = utilities(path, text);
    const texts = new Map([[path, text], ...(beside ? [[UTILITIES, beside]] : [])]);
    const file = ts.createSourceFile(path, text, ts.ScriptTarget.ESNext, true);
    const program = ts.createProgram([...texts.keys()], options, {
      getSourceFile: (name) => (name === path ? file : texts.has(name) ? ts.createSourceFile(name, texts.get(name), ts.ScriptTarget.ESNext, true) : undefined),
      fileExists: (name) => texts.has(name),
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
      typeAt: (node) => checker.getTypeAtLocation(node),
      typeOf: (symbol) => checker.getTypeOfSymbolAtLocation(symbol, file),
      described: (type) => {
        const types = membersOf(type);
        const makers = types.flatMap((each) => each.getConstructSignatures());
        return {
          properties: types.flatMap((each) => each.getProperties()),
          instance: makers.flatMap((each) => membersOf(each.getReturnType())).flatMap((each) => each.getProperties()),
          makers: makers.map((each) => each.declaration).filter(Boolean),
          foreign: types.some((each) => each.flags & ts.TypeFlags.Any),
          symbols: types.map((each) => each.symbol),
        };
      },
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
