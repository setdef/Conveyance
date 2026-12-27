// What the functions and objects of a file get by assignment. Each version of
// TypeScript takes some of these for declarations, and the later ones fewer:
//
//     function Till() { this.total = 0; }
//     Till.prototype.open = function () {};
//     Till.prototype = { close() {} };
//     Till.drawer = {};
//     Till.drawer.slots = 3;
//     Object.defineProperty(Till.prototype, "rate", { value: 1 });

export default (ts, { file, symbolOf, symbolsAt }, valueOf) => {
  // The nodes that declare what an object has, and what the instances of a
  // function have, by the symbol of the object or the function.
  const exports = new Map();
  const members = new Map();
  const symbolAt = (name) => {
    const property = ts.isPropertyAccessExpression(name) && propertyOf(name);
    return property ? symbolOf(property) : symbolsAt([name])[0];
  };
  // What `shop.tills` is in the object that `shop` starts as. TypeScript 7 finds the
  // property of the object's type there, which is another symbol.
  const propertyOf = ({ expression, name }) => {
    const values = (symbolAt(expression)?.declarations || []).map(valueOf);
    return values.flatMap((value) => [...(value.properties || [])]).find((property) => property.name?.text === name.text);
  };
  const add = (table, symbol, nodes) => table.set(symbol, [...(table.get(symbol) || []), ...nodes]);

  // The function in front of `.prototype`.
  const prototypeOwner = (node) => (ts.isPropertyAccessExpression(node) && node.name.text === "prototype" ? node.expression : undefined);

  // The symbol of the function whose instance `this` is.
  const maker = (node) => {
    const { parent } = node;
    const owner = ts.isBinaryExpression(parent) && ts.isPropertyAccessExpression(parent.left) && prototypeOwner(parent.left.expression);
    return owner ? symbolAt(owner) : symbolOf(node);
  };

  const assign = (node, instanceOf) => {
    const { left, right } = node;
    if (!ts.isPropertyAccessExpression(left)) return;

    const owner = prototypeOwner(left);
    const instance = prototypeOwner(left.expression);
    if (owner && ts.isObjectLiteralExpression(right)) add(members, symbolAt(owner), right.properties);
    else if (instance) add(members, symbolAt(instance), [node]);
    else if (instanceOf && left.expression.kind === ts.SyntaxKind.ThisKeyword) add(members, instanceOf(), [node]);
    else if (ts.isExpressionStatement(node.parent) && node.parent.parent === file) add(exports, symbolAt(left.expression), [node]);
  };

  const define = (node) => {
    const [object, name] = node.arguments;
    if (node.expression.getText(file) !== "Object.defineProperty" || !name || !ts.isStringLiteral(name)) return;

    const instance = prototypeOwner(object);
    add(instance ? members : exports, symbolAt(instance || object), [node]);
  };

  const visit = (node, instanceOf) => {
    if (ts.isCallExpression(node)) define(node);
    if (ts.isBinaryExpression(node) && node.operatorToken.kind === ts.SyntaxKind.EqualsToken) assign(node, instanceOf);
    let inner = instanceOf;
    if (ts.isFunctionDeclaration(node) || ts.isFunctionExpression(node)) inner = () => maker(node);
    // Each version finds what the instances of a class have.
    if (ts.isClassDeclaration(node) || ts.isClassExpression(node) || ts.isObjectLiteralExpression(node)) inner = undefined;
    node.forEachChild((child) => {
      visit(child, inner);
    });
  };
  visit(file);
  return { exports, members };
};
