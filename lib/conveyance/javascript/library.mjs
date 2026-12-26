// Reads files with TypeScript up to 6, whose API is a JavaScript library. What
// `parse` returns is all that reader.mjs asks of a version, besides `ts`, which
// has the functions and constants that are about the syntax alone.

import { createRequire } from "node:module";

export default (folder) => {
  const ts = createRequire(import.meta.url)(folder);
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

  return { ts, parse };
};
