// Which functions a .js file uses, by a call, as a value, or as part of something else.
// TypeScript checks the parameters of a function in all of these places:
//
//     pay();
//     run(pay);
//     run({ pay });
//     run(new Till());
//     /** @implements {Payer} */ class Till { pay(amount) {} }

// The nodes below a node, and the node.
const nodesOf = (wanted, node, found = []) => {
  if (wanted(node)) found.push(node);
  node.forEachChild((child) => {
    nodesOf(wanted, child, found);
  });
  return found;
};

// The names in the types of a comment. A tag, a link, and a parameter have a name of
// their own, which isn't one of those.
const namesInTypes = (ts, part) => {
  const found = ts.isIdentifier(part) ? [part.text] : [];
  part.forEachChild((child) => {
    if (child !== part.name) found.push(...namesInTypes(ts, child));
  });
  return found;
};
const namesInComments = (ts, file) => nodesOf((node) => node.jsDoc, file).flatMap((node) => [...node.jsDoc]).flatMap((comment) => namesInTypes(ts, comment));

const isMemberName = (ts, name) => ts.isPropertyAccessExpression(name.parent) && name.parent.name === name;

// The names that a file mentions in its code and in types, where they aren't declared.
export const mentioned = (ts, file) => {
  const inCode = nodesOf((node) => ts.isIdentifier(node) && !isMemberName(ts, node) && (node.parent.name !== node || ts.isShorthandPropertyAssignment(node.parent)), file);
  return [...inCode.map((name) => name.text), ...namesInComments(ts, file)];
};

export default (ts, { file, symbolsAt, called }, valueOf, declarationsOf) => {
  const { SyntaxKind } = ts;

  // What stands between a value and the object that has it.
  const IN_AN_OBJECT = new Set([
    SyntaxKind.PropertyAssignment, SyntaxKind.ShorthandPropertyAssignment, SyntaxKind.ObjectLiteralExpression,
    SyntaxKind.ParenthesizedExpression, SyntaxKind.AsExpression, SyntaxKind.SatisfiesExpression,
  ]);

  // The tags that compare what they are about with a type.
  const COMPARING = new Set([SyntaxKind.JSDocTypeTag, SyntaxKind.JSDocSatisfiesTag, SyntaxKind.JSDocImplementsTag, SyntaxKind.JSDocAugmentsTag]);

  const nodes = (wanted) => nodesOf(wanted, file);
  const ancestors = (node) => (node === file ? [] : [node, ...ancestors(node.parent)]);
  const isMember = (name) => isMemberName(ts, name);
  const isOwner = (value) => (ts.isPropertyAccessExpression(value.parent) || ts.isElementAccessExpression(value.parent)) && value.parent.expression === value;
  // The name of a declaration, and of a property, takes nothing.
  const isTaken = (name) => isMember(name) || name.parent.name !== name || ts.isShorthandPropertyAssignment(name.parent);

  const names = nodes((node) => ts.isIdentifier(node) && isTaken(node));
  const symbols = symbolsAt(names);
  const declarations = new Map(names.map((name, index) => [name, declarationsOf(symbols[index])]));
  const mentions = new Map();
  for (const [name, declared] of declarations) for (const node of declared) mentions.set(node, [...(mentions.get(node) || []), name]);
  const calls = new Set(called(nodes((node) => ts.isCallExpression(node) || ts.isNewExpression(node))));

  const inTypes = new Set(namesInComments(ts, file));
  const inType = (node) => Boolean(node.name) && inTypes.has(node.name.text);

  // The nodes that a node is part of. A method can be assigned to what it is part of.
  const wholes = (node) => ancestors(node).flatMap((each) => (ts.isBinaryExpression(each) ? [each, ...(declarations.get(first(each.left)) || [])] : [each]));
  const first = (value) => (value.expression ? first(value.expression) : value);

  // The parts of what `this` is, where the file passes it on.
  const passedItself = new Set(nodes((node) => node.kind === SyntaxKind.ThisKeyword && !isOwner(node)).flatMap(wholes));

  // Whether a value is only what the module exports, or part of something that isn't
  // used either.
  const isIdle = (value) => {
    const { parent } = value;
    if (IN_AN_OBJECT.has(parent.kind)) return !(mentions.get(parent) || []).some(isUsing) && isIdle(parent);
    if (ts.isBinaryExpression(parent) && parent.operatorToken.kind === SyntaxKind.EqualsToken) return parent.left === value || /^(?:module\.)?exports\b/.test(parent.left.getText(file));
    if (ts.isVariableDeclaration(parent)) return (ts.isObjectLiteralExpression(valueOf(value)) || ts.isNewExpression(value)) && !isPassed(parent);

    return ts.isExportAssignment(parent) || ts.isExportSpecifier(parent);
  };
  const isUsing = (name) => !isIdle(isMember(name) ? name.parent : name);

  // Whether a name passes on all that it has. `Till.open()` doesn't.
  const isPassing = (name) => {
    const value = isMember(name) ? name.parent : name;
    if (isOwner(value)) return false;

    return !isIdle(ts.isNewExpression(value.parent) && value.parent.expression === value ? value.parent : value);
  };

  const comparesType = (node) => Boolean(node.heritageClauses?.length) || [...(node.jsDoc || [])].some((comment) => [...(comment.tags || [])].some((tag) => COMPARING.has(tag.kind)));

  const passed = new Map();
  const isPassed = (node) => {
    if (!passed.has(node)) {
      // Two objects can have each other.
      passed.set(node, false);
      passed.set(node, passedItself.has(node) || comparesType(node) || inType(node) || (mentions.get(node) || []).some(isPassing));
    }
    return passed.get(node);
  };

  // Versions of TypeScript differ in what these names lead to.
  const passesModule = names.some((name) => name.text === "exports" && isPassing(name));

  return (node) => passesModule || [node, valueOf(node)].some((each) => calls.has(each) || inType(each) || (mentions.get(each) || []).some(isUsing)) || wholes(node).some(isPassed);
};
