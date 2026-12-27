class OfNAME {
  //+
  pay(one, two) {
    return EXPRESSION;
  }
}
//-
function makeNAME(one, two) {
  return one ? makeNAME(two) : new OfNAME();
}
//+
export const NAME = makeNAME(EXPRESSION);
