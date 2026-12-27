// Where the code of a file makes the value of something, when that isn't where it has
// its name. A function can return the value, a later line can assign it, it can be one
// of two, and it can be a part of something else:
//
//     export const till = make();
//     export let drawer;
//     drawer = open ? new Drawer() : null;
//     export const [safe] = safes;
//
// What is found are places: nodes that have what the value has, such as an object, a
// class, or a variable that gets more on later lines. A place is a `guess` when the value
// comes from a function that the file doesn't have, which may pass on what it gets.

export default (ts, { file, symbolsAt }, { declarationsOf, partsOf }) => {
  const { SyntaxKind } = ts;

  const AROUND = new Set([SyntaxKind.ParenthesizedExpression, SyntaxKind.AsExpression, SyntaxKind.SatisfiesExpression, SyntaxKind.AwaitExpression, SyntaxKind.ExportAssignment]);

  // What only leads to a value that has a name already.
  const NAMES = new Set([SyntaxKind.Identifier, SyntaxKind.PropertyAccessExpression, SyntaxKind.ElementAccessExpression]);

  // The operators whose result can be either side.
  const CHOOSING = new Set([SyntaxKind.BarBarToken, SyntaxKind.AmpersandAmpersandToken, SyntaxKind.QuestionQuestionToken]);
  const ASSIGNING = new Set([SyntaxKind.EqualsToken, SyntaxKind.BarBarEqualsToken, SyntaxKind.AmpersandAmpersandEqualsToken, SyntaxKind.QuestionQuestionEqualsToken]);

  // These return what they get first. MERGING returns it with all that it gets.
  const PASSING = new Set(["Object.freeze", "Object.seal", "Object.preventExtensions", "Object.defineProperty", "Object.defineProperties"]);
  const MERGING = "Object.assign";

  const isAssignment = (node) => ts.isBinaryExpression(node) && ASSIGNING.has(node.operatorToken.kind);
  const isClass = (node) => ts.isClassDeclaration(node) || ts.isClassExpression(node);
  const has = (node, modifier) => [...(node.modifiers || [])].some(({ kind }) => kind === modifier);

  // The wanted nodes below a node, but for those in something that is `apart`.
  const below = (node, isWanted, isApart = () => false, found = []) => {
    node.forEachChild((child) => {
      if (isWanted(child)) found.push(child);
      if (!isApart(child)) below(child, isWanted, isApart, found);
    });
    return found;
  };

  // What declares each name that is a value. All of the names go to TypeScript at once.
  const lookUp = () => {
    const names = below(file, (node) => ts.isIdentifier(node) && !(ts.isPropertyAccessExpression(node.parent) && node.parent.name === node));
    const symbols = symbolsAt(names);
    return new Map(names.map((name, index) => [name, symbols[index]]));
  };
  let symbolsByName;
  const declarationsAt = (name) => declarationsOf((symbolsByName ??= lookUp()).get(name));

  // The class that `this` is of. A function has its own `this`.
  const classAround = (node) => {
    if (!node || isClass(node)) return node;

    return ts.isFunctionDeclaration(node) || ts.isFunctionExpression(node) ? undefined : classAround(node.parent);
  };

  // Whether an expression makes something that can have more. A number can't, and neither
  // does the file say what a name has that it imports.
  const canHave = (node) => ts.isObjectLiteralExpression(node) || ts.isArrayLiteralExpression(node) || ts.isNewExpression(node) || ts.isFunctionLike(node) || isClass(node) || node.kind === SyntaxKind.ThisKeyword;

  // What the file assigns to each variable, by its declaration, and to each property of
  // a variable or a class, by the declaration of that and the property's name.
  const assignments = () => {
    const values = new Map();
    for (const { left, right } of below(file, isAssignment)) {
      const object = ts.isPropertyAccessExpression(left) ? left.expression : left;
      const owners = object.kind === SyntaxKind.ThisKeyword ? [classAround(object)] : declarationsAt(object);
      for (const owner of owners) {
        const properties = values.get(owner) || new Map();
        const name = left.name?.text;
        values.set(owner, properties.set(name, [...(properties.get(name) || []), right]));
      }
    }
    return values;
  };
  let assigned;
  const assignedTo = (owner, name) => (assigned ??= assignments()).get(owner)?.get(name) || [];

  // The expressions that a declaration has its value from, or undefined for one that
  // has it in another way.
  const valuesOf = (node) => {
    if (ts.isShorthandPropertyAssignment(node)) return [node.name];
    if (isAssignment(node)) return [node.right];
    if (ts.isVariableDeclaration(node) || ts.isParameter(node)) return [node.initializer, ...assignedTo(node)];
    if (ts.isPropertyDeclaration(node)) return [node.initializer, ...assignedTo(node.parent, node.name.text)];

    return ts.isPropertyAssignment(node) ? [node.initializer] : undefined;
  };

  const known = new Map();
  const follow = (node) => {
    if (!node) return [];

    if (!known.has(node)) {
      // Two variables can have each other.
      known.set(node, []);
      known.set(node, once(placesOf(node)));
    }
    return known.get(node);
  };
  const followAll = (nodes) => nodes.flatMap(follow);

  const once = (places) => {
    const sure = new Set(places.filter((place) => !place.guess).map(({ node }) => node));
    return [...new Set(places.map(({ node }) => node))].map((node) => ({ node, guess: !sure.has(node) }));
  };

  const placesOf = (node) => {
    if (AROUND.has(node.kind)) return follow(node.expression);
    if (ts.isConditionalExpression(node)) return followAll([node.whenTrue, node.whenFalse]);
    if (ts.isIdentifier(node)) return followAll(declarationsAt(node));
    if (ts.isPropertyAccessExpression(node)) return ofProperty(node);
    if (ts.isElementAccessExpression(node)) return partsAt(follow(node.expression), literal(node.argumentExpression));
    if (ts.isBindingElement(node)) return [...followAll([node.initializer, ...assignedTo(node)]), ...ofBinding(node)];
    if (node.kind === SyntaxKind.GetAccessor) return followAll(returned(node));
    if (ts.isCallExpression(node)) return ts.isExpressionStatement(node.parent) ? ofDefinition(node) : ofCall(node);
    if (ts.isBinaryExpression(node) && !isAssignment(node)) return followAll(CHOOSING.has(node.operatorToken.kind) ? [node.left, node.right] : [node.right]);

    const values = valuesOf(node);
    return values || canHave(node) ? [{ node, guess: false }, ...followAll(values || [])] : [];
  };

  const literal = (key) => (ts.isStringLiteral(key) || ts.isNumericLiteral(key) ? key.text : undefined);

  // What places have under a key, or any element of an array when the code doesn't say
  // which.
  const partsAt = (places, key) => places.flatMap(({ node, guess }) => {
    const elements = ts.isArrayLiteralExpression(node) ? [...node.elements] : [];
    const parts = followAll([...(key === undefined ? elements : [elements[Number(key)]]), ...partsOf(node, key), ...assignedTo(node, key)]);
    return parts.map((part) => ({ ...part, guess: part.guess || guess }));
  });

  const ofProperty = ({ expression, name }) => {
    const owner = expression.kind === SyntaxKind.ThisKeyword ? classAround(expression) : undefined;
    return partsAt(owner ? [{ node: owner, guess: false }] : follow(expression), name.text);
  };

  // In `const { on: { first } } = shop`, the pattern around `first` has its value from
  // that of `on`.
  const ofBinding = (node) => {
    const { parent: pattern } = node;
    const whole = ts.isBindingElement(pattern.parent) ? ofBinding(pattern.parent) : follow(pattern.parent.initializer);
    return partsAt(whole, ts.isArrayBindingPattern(pattern) ? String([...pattern.elements].indexOf(node)) : (node.propertyName || node.name).text);
  };

  const functionsOf = (places) => places.map(({ node }) => node).filter((node) => ts.isFunctionLike(node) && node.body);

  const returned = ({ body }) => (ts.isBlock(body) ? below(body, (node) => ts.isReturnStatement(node) && Boolean(node.expression), ts.isFunctionLike).map((node) => node.expression) : [body]);

  // `Object.defineProperty(exports, "till", { get() { return till; } })` declares a
  // property.
  const ofDefinition = (node) => {
    const descriptor = follow(node.arguments[2]);
    return [...partsAt(descriptor, "value"), ...followAll(functionsOf(partsAt(descriptor, "get")).flatMap(returned))];
  };

  const ofCall = (node) => {
    const { expression: callee } = node;
    const values = [...node.arguments];
    const name = callee.getText(file);
    if (PASSING.has(name)) return follow(values[0]);
    if (name === MERGING) return followAll(values);

    const receiver = ts.isPropertyAccessExpression(callee) ? callee.expression : undefined;
    const functions = functionsOf(follow(callee));
    if (functions.length > 0) return functions.flatMap((each) => ofReturned(each, node, receiver));

    return within(followAll([receiver, ...values])).map((node) => ({ node, guess: true }));
  };

  // The nodes of places, and what a function of another file can take out of them: the
  // elements of an array, what a function returns, and what something like a `Map` gets.
  const within = (places, found = new Set()) => {
    for (const { node } of places.filter((place) => !found.has(place.node))) {
      found.add(node);
      if (ts.isArrayLiteralExpression(node)) within(followAll([...node.elements]), found);
      if (ts.isNewExpression(node) && follow(node.expression).length === 0) within(followAll([...(node.arguments || [])]), found);
      within(followAll(functionsOf([{ node }]).flatMap(returned)), found);
    }
    return [...found];
  };

  // What a function returns to a call. That can be what the call gives it.
  const ofReturned = (called, call, receiver) => {
    // A promise doesn't have what it brings.
    if (called.asteriskToken || (has(called, SyntaxKind.AsyncKeyword) && !ts.isAwaitExpression(call.parent))) return [];

    return followAll(returned(called)).flatMap((place) => {
      if (place.node.kind === SyntaxKind.ThisKeyword) return follow(receiver);

      const index = [...called.parameters].indexOf(place.node);
      return index < 0 ? [place] : follow(call.arguments[index]);
    });
  };

  // The places of what a declaration has, or an expression. A place is `named` when the
  // code gives the declaration no more than a name for it, as in `{ Part: Till }`.
  return (node) => {
    const values = valuesOf(node);
    if (!values) return follow(node).map((place) => ({ ...place, named: false }));

    return values.filter(Boolean).flatMap((value) => follow(value).map((place) => ({ ...place, named: NAMES.has(value.kind) })));
  };
};
