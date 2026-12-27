// Says what TypeScript finds in JavaScript files and declaration files. Each line
// of standard input is a question, a JSON array with the path and the text of each
// file. Each line of standard output is the reply, a JSON object. Its `answers`
// has what Reading#answer returns for each file. When TypeScript doesn't start, it
// has the reason as `refusal` instead. sig/conveyance/javascript/reader.rbs has the
// types. The arguments are the folder of the project's TypeScript, which is the one
// part of the project that runs, and the folder of the project.

import { readFileSync } from "node:fs";
import assigned from "./assigned.mjs";
import checking from "./checking.mjs";
import library from "./library.mjs";
import native from "./native.mjs";

const start = async (folder) => {
  const manifest = JSON.parse(readFileSync(`${folder}/package.json`, "utf8"));
  return Number.parseInt(manifest.version, 10) < 7 ? library(folder) : native(folder, manifest.name);
};

// Answers the question, and ends when the input does.
const refuse = ({ message }) => new Promise(() => {
  process.stdout.write(`${JSON.stringify({ refusal: message.split("\n", 1)[0].replace(/\.$/, "") })}\n`);
  process.stdin.resume().on("end", () => process.exit());
});

const { ts, parse, parseSettings } = await start(process.argv[2]).catch(refuse);
const checkedBy = checking(process.argv[3], parseSettings);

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

const IN_AN_OBJECT = new Set([SyntaxKind.PropertyAssignment, SyntaxKind.ShorthandPropertyAssignment, SyntaxKind.ObjectLiteralExpression, ...AROUND_A_VALUE]);

// TypeScript gives these for the names that CommonJS has, such as `module`, and up
// to 6 for a global one that a file adds to, such as `process`.
const UNDECLARED = new Set([SyntaxKind.Identifier, SyntaxKind.SourceFile]);

// A comment that a tool reads as being about the next line of code.
const ABOUT_NEXT_LINE = /^\s*\/[/*]\s*(?:@ts-(?:ignore|expect-error)|[\w-]+-disable-next-line)\b/;

// The names of a value that is all that a module exports.
const WHOLE_MODULE = new Set(["module.exports", "default"]);

// What compilers define in the CommonJS modules that they write.
const ESM_MARK = "__esModule";

const PROPERTIES = new Set([SyntaxKind.PropertyDeclaration, SyntaxKind.PropertySignature]);

class Reading {
  // `cause` is what has TypeScript check the file, as checking.mjs has it.
  constructor(path, text, cause) {
    this.path = path;
    // TypeScript's tools read a file without its byte order mark, which would
    // count here as code in front of the first line.
    this.text = text.replace(/^\uFEFF/, "");
    this.program = parse(path, this.text);
    const { directive } = this.program;
    this.cause = directive ? "@ts-check" : directive === undefined && cause;
    this.file = this.program.file;
    this.module = this.program.symbolOf(this.file);
    this.names = new Map();
  }

  answer() {
    const mistakes = this.program.mistakes.slice(0, 1).map(({ start, message }) => ({ line: this.line(start), message }));
    if (mistakes.length > 0) return { file: this.path, mistakes, module: false, scope: [], entries: [] };

    this.scope = new Set(this.program.symbolsInScope(SymbolFlags.Value | SymbolFlags.Type | SymbolFlags.Namespace | SymbolFlags.Alias).filter((symbol) => !symbol.declarations?.length || symbol.declarations.some((node) => !UNDECLARED.has(node.kind))).map((symbol) => symbol.name));
    for (const symbol of this.roots()) this.visit(this.declared(symbol), symbol.name === "export=" ? "module.exports" : symbol.name, new Set());
    return { file: this.path, mistakes, module: Boolean(this.module), scope: [...this.scope], entries: [...this.names].map(([node, names]) => this.entry(node, [...names])) };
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

  visit(nodes, name, seen) {
    const values = nodes.filter((node) => !TYPES_ALONE.has(node.kind));
    // A namespace adds to the function or class that has its name.
    const main = values.filter((node) => !ts.isModuleDeclaration(node));
    for (const node of main.length > 0 ? main : values) this.add(node, name);
    // A type alone has no value to have members.
    if (values.length === 0) return;

    for (const node of nodes.filter((each) => !seen.has(each))) {
      seen.add(node);
      for (const [child, mark] of this.children(node)) this.visitChild(child, name, mark, seen);
    }
  }

  visitChild(node, owner, mark, seen) {
    const name = ts.isConstructorDeclaration(node) ? "constructor" : this.nameOf(node);
    // An instance has what the prototype has, and `Till.prototype.constructor = Till`
    // gives the function no second name.
    if (!name || name === "prototype" || ts.getJSDocPrivateTag(node) || (name === "constructor" && !ts.isConstructorDeclaration(node))) return;

    // What `module.exports` has, the module exports.
    this.visit([node, ...this.valueNodes(node, owner)], owner === "module.exports" && mark === "." ? name : `${owner}${mark}${name}`, seen);
  }

  nameOf(node) {
    const name = ts.getNameOfDeclaration(node);
    if (!name || ts.isPrivateIdentifier(name)) return undefined;

    return ts.isComputedPropertyName(name) ? name.getText(this.file) : name.text;
  }

  // The declarations of the name that a property has as its value. They are what the
  // module exports only when the object is all that it exports. To TypeScript, the
  // comment on `RATE` isn't about `tax.rate` in `export const tax = { rate: RATE }`.
  valueNodes(node, owner) {
    if (ts.isObjectLiteralElementLike(node) && !WHOLE_MODULE.has(owner)) return [];
    if (!ts.isShorthandPropertyAssignment(node) && !ts.isPropertyAssignment(node) && !ts.isBinaryExpression(node)) return [];

    const value = ts.isShorthandPropertyAssignment(node) ? node.name : this.valueOf(node);
    return ts.isIdentifier(value) ? this.program.symbolsAt([value]).flatMap((symbol) => this.here(symbol)) : [];
  }

  valueOf(node) {
    const value = node.initializer || node.right || (ts.isExportAssignment(node) || AROUND_A_VALUE.includes(node.kind) ? node.expression : undefined);
    if (value) return this.valueOf(value);

    return ts.isCallExpression(node) && node.expression.getText(this.file) === "Object.freeze" && node.arguments.length === 1 ? this.valueOf(node.arguments[0]) : node;
  }

  // What a value has, each with the mark between the two names: `#` for what an
  // instance has, and `.` for the rest.
  children(node) {
    const value = this.valueOf(node);
    const marks = new Map();
    const mark = (nodes, sign) => nodes.filter((each) => !marks.has(each) && this.written(each)).forEach((each) => marks.set(each, sign));
    const all = (table) => [...(table || new Map()).values()].flatMap((symbol) => this.declared(symbol));
    mark(value.properties || [], ".");
    for (const member of value.members || []) mark([member], ts.getCombinedModifierFlags(member) & ts.ModifierFlags.Static ? "." : "#");
    for (const symbol of [...new Set([node, value])].map((each) => this.program.symbolOf(each)).filter(Boolean)) {
      mark([...all(symbol.exports), ...this.given("exports", symbol)], ".");
      mark([...all(symbol.members), ...this.given("members", symbol)], "#");
    }
    mark(this.instanceOf(value), ".");
    if (this.file.isDeclarationFile && node.type) mark(this.program.properties(node).flatMap((symbol) => this.here(symbol)), ".");
    return [...marks].sort(([one], [other]) => one.pos - other.pos);
  }

  // What `new` makes has what TypeScript's type of it has, and what the file gives
  // the instances of its maker.
  instanceOf(value) {
    if (this.file.isDeclarationFile || !ts.isNewExpression(value)) return [];

    // In `var till = new till()`, the maker is what it makes.
    const makers = this.program.symbolsAt([value.expression]).flatMap((symbol) => this.here(symbol)).filter((maker) => !ts.isNewExpression(this.valueOf(maker)));
    const given = makers.flatMap((maker) => this.children(maker).filter(([, sign]) => sign === "#").map(([node]) => node));
    return [...this.program.properties(value).flatMap((symbol) => this.here(symbol)), ...given];
  }

  // What a symbol has by assignment.
  given(table, symbol) {
    if (this.file.isDeclarationFile) return [];

    this.assigned ??= assigned(ts, this.program, (node) => this.valueOf(node));
    return this.assigned[table].get(symbol) || [];
  }

  add(node, name) {
    this.name(node, name);
    if (this.file.isDeclarationFile) return;

    for (const parameter of this.valueOf(node).parameters || []) this.name(parameter, `${name}(${parameter.name.getText(this.file)})`);
  }

  name(node, name) {
    if (!this.names.has(node)) this.names.set(node, new Set());
    const names = this.names.get(node);
    if (node.kind !== SyntaxKind.SetAccessor) names.add(name);
    // A declared property is what a getter and a setter have in common.
    if (node.kind === SyntaxKind.SetAccessor || (this.file.isDeclarationFile && PROPERTIES.has(node.kind))) names.add(`set ${name}`);
  }

  // TypeScript works out the types of most of the file for this, and TypeScript 6.0
  // overflows the stack on some valid files. There, any function can be a used one.
  get used() {
    if (!this.known) {
      try {
        this.known = this.findUsed();
      } catch (error) {
        if (!(error instanceof RangeError)) throw error;
        this.known = { has: () => true };
      }
    }
    return this.known;
  }

  // What the file calls, or takes as a value. TypeScript checks the parameters of a
  // function in both places.
  findUsed() {
    const calls = this.nodes((node) => ts.isCallExpression(node) || ts.isNewExpression(node));
    const names = this.nodes((node) => ts.isIdentifier(node) && this.takesValue(node));
    return new Set([...this.program.called(calls), ...this.program.symbolsAt(names).flatMap((symbol) => this.here(symbol))]);
  }

  uses(node) {
    return this.used.has(node) || this.used.has(this.valueOf(node));
  }

  nodes(wanted, node = this.file, found = []) {
    if (wanted(node)) found.push(node);
    node.forEachChild((child) => {
      this.nodes(wanted, child, found);
    });
    return found;
  }

  takesValue(name) {
    const member = ts.isPropertyAccessExpression(name.parent) && name.parent.name === name;
    // The name of a declaration, and of a property, takes nothing.
    if (!member && name.parent.name === name && !ts.isShorthandPropertyAssignment(name.parent)) return false;

    return !this.exporting(member ? name.parent : name);
  }

  // Whether a value is only what the module exports, by itself or in an object.
  exporting(value) {
    const { parent } = value;
    if (IN_AN_OBJECT.has(parent.kind)) return this.exporting(parent);
    if (ts.isBinaryExpression(parent) && parent.operatorToken.kind === SyntaxKind.EqualsToken) return parent.left === value || /^(?:module\.)?exports\b/.test(parent.left.getText(this.file));
    if (ts.isVariableDeclaration(parent)) return ts.isObjectLiteralExpression(value) && Boolean(ts.getCombinedModifierFlags(parent) & ts.ModifierFlags.Export);

    return ts.isExportAssignment(parent) || ts.isExportSpecifier(parent);
  }

  entry(node, names) {
    const first = ts.isVariableDeclaration(node) && node.parent.declarations && node.parent.declarations[0] === node;
    const start = (first ? node.parent.parent : node).getStart(this.file);
    // A parameter also has the tags about it in the comment of its function.
    const comments = ts.getJSDocCommentsAndTags(this.statementOf(node)).filter((part) => ts.isJSDoc(part) && !this.declaresType(part));
    return { names, parameter: ts.isParameter(node), line: this.line(start), top: this.top(start), before: this.before(start), comments: comments.map((comment) => this.comment(comment, node)) };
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
    const rest = this.text.slice(comment.end);
    return {
      line: this.line(start),
      before: this.before(start),
      text: this.text.slice(start, comment.end),
      after: rest.split("\n", 1)[0],
      apart: /^[^\S\n]*\n[^\S\n]*(?:\n|$)/.test(rest),
      snippet: this.inSnippet(start),
      says: this.says(comment),
      checked: (this.cause && tags.some((tag) => this.checks(tag, node)) && this.cause) || null,
      links: [comment, ...tags].flatMap((part) => this.links(part)).filter((name) => this.scope.has(name)),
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

// Node's readline also ends a line at U+2028, which JSON leaves as it is. Nobody
// asks a second question before the first has its answer.
let question = [];
process.stdin.setEncoding("utf8").on("data", (piece) => {
  question.push(piece);
  if (!piece.endsWith("\n")) return;

  const files = JSON.parse(question.join(""));
  const causes = checkedBy(files.map(([path]) => path));
  const answers = files.map(([path, text]) => new Reading(path, text, causes.get(path)).answer());
  question = [];
  process.stdout.write(`${JSON.stringify({ answers })}\n`);
});
