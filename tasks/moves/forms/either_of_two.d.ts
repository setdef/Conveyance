declare class OfNAME {
  //+
  pay(one: number, two: string): unknown;
}
declare class OtherNAME {
  //+
  pay(one: number, two: string): unknown;
  //+
  open(one: number, two: string): unknown;
}
//+
export const NAME: OfNAME | OtherNAME;
