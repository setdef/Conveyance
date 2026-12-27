// What a value can be, as far as the code of its file shows: a call can make it, a
// later line can assign it, and it can be one of two:
//
//     export const till = make();
//     export let drawer;
//     drawer = open ? new Drawer() : null;

export default (ts, { file, symbolsAt, called }, { valueOf, declarationsOf }) => {
  const { SyntaxKind } = ts;

  const ASSIGNING = new Set([SyntaxKind.EqualsToken, SyntaxKind.BarBarEqualsToken, SyntaxKind.QuestionQuestionEqualsToken, SyntaxKind.AmpersandAmpersandEqualsToken]);

  // The operators whose result is one of their sides.
  const CHOOSING = new Set([SyntaxKind.BarBarToken, SyntaxKind.QuestionQuestionToken, SyntaxKind.AmpersandAmpersandToken]);

  const nodesOf = (wanted, node, enters, found = []) => {
    if (wanted(node)) found.push(node);
    node.forEachChild((child) => {
      if (enters(child)) nodesOf(wanted, child, enters, found);
    });
    return found;
  };

  // What the file assigns to each variable, by the variable's declaration.
  const assignments = () => {
    const found = nodesOf((node) => ts.isBinaryExpression(node) && ASSIGNING.has(node.operatorToken.kind) && ts.isIdentifier(node.left), file, () => true);
    const symbols = symbolsAt(found.map((node) => node.left));
    const values = new Map();
    found.forEach((node, index) => {
      for (const declaration of declarationsOf(symbols[index])) values.set(declaration, [...(values.get(declaration) || []), node.right]);
    });
    return values;
  };

  let assigned;
  // The expressions that a declaration gives its name.
  const given = (node) => {
    assigned ??= assignments();
    const first = node.initializer || node.right || (ts.isExportAssignment(node) ? node.expression : undefined);
    return [...(first ? [first] : []), ...(assigned.get(node) || [])];
  };

  const returned = (called) => {
    const { body } = called;
    if (!ts.isBlock(body)) return [body];

    return nodesOf((node) => ts.isReturnStatement(node) && Boolean(node.expression), body, (node) => !ts.isFunctionLike(node)).map((node) => node.expression);
  };

  const expand = (value, seen) => {
    if (seen.has(value)) return [];

    seen.add(value);
    const parts = partsOf(value);
    return parts ? parts.flatMap((part) => expand(part, seen)) : [value];
  };

  // The expressions that a value comes from, when it isn't made where it is.
  const partsOf = (value) => {
    if (ts.isConditionalExpression(value)) return [value.whenTrue, value.whenFalse];
    if (ts.isBinaryExpression(value) && CHOOSING.has(value.operatorToken.kind)) return [value.left, value.right];
    if (ts.isAwaitExpression(value)) return [value.expression];

    const inner = valueOf(value);
    if (inner !== value) return [inner];
    if (ts.isIdentifier(value) || ts.isPropertyAccessExpression(value)) {
      const declarations = declarationsOf(symbolsAt([ts.isIdentifier(value) ? value : value.name])[0]);
      return declarations.flatMap((declaration) => (given(declaration).length > 0 ? given(declaration) : [declaration]));
    }
    if (!ts.isCallExpression(value)) return undefined;

    const declaration = called([value])[0];
    return declaration && declaration.getSourceFile() === file && declaration.body ? returned(declaration) : [];
  };

  return (node) => {
    const seen = new Set();
    return given(node).flatMap((value) => expand(value, seen));
  };
};
