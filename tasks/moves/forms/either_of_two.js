class OfNAME {
  //+
  pay(one, two) {
    return EXPRESSION;
  }
}
class OtherNAME {
  //+
  pay(one, two) {
    return EXPRESSION;
  }
  //+
  open(one, two) {
    return EXPRESSION;
  }
}
//-
const spareNAME = new OtherNAME();
//+
export const NAME = globalThis.open ? new OfNAME() : spareNAME;
