// Reads files with TypeScript 7 or later, a program that its JavaScript API
// starts. It gives reader.mjs what library.mjs does, in the same form.

import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";

// How many questions go to the program at once. Each trip there and back takes
// longer than most answers.
const BATCH = 5000;

export default async (folder, packageName) => {
  const { resolve } = createRequire(`${folder}/package.json`);
  const [syntax, { API, SymbolFlags, ModuleKind, ModuleDetectionKind }, { createFileSystem }] = await Promise.all(["ast", "sync", "fs"].map((name) => import(pathToFileURL(resolve(`${packageName}/${name}`)))));
  const { SyntaxKind } = syntax;
  const compilerOptions = {
    allowJs: true, noLib: true, noResolve: true, types: [], target: syntax.ScriptTarget.ESNext, module: ModuleKind.ESNext, moduleDetection: ModuleDetectionKind.Legacy,
  };
  const api = new API({ cwd: "/", useCaseSensitiveFileNames: true });
  const ask = (questions) => (questions.length > 0 ? [...api.batch(...questions.slice(0, BATCH)), ...ask(questions.slice(BATCH))] : []);

  // In `const rate = exports.rate = 1`, the comment above is about both names.
  // TypeScript 7 finds it from the first one alone.
  const outermost = (node) => {
    const { parent } = node;
    const inside = syntax.isBinaryExpression(node) || syntax.isParenthesizedExpression(node);
    const around = syntax.isParenthesizedExpression(parent) || syntax.isVariableDeclaration(parent) || (syntax.isBinaryExpression(parent) && parent.right === node);
    return inside && around ? outermost(parent) : node;
  };

  const ts = {
    ...syntax,
    SymbolFlags,
    SyntaxKind: { ...SyntaxKind, JSDocTag: SyntaxKind.JSDocUnknownTag },
    isParameter: syntax.isParameterDeclaration,
    getJSDocCommentsAndTags: (node) => syntax.getJSDocCommentsAndTags(outermost(node)),
    getJSDocPrivateTag: (node) => syntax.getAllJSDocTagsOfKind(node, SyntaxKind.JSDocPrivateTag)[0],
  };

  let snapshot;
  const parse = (path, text) => {
    // The program keeps what it knows of a file until then.
    snapshot?.dispose();
    // The program has this file and no others, on no disk. It would take a byte
    // order mark out, and count what follows from another place.
    const name = `/file${path.match(/(?:\.d)?\.\w+$/)[0]}`;
    snapshot = api.createSnapshot({ fileSystem: createFileSystem([[name, text.replace(/^\uFEFF/, " ")]]), createPrograms: [{ rootFiles: [name], compilerOptions }] });
    const [program] = snapshot.operation.createdPrograms;
    const project = program.getProject();
    const { checker } = project;
    const file = program.getSourceFile(name);

    // As TypeScript 6 has a symbol: there is one object for each, and what declares
    // it are nodes, not handles.
    const known = new Map();
    const symbolFrom = (symbol) => {
      if (symbol && !known.has(symbol.id)) {
        known.set(symbol.id, {
          name: symbol.name,
          flags: symbol.flags,
          symbol,
          get declarations() { return symbol.declarations.map((handle) => handle.resolve(project)); },
          get exports() { return tableFrom(symbol.getExports()); },
          get members() { return tableFrom(symbol.getMembers()); },
        });
      }
      return symbol && known.get(symbol.id);
    };
    const tableFrom = (table) => new Map([...table].map(([key, symbol]) => [key, symbolFrom(symbol)]));

    return {
      file,
      mistakes: program.getSyntacticDiagnostics(name).map((mistake) => ({ start: mistake.pos, message: mistake.text })),
      // Here, a comment's range has what is in front of it, too.
      startOf: (comment) => {
        const scanner = syntax.createScanner(false, undefined, text, comment.pos);
        do scanner.scan(); while (scanner.getTokenEnd() < comment.end);
        return scanner.getTokenStart();
      },
      symbolOf: (node) => symbolFrom(node === file ? checker.getSymbolOfSourceFile(name) : checker.getSymbolOfNode(node)),
      symbolsInScope: (meaning) => checker.getSymbolsInScope(file, meaning).map(symbolFrom),
      symbolsAt: (names) => ask(names.map((each) => (ts.isShorthandPropertyAssignment(each.parent) ? checker.getShorthandAssignmentValueSymbol.gen(each.parent) : checker.getSymbolAtLocation.gen(each)))).map(symbolFrom),
      aliased: ({ symbol }) => symbolFrom(checker.getAliasedSymbol(symbol)),
      properties: (node) => checker.getPropertiesOfType(checker.getTypeAtLocation(node)).map(symbolFrom),
      called: (calls) => ask(calls.map((call) => checker.getResolvedSignature.gen(call))).map((signature) => signature?.declaration?.resolve(project)),
    };
  };

  return { ts, parse };
};
