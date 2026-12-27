// Reads files with TypeScript 7 or later, a program that its JavaScript API
// starts. It gives reader.mjs what library.mjs does, in the same form.

import { createRequire } from "node:module";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import utilities from "./utilities.mjs";

// How many questions go to the program at once. Each trip there and back takes
// longer than most answers.
const BATCH = 5000;

// The form in which TypeScript up to 6 finds these comments.
const DIRECTIVE = /^\/\/\/?\s*@ts-(no)?check(?:[\s:]|$)/i;

// The file that TypeScript starts, when the package that has it is known. TypeScript
// finds it in a node_modules folder by itself.
const programOf = (packageName, programs) => {
  const scoped = packageName.startsWith("@") ? packageName : `@typescript/${packageName}`;
  const folder = programs[`${scoped}-${process.platform}-${process.arch}`];
  return folder && join(folder, "lib", process.platform === "win32" ? "tsc.exe" : "tsc");
};

export default async ({ folder, programs }, packageName) => {
  const { resolve } = createRequire(`${folder}/package.json`);
  const [syntax, { API, SignatureKind, SymbolFlags, TypeFlags, ModuleKind, ModuleDetectionKind }, { createFileSystem, serverFS }] = await Promise.all(["ast", "sync", "fs"].map((name) => import(pathToFileURL(resolve(`${packageName}/${name}`)))));
  const { SyntaxKind } = syntax;
  const compilerOptions = {
    allowJs: true, noLib: true, noResolve: true, types: [], target: syntax.ScriptTarget.ESNext, module: ModuleKind.ESNext, moduleDetection: ModuleDetectionKind.Legacy,
  };
  // What the settings are read from. The files of a program come with it.
  let view;
  const fs = {
    fileExists: (path) => view.isFile(path),
    readFile: (path) => view.read(path),
    directoryExists: (path) => view.isFolder(path),
    getAccessibleEntries: (path) => ({ ...view.list(path), symlinks: undefined }),
    realpath: serverFS.identity,
    stat: serverFS.fakeStat,
    writeFile: serverFS.error,
    removeFile: serverFS.error,
  };
  const api = new API({ cwd: "/", useCaseSensitiveFileNames: true, fs, tsserverPath: programOf(packageName, programs) });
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

  const directiveOf = (text) => {
    const marks = (syntax.getLeadingCommentRanges(text, 0) || []).map(({ pos, end }) => text.slice(pos, end).match(DIRECTIVE)).filter(Boolean);
    return marks.length > 0 ? !marks.at(-1)[1] : undefined;
  };

  // The members of a type that can be one of several, or the type.
  const membersOf = (type) => (type.isUnionType() ? type.getTypes().flatMap(membersOf) : [type]);

  let snapshot;
  const parse = (path, text) => {
    // The program keeps what it knows of a file until then.
    snapshot?.dispose();
    // The program has this file and no others, on no disk.
    const name = `/file${path.match(/(?:\.d)?\.\w+$/)[0]}`;
    const beside = utilities(path, text);
    const texts = [[name, text], ...(beside ? [["/utilities.d.ts", beside]] : [])];
    snapshot = api.createSnapshot({ fileSystem: createFileSystem(texts), createPrograms: [{ rootFiles: texts.map(([each]) => each), compilerOptions }] });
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
      directive: directiveOf(text),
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
      typeAt: (node) => checker.getTypeAtLocation(node),
      typeOf: ({ symbol }) => checker.getTypeOfSymbol(symbol),
      described: (type) => {
        const types = membersOf(type);
        const makers = types.filter((each) => each.isObjectType() || each.isIntersectionType()).flatMap((each) => checker.getSignaturesOfType(each, SignatureKind.Construct));
        const propertiesOf = (each) => checker.getPropertiesOfType(each).map(symbolFrom);
        return {
          properties: types.flatMap(propertiesOf),
          instance: makers.flatMap((each) => membersOf(checker.getReturnTypeOfSignature(each))).flatMap(propertiesOf),
          makers: makers.map((each) => each.declaration?.resolve(project)).filter(Boolean),
          foreign: types.some((each) => each.flags & TypeFlags.Any),
          get symbols() { return types.map((each) => symbolFrom(each.getSymbol())); },
        };
      },
      called: (calls) => ask(calls.map((call) => checker.getResolvedSignature.gen(call))).map((signature) => signature?.declaration?.resolve(project)),
    };
  };

  const parseSettings = (path, project) => {
    view = project;
    return api.parseConfigFile(path);
  };

  return { ts, parse, parseSettings };
};
