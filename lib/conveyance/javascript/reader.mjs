// Says what TypeScript finds in JavaScript files and declaration files. Each
// line of standard input is a question, a JSON array with the path and the text
// of each file. Each line of standard output is the answer, an array with what
// Reading#answer returns for each. sig/conveyance/javascript/reader.rbs has the
// types. The project's TypeScript, whose folder is the argument, is the one part
// of the project that runs.

import assigned from "./assigned.mjs";
import library from "./library.mjs";

const { ts, parse } = library(process.argv[2]);

const { SymbolFlags, SyntaxKind } = ts;

// The check of a .js file reads every other tag of TypeScript's. It reads the
// parameter tags without types, too, where the file uses the function.
const UNCHECKED = new Set([
  SyntaxKind.JSDocTag, SyntaxKind.JSDocAuthorTag, SyntaxKind.JSDocDeprecatedTag, SyntaxKind.JSDocSeeTag,
  SyntaxKind.JSDocParameterTag, SyntaxKind.JSDocReturnTag, SyntaxKind.JSDocThrowsTag,
]);

// A comment with one of these declares a type, and TypeScript takes it for the
// documentation of nothing else, unless it has one of the second list too.
const TYPE_TAGS = new Set([SyntaxKind.JSDocTypedefTag, SyntaxKind.JSDocCallbackTag, SyntaxKind.JSDocImportTag]);
const FUNCTION_TAGS = new Set([SyntaxKind.JSDocParameterTag, SyntaxKind.JSDocReturnTag]);

const TYPES_ALONE = new Set([SyntaxKind.InterfaceDeclaration, SyntaxKind.TypeAliasDeclaration, SyntaxKind.TypeParameter]);

const IN_AN_OBJECT = new Set([SyntaxKind.PropertyAssignment, SyntaxKind.ShorthandPropertyAssignment, SyntaxKind.ObjectLiteralExpression, SyntaxKind.ParenthesizedExpression]);

// A comment that a tool reads as being about the next line of code.
const ABOUT_NEXT_LINE = /^\s*\/[/*]\s*(?:@ts-(?:ignore|expect-error)|[\w-]+-disable-next-line)\b/;

// The names of a value that is all that a module exports.
const WHOLE_MODULE = new Set(["module.exports", "default"]);

// What compilers define in the CommonJS modules that they write.
const ESM_MARK = "__esModule";

const PROPERTIES = new Set([SyntaxKind.PropertyDeclaration, SyntaxKind.PropertySignature]);

class Reading {
  constructor(path, text) {
    this.path = path;
    this.text = text;
    this.program = parse(path, text);
    this.file = this.program.file;
    this.module = this.program.symbolOf(this.file);
    this.names = new Map();
  }

  answer() {
    const mistakes = this.program.mistakes.slice(0, 1).map(({ start, message }) => ({ line: this.line(start), message }));
    if (mistakes.length > 0) return { file: this.path, mistakes, module: false, scope: [], entries: [] };

    this.scope = new Set(this.program.symbolsInScope(SymbolFlags.Value | SymbolFlags.Type | SymbolFlags.Namespace | SymbolFlags.Alias).map((symbol) => symbol.name));
    for (const symbol of this.roots().sort((one, other) => (one.name === "default") - (other.name === "default"))) this.visit(this.declared(symbol), symbol.name === "export=" ? "module.exports" : symbol.name, new Set());
    return { file: this.path, mistakes, module: Boolean(this.module), scope: [...this.scope], entries: [...this.names].map(([node, names]) => this.entry(node, [...names])).filter((entry) => this.file.isDeclarationFile || entry.comments.length > 0) };
  }

  // What other files can use. A file without imports and exports is a script,
  // whose declarations every file can use.
  roots() {
    if (!this.module) return this.program.symbolsInScope(SymbolFlags.Value).filter((symbol) => this.here(symbol).length > 0);

    return [...(this.module.exports || new Map()).values()].filter((symbol) => !(symbol.flags & SymbolFlags.ExportStar) && symbol.name !== ESM_MARK);
  }

  here(symbol) {
    return ((symbol && symbol.declarations) || []).map((node) => this.assignment(node)).filter((node) => node.getSourceFile() === this.file && node.kind < SyntaxKind.FirstJSDocNode);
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
    const value = node.initializer || node.right || (ts.isExportAssignment(node) || ts.isParenthesizedExpression(node) ? node.expression : undefined);
    if (value) return this.valueOf(value);

    return ts.isCallExpression(node) && node.expression.getText(this.file) === "Object.freeze" && node.arguments.length === 1 ? this.valueOf(node.arguments[0]) : node;
  }

  // What a value has, each with the mark between the two names: `#` for what an
  // instance has, and `.` for the rest.
  children(node) {
    const value = this.valueOf(node);
    const marks = new Map();
    const mark = (nodes, sign) => nodes.filter((each) => !marks.has(each) && each.getSourceFile() === this.file).forEach((each) => marks.set(each, sign));
    const all = (table) => [...(table || new Map()).values()].flatMap((symbol) => this.declared(symbol));
    mark(value.properties || [], ".");
    for (const member of value.members || []) mark([member], ts.getCombinedModifierFlags(member) & ts.ModifierFlags.Static ? "." : "#");
    for (const symbol of [...new Set([node, value])].map((each) => this.program.symbolOf(each)).filter(Boolean)) {
      mark([...all(symbol.exports), ...this.given("exports", symbol)], ".");
      mark([...all(symbol.members), ...this.given("members", symbol)], "#");
    }
    if (this.file.isDeclarationFile && node.type) mark(this.program.properties(node).flatMap((symbol) => this.here(symbol)), ".");
    return marks;
  }

  // What a symbol has by assignment.
  given(table, symbol) {
    if (this.file.isDeclarationFile) return [];

    this.assigned ??= assigned(ts, this.program);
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

  // TypeScript doesn't look above `Object.defineProperty(exports, "rate", {})` for its
  // comment.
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
      checked: tags.some((tag) => tag.typeExpression || !UNCHECKED.has(tag.kind) || (ts.isJSDocParameterTag(tag) && this.uses(node))),
      links: [comment, ...tags].flatMap((part) => this.links(part)).filter((name) => this.scope.has(name)),
    };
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

  const answers = JSON.parse(question.join("")).map(([path, text]) => new Reading(path, text).answer());
  question = [];
  process.stdout.write(`${JSON.stringify(answers)}\n`);
});
