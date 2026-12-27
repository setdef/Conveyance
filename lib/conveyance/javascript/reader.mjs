// Says what TypeScript finds in JavaScript files and declaration files. Each line of
// standard input is JSON. The first has the project's TypeScript, which is the one part
// of the project that runs, as TypeScript#facts returns it. Each of the others is a
// question, an array with the path and the text of each file. Each line of standard
// output is the reply, a JSON object. Its `answers` has what Reading#answer returns for
// each file. When TypeScript doesn't start, it has the reason as `refusal` instead.
// sig/conveyance/javascript/reader.rbs has the types. The argument is the folder of the
// project.

import { readFileSync } from "node:fs";
import assigned from "./assigned.mjs";
import checking from "./checking.mjs";
import library from "./library.mjs";
import made from "./made.mjs";
import native from "./native.mjs";
import uses, { mentioned } from "./uses.mjs";

// The messages on standard input. Node's readline also ends a line at U+2028, which JSON
// leaves as it is.
const messages = async function* () {
  let pieces = [];
  for await (const chunk of process.stdin.setEncoding("utf8")) {
    const [end, ...starts] = chunk.split("\n");
    pieces.push(end);
    for (const piece of starts) {
      yield JSON.parse(pieces.join(""));
      pieces = [piece];
    }
  }
};

const start = async (typescript) => {
  if (typescript.library !== null) return library(typescript);

  const manifest = JSON.parse(readFileSync(`${typescript.folder}/package.json`, "utf8"));
  return Number.parseInt(manifest.version, 10) < 7 ? library(typescript) : native(typescript, manifest.name);
};

// Answers the question, and ends when the input does.
const refuse = ({ message }) => new Promise(() => {
  process.stdout.write(`${JSON.stringify({ refusal: message.split("\n", 1)[0].replace(/\.$/, "") })}\n`);
  process.stdin.resume().on("end", () => process.exit());
});

const input = messages();
const { value: typescript } = await input.next();
const { ts, parse, parseSettings } = await start(typescript).catch(refuse);
const checksOf = checking(process.argv[2], parseSettings);

const { SymbolFlags, SyntaxKind } = ts;

// The tags that say something to a reader without any text. TypeScript's check of a
// .js file passes over them, and over the types that `@throws` has.
const PROSE_TAGS = new Set([
  SyntaxKind.JSDocTag, SyntaxKind.JSDocAuthorTag, SyntaxKind.JSDocDeprecatedTag, SyntaxKind.JSDocSeeTag, SyntaxKind.JSDocThrowsTag, SyntaxKind.JSDocPublicTag,
]);
const FUNCTION_TAGS = new Set([SyntaxKind.JSDocParameterTag, SyntaxKind.JSDocReturnTag]);

// TypeScript 7 takes these for tags that it doesn't know, and the versions before
// it don't. They count with either, so that both give a project the same moves.
const CHECKED_UP_TO_6 = new Set(["class", "constructor", "enum"]);

// A comment with one of these declares a type, and TypeScript takes it for the
// documentation of nothing else, unless it has one of the second list too.
const TYPE_TAGS = new Set([SyntaxKind.JSDocTypedefTag, SyntaxKind.JSDocCallbackTag, SyntaxKind.JSDocImportTag]);

const TYPES_ALONE = new Set([SyntaxKind.InterfaceDeclaration, SyntaxKind.TypeAliasDeclaration, SyntaxKind.TypeParameter]);

// TypeScript 7 makes one of the last two from a tag, as in `/** @type {const} */ ({})`.
const AROUND_A_VALUE = [SyntaxKind.ParenthesizedExpression, SyntaxKind.AsExpression, SyntaxKind.SatisfiesExpression];

// TypeScript gives these for the names that CommonJS has, such as `module`, and up
// to 6 for a global one that a file adds to, such as `process`.
const UNDECLARED = new Set([SyntaxKind.Identifier, SyntaxKind.SourceFile]);

// A comment that a tool reads as being about the next line of code.
const ABOUT_NEXT_LINE = /^\s*\/[/*]\s*(?:@ts-(?:ignore|expect-error)|[\w-]+-disable-next-line)\b/;

// What compilers define in the CommonJS modules that they write.
const ESM_MARK = "__esModule";

// How a name leads to something. An object can have no more than the name of a value,
// as in `{ Part: Till }`, and a function of another file may pass on what it gets.
const [DIRECT, NAMED, GUESSED] = [0, 1, 2];

// How often one node is visited under a root in one way, at most.
const VISITS = 10;

const CLASSES = new Set([SyntaxKind.ClassDeclaration, SyntaxKind.ClassExpression]);

const PROPERTIES = new Set([SyntaxKind.PropertyDeclaration, SyntaxKind.PropertySignature]);

// The visits under a root. A visit has an end, since a type can have itself, and so can an
// object.
class Visits {
  constructor() {
    this.counts = new Map();
    this.open = new Set();
  }

  // Calls `inside` with those of the nodes that aren't being visited already. What two
  // names lead to is visited under both, but no node more often than VISITS.
  enter(nodes, way, inside) {
    const left = nodes.filter((node) => !this.open.has(node) && (this.countsOf(node)[way] || 0) < VISITS);
    for (const node of left) {
      this.open.add(node);
      this.countsOf(node)[way] = (this.countsOf(node)[way] || 0) + 1;
    }
    inside(left);
    for (const node of left) this.open.delete(node);
  }

  countsOf(node) {
    if (!this.counts.has(node)) this.counts.set(node, []);
    return this.counts.get(node);
  }
}

class Reading {
  // checking.mjs has what `causes` and `unused` are.
  constructor(path, text, { causes, unused }) {
    this.path = path;
    // TypeScript's tools read a file without its byte order mark, which would
    // count here as code in front of the first line.
    this.text = text.replace(/^\uFEFF/, "");
    this.program = parse(path, this.text);
    const { directive } = this.program;
    this.cause = directive ? { checked: "@ts-check" } : directive === undefined && causes.get(path);
    this.reportsUnused = Boolean(this.cause) && unused.has(path);
    this.file = this.program.file;
    this.module = this.program.symbolOf(this.file);
    this.names = new Map();
    this.kept = new Map();
    this.tables = new Map();
    this.types = new Map();
    this.foreign = new Set();
    this.extending = new Map();
    this.made = made(ts, this.program, { declarationsOf: (symbol) => this.here(symbol), partsOf: (node, key) => this.partsOf(node, key) });
  }

  answer() {
    const mistakes = this.program.mistakes.slice(0, 1).map(({ start, message }) => ({ line: this.line(start), message }));
    if (mistakes.length > 0) return { file: this.path, mistakes, module: false, scope: [], entries: [] };

    this.scope = new Set(this.program.symbolsInScope(SymbolFlags.Value | SymbolFlags.Type | SymbolFlags.Namespace | SymbolFlags.Alias).filter((symbol) => !symbol.declarations?.length || symbol.declarations.some((node) => node.getSourceFile() === this.file && !UNDECLARED.has(node.kind))).map((symbol) => symbol.name));
    for (const symbol of this.roots()) this.visit(this.declared(symbol), symbol.name === "export=" ? "module.exports" : symbol.name, { visits: new Visits(), exported: true, way: DIRECT });
    return { file: this.path, mistakes, module: Boolean(this.module), scope: [...this.scope], entries: [...this.names].map(([node, names]) => this.entry(node, names)) };
  }

  // What other files can use. A file without imports and exports is a script,
  // whose declarations every file can use.
  roots() {
    const symbols = this.module ? [...(this.module.exports || new Map()).values()].filter((symbol) => !(symbol.flags & SymbolFlags.ExportStar) && symbol.name !== ESM_MARK) : this.program.symbolsInScope(SymbolFlags.Value).filter((symbol) => this.here(symbol).length > 0);
    return this.inOrder(symbols);
  }

  // The first name of something is the one that a person reads: the name in its
  // declaration, if the module exports that, and `default` only when it has no other.
  // Versions of TypeScript differ in the order that they give.
  inOrder(symbols) {
    const by = (key) => (one, other) => key(one) - key(other);
    return symbols.sort(by((symbol) => symbol.declarations?.at(-1)?.pos ?? 0)).sort(by((symbol) => symbol.flags & SymbolFlags.Alias)).sort(by((symbol) => Number(symbol.name === "default")));
  }

  here(symbol) {
    return ((symbol && symbol.declarations) || []).map((node) => this.assignment(node)).filter((node) => this.written(node));
  }

  // Whether something is code of this file. TypeScript 7 makes nodes from tags too,
  // such as a method from `@overload`.
  written(node) {
    return node.getSourceFile() === this.file && node.kind < SyntaxKind.FirstJSDocNode && !(node.flags & ts.NodeFlags.Reparsed);
  }

  // In `exports.shop = {}`, TypeScript takes `exports.shop` for the declaration,
  // which doesn't have the value.
  assignment(node) {
    const { parent } = node;
    return parent && ts.isBinaryExpression(parent) && parent.left === node ? parent : node;
  }

  // The nodes that declare a symbol, and those of what it is another name of.
  declared(symbol) {
    const target = symbol.flags & SymbolFlags.Alias ? this.here(this.program.aliased(symbol)) : [];
    const own = this.here(symbol);
    // In a declaration file, only one of them can be where a comment goes.
    if (target.length > 0 && this.file.isDeclarationFile) return target;

    // In `module.exports = class {}`, the class is there twice.
    const values = own.map((node) => this.valueOf(node));
    return [...target.filter((node) => !values.includes(node)), ...own];
  }

  // `exported` is whether the name is one that the module exports. `type` is for what has
  // another type in some place than where it is declared, as in `Box<Till>`.
  visit(nodes, name, { visits, exported, way, type }) {
    const values = nodes.filter((node) => !TYPES_ALONE.has(node.kind));
    // A namespace adds to the function or class that has its name.
    const main = values.filter((node) => !ts.isModuleDeclaration(node));
    for (const node of main.length > 0 ? main : values) this.add(node, name, way);
    // A type alone has no value to have members.
    if (values.length === 0) return;

    visits.enter(nodes, way, (left) => {
      for (const each of this.once(left.flatMap((node) => this.children(node, type)))) this.visitChild(each.child, name, each.mark, { visits, way: Math.max(way, exported && each.way === NAMED ? DIRECT : each.way), type: each.type });
    });
  }

  // Each child once with each mark, in the most direct way.
  once(children) {
    const found = { ".": new Map(), "#": new Map() };
    for (const one of children) {
      const before = found[one.mark].get(one.child);
      if (!before || one.way < before.way) found[one.mark].set(one.child, one);
    }
    return Object.values(found).flatMap((marked) => [...marked.values()]).sort((one, other) => one.child.pos - other.child.pos);
  }

  visitChild(node, owner, mark, { visits, way, type }) {
    const makes = ts.isConstructorDeclaration(node) || ts.isConstructSignatureDeclaration(node);
    const name = makes ? "constructor" : this.nameOf(node);
    // An instance has what the prototype has, and `Till.prototype.constructor = Till`
    // gives the function no second name.
    if (!name || name === "prototype" || ts.getJSDocPrivateTag(node) || (name === "constructor" && !makes)) return;

    // What `module.exports` has, the module exports, and what the default object has can
    // pass for that.
    const exported = mark === "." && (owner === "module.exports" || (owner === "default" && ts.isObjectLiteralElementLike(node)));
    this.visit([node, ...this.valueNodes(node, exported)], owner === "module.exports" && mark === "." ? name : `${owner}${mark}${name}`, { visits, exported, way, type });
  }

  nameOf(node) {
    const name = ts.getNameOfDeclaration(node);
    if (!name || ts.isPrivateIdentifier(name)) return undefined;

    return ts.isComputedPropertyName(name) ? name.getText(this.file) : name.text;
  }

  // The declarations of the name that a property has as its value. They are what the
  // module exports only when the object is all that it exports. To TypeScript, the
  // comment on `RATE` isn't about `tax.rate` in `export const tax = { rate: RATE }`,
  // and neither is it about `this.rate` in `this.rate = RATE`.
  valueNodes(node, exported) {
    if (ts.isObjectLiteralElementLike(node) && !exported) return [];
    if (!ts.isShorthandPropertyAssignment(node) && !ts.isPropertyAssignment(node) && !ts.isBinaryExpression(node)) return [];

    const value = ts.isShorthandPropertyAssignment(node) ? node.name : this.valueOf(node);
    const nodes = ts.isIdentifier(value) ? this.program.symbolsAt([value]).flatMap((symbol) => this.here(symbol)) : [];
    // `Till.prototype.pay = pay` is another place for the function, and its comment.
    return exported ? nodes : nodes.filter((each) => this.made(each).some((place) => ts.isFunctionLike(place.node) || CLASSES.has(place.node.kind)));
  }

  valueOf(node) {
    const value = node.initializer || node.right || (ts.isExportAssignment(node) || AROUND_A_VALUE.includes(node.kind) ? node.expression : undefined);
    if (value) return this.valueOf(value);

    return ts.isCallExpression(node) && node.expression.getText(this.file) === "Object.freeze" && node.arguments.length === 1 ? this.valueOf(node.arguments[0]) : node;
  }

  // What the value of something has: each `child`, with the `mark` between the two
  // names, and the `way` to it.
  children(node, type) {
    if (type) return this.typed(node, type);

    if (!this.kept.has(node)) {
      // A class can have instances of itself.
      this.kept.set(node, []);
      const places = [{ node }, ...(this.file.isDeclarationFile ? [] : this.ask(() => this.made(node)))];
      const wayTo = ({ guess, named }) => (guess ? GUESSED : named ? NAMED : DIRECT);
      const typed = this.file.isDeclarationFile && this.hasType(node) ? this.typed(node, this.program.typeAt(node)) : [];
      this.kept.set(node, this.once([...places.flatMap((place) => [...this.marked(place.node)].map(([child, mark]) => ({ child, mark, way: wayTo(place) }))), ...typed]));
    }
    return this.kept.get(node);
  }

  // What a place of the value has by itself, each with its mark: `#` for what an
  // instance has, and `.` for the rest.
  marked(node) {
    const value = this.valueOf(node);
    const marks = new Map();
    const mark = (nodes, sign) => nodes.filter((each) => !marks.has(each) && this.written(each)).forEach((each) => marks.set(each, sign));
    mark(value.properties || [], ".");
    for (const member of value.members || []) mark([member], ts.getCombinedModifierFlags(member) & ts.ModifierFlags.Static ? "." : "#");
    for (const { exports, members } of [node, value].map((each) => this.table(each))) {
      mark(exports, ".");
      mark(members, "#");
    }
    if (!this.file.isDeclarationFile) mark([...this.spread(value), ...this.instanceOf(value)], ".");
    return marks;
  }

  // What the symbol of a node has. With TypeScript 7, each part of this is a trip to its
  // program.
  table(node) {
    if (!this.tables.has(node)) {
      const symbol = this.program.symbolOf(node);
      const of = (kind) => (symbol ? [...[...(symbol[kind] || new Map()).values()].flatMap((each) => this.declared(each)), ...this.given(kind, symbol)] : []);
      this.tables.set(node, { exports: of("exports"), members: of("members") });
    }
    return this.tables.get(node);
  }

  // Whether something has a type that can give it more. That of a function is what it
  // returns, and `string` and the like have nothing that a file declares.
  hasType(node) {
    const { type } = node;
    return Boolean(type) && (!ts.isFunctionLike(node) || node.kind === SyntaxKind.GetAccessor) && !ts.isFunctionTypeNode(type) && !(type.kind >= SyntaxKind.FirstKeyword && type.kind <= SyntaxKind.LastKeyword);
  }

  // What a type gives a name in a declaration file. Many names can have one type.
  typed(node, type) {
    if (!this.types.has(type.id)) this.types.set(type.id, this.childrenIn(type));
    const { children, foreign } = this.types.get(type.id);
    if (foreign) this.foreign.add(node);
    return children;
  }

  childrenIn(type) {
    const described = this.program.described(type);
    const { properties, instance, makers } = described;
    // The type of such a symbol depends on where it is.
    const typeOf = (symbol) => (symbol.flags & SymbolFlags.Transient ? this.program.typeOf(symbol) : undefined);
    const of = (symbols, mark) => symbols.flatMap((symbol) => this.here(symbol).map((child) => ({ child, mark, way: DIRECT, type: this.hasType(child) ? typeOf(symbol) : undefined })));
    const constructors = makers.filter((each) => this.written(each) && (ts.isConstructorDeclaration(each) || ts.isConstructSignatureDeclaration(each)));
    return { children: [...of(properties, "."), ...of(instance, "#"), ...constructors.map((child) => ({ child, mark: "#", way: DIRECT }))], foreign: this.isForeign(described) };
  }

  // Whether a type is from another file, or what it extends is.
  isForeign(described) {
    if (described.foreign) return true;
    if (!/\bextends\b/.test(this.text)) return false;

    return described.symbols.flatMap((symbol) => this.here(symbol)).some((each) => this.extendsForeign(each));
  }

  extendsForeign(node) {
    if (!this.extending.has(node)) {
      this.extending.set(node, false);
      const bases = [...(node.heritageClauses || [])].flatMap((clause) => [...clause.types]);
      this.extending.set(node, bases.some((base) => this.isForeign(this.program.described(this.program.typeAt(base)))));
    }
    return this.extending.get(node);
  }

  // What an object has from others, as in `{ ...shop }`.
  spread({ properties = [] }) {
    return this.having(".", [...properties].filter((each) => ts.isSpreadAssignment(each)).map((each) => each.expression));
  }

  // The nodes that some values have with a mark.
  having(mark, values) {
    return values.flatMap((value) => this.children(value)).filter((each) => each.mark === mark).map((each) => each.child);
  }

  partsOf(node, key) {
    return this.having(".", [node]).filter((child) => this.nameOf(child) === key);
  }

  // What `new` makes has what TypeScript's type of it has, and what the file gives
  // the instances of its maker.
  instanceOf(value) {
    if (!ts.isNewExpression(value)) return [];

    return [...this.ask(() => this.program.described(this.program.typeAt(value)).properties).flatMap((symbol) => this.here(symbol)), ...this.having("#", [value.expression])].filter((each) => !ts.isConstructorDeclaration(each));
  }

  // The answer, or nothing when it takes more of the stack than there is. TypeScript 6.0
  // takes that to work out the types of some valid files.
  ask(question) {
    try {
      return question();
    } catch (error) {
      if (!(error instanceof RangeError)) throw error;
      this.overflowed = true;
      return [];
    }
  }

  // What a symbol has by assignment.
  given(table, symbol) {
    if (this.file.isDeclarationFile) return [];

    this.assigned ??= assigned(ts, this.program, (node) => this.valueOf(node));
    return this.assigned[table](symbol);
  }

  add(node, name, way) {
    this.name(node, name, way);
    if (this.file.isDeclarationFile) return;

    for (const parameter of this.valueOf(node).parameters || []) this.name(parameter, `${name}(${parameter.name.getText(this.file)})`, way);
  }

  name(node, name, way) {
    if (!this.names.has(node)) this.names.set(node, new Map());
    const names = this.names.get(node);
    const add = (each) => names.set(each, Math.min(way, names.get(each) ?? way));
    if (node.kind !== SyntaxKind.SetAccessor) add(name);
    // A declared property is what a getter and a setter have in common.
    if (node.kind === SyntaxKind.SetAccessor || (this.file.isDeclarationFile && PROPERTIES.has(node.kind))) add(`set ${name}`);
  }

  // TypeScript works out the types of most of the file for this. Where it can't, any
  // function can be a used one.
  uses(node) {
    this.used ??= this.ask(() => uses(ts, this.program, (each) => this.valueOf(each), (symbol) => this.here(symbol)));
    return this.overflowed || this.used(node);
  }

  entry(node, names) {
    const first = ts.isVariableDeclaration(node) && node.parent.declarations && node.parent.declarations[0] === node;
    const start = (first ? node.parent.parent : node).getStart(this.file);
    // A parameter also has the tags about it in the comment of its function.
    const comments = ts.getJSDocCommentsAndTags(this.statementOf(node)).filter((part) => ts.isJSDoc(part) && !this.declaresType(part));
    const [direct, named, guessed] = [DIRECT, NAMED, GUESSED].map((wanted) => [...names].filter(([, way]) => way === wanted).map(([name]) => name));
    return { names: direct, named, guessed, foreign: this.foreign.has(node), within: this.classOf(node), parameter: ts.isParameter(node), line: this.line(start), top: this.top(start), before: this.before(start), comments: comments.map((comment) => this.comment(comment, node)) };
  }

  // The name of the class or interface that something is in.
  classOf({ parent }) {
    if (!parent) return null;

    return (CLASSES.has(parent.kind) || ts.isInterfaceDeclaration(parent)) && parent.name ? parent.name.text : this.classOf(parent);
  }

  // TypeScript up to 6 doesn't look above `Object.defineProperty(exports, "rate", {})`
  // for its comment.
  statementOf(node) {
    return ts.isCallExpression(node) && ts.isExpressionStatement(node.parent) ? node.parent : node;
  }

  // The line of a position, or the first of the directives about it that are right
  // above. A doc comment between the two would be the next line.
  top(position) {
    const lines = this.text.slice(0, position).split("\n");
    let top = lines.length;
    while (top > 1 && ABOUT_NEXT_LINE.test(lines[top - 2])) top -= 1;
    return top;
  }

  declaresType(comment) {
    const kinds = [...(comment.tags || [])].map((tag) => tag.kind);
    return kinds.some((kind) => TYPE_TAGS.has(kind)) && !kinds.some((kind) => FUNCTION_TAGS.has(kind));
  }

  comment(comment, node) {
    const start = this.program.startOf(comment);
    const tags = [...(comment.tags || [])];
    const links = [comment, ...tags].flatMap((part) => this.links(part)).filter((name) => this.scope.has(name));
    const rest = this.text.slice(comment.end);
    return {
      line: this.line(start),
      before: this.before(start),
      text: this.text.slice(start, comment.end),
      after: rest.split("\n", 1)[0],
      apart: /^[^\S\n]*\n[^\S\n]*(?:\n|$)/.test(rest),
      snippet: this.inSnippet(start),
      says: this.says(comment),
      checked: null,
      unsure: null,
      ...(this.cause && tags.some((tag) => this.checks(tag, node)) && this.cause),
      links,
      lone: this.reportsUnused ? [...new Set(links)].filter((name) => !this.mentions(name)) : [],
    };
  }

  // Whether a comment, or a tag in it, has more than types: text, or a tag that needs
  // none.
  says(part) {
    const text = ts.getTextOfJSDocComment(part.comment) || "";
    // TypeScript 7 takes the type of an `@enum` for text.
    if (CHECKED_UP_TO_6.has(part.tagName?.text)) return text.replace(/^\{.*\}/s, "").length > 0;

    return text.length > 0 || PROSE_TAGS.has(part.kind) || Boolean(part.forEachChild((child) => this.says(child)));
  }

  // Whether the check of the file uses a tag in the comment on a node. A tag of a later
  // TypeScript counts, until it is in one of the lists. A parameter's tag without a type
  // counts where the file uses the function.
  checks(tag, node) {
    if (CHECKED_UP_TO_6.has(tag.tagName.text)) return true;
    if (PROSE_TAGS.has(tag.kind)) return false;

    return Boolean(tag.typeExpression) || !FUNCTION_TAGS.has(tag.kind) || (ts.isJSDocParameterTag(tag) && this.uses(node));
  }

  // The first name of each link in a comment or a tag.
  links(part) {
    return (Array.isArray(part.comment) ? part.comment : []).filter((piece) => piece.name).map((piece) => {
      let name = piece.name;
      while (name.left) name = name.left;
      return name.text;
    });
  }

  // Whether the module exports a name of the file, or uses it outside of links.
  mentions(name) {
    this.mentioned ??= new Set([...(this.module?.exports || new Map()).keys(), ...mentioned(ts, this.file)]);
    return this.mentioned.has(name);
  }

  // Whether an SPDX snippet that starts above the position ends below it.
  inSnippet(position) {
    const marks = this.text.slice(0, position).match(/SPDX-Snippet(?:Begin|End)/g) || [];
    return marks.filter((mark) => mark.endsWith("Begin")).length * 2 > marks.length;
  }

  before(position) {
    return this.text.slice(this.text.lastIndexOf("\n", position - 1) + 1, position);
  }

  // TypeScript also ends a line where Conveyance doesn't, such as at U+2028.
  line(position) {
    return this.text.slice(0, position).split("\n").length;
  }
}

for await (const files of input) {
  const checks = checksOf(files.map(([path]) => path));
  const answers = files.map(([path, text]) => new Reading(path, text, checks).answer());
  process.stdout.write(`${JSON.stringify({ answers })}\n`);
}
