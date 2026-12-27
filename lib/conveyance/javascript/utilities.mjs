// The types that TypeScript has in its library and that people write around other types,
// such as `Readonly<Till>`. The reader reads each file without the library, which takes
// longer to read than most projects.

const UTILITIES = `
type Partial<T> = { [K in keyof T]?: T[K] };
type Required<T> = { [K in keyof T]-?: T[K] };
type Readonly<T> = { readonly [K in keyof T]: T[K] };
type Pick<T, K extends keyof T> = { [P in K]: T[P] };
type Exclude<T, U> = T extends U ? never : T;
type Extract<T, U> = T extends U ? T : never;
type Omit<T, K extends keyof any> = Pick<T, Exclude<keyof T, K>>;
type Record<K extends keyof any, T> = { [P in K]: T };
type NonNullable<T> = T & {};
type InstanceType<T extends abstract new (...args: any) => any> = T extends abstract new (...args: any) => infer R ? R : any;
type ReturnType<T extends (...args: any) => any> = T extends (...args: any) => infer R ? R : any;
type Awaited<T> = T extends { then(done: (value: infer V) => any): any } ? Awaited<V> : T;
interface Promise<T> { then(done: (value: T) => any): any }
`;

const NAMES = new RegExp(`\\b(?:${[...UTILITIES.matchAll(/^type (\w+)/gm)].map(([, name]) => name).join("|")})\\s*<`);

// Those types for a declaration file that uses one, or nothing.
export default (path, text) => (/\.d\.[cm]?ts$/.test(path) && NAMES.test(text) ? UTILITIES : undefined);
