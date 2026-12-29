# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../new_texts"
require_relative "../typescript"

class JavaScriptTest < Minitest::Test
  include NewTexts

  def language = PinnedTypeScript::LANGUAGES.fetch(PinnedTypeScript::SIX)

  # What Conveyance finds in one module, `lib/shop.js` unless the ending says
  # otherwise.
  def plan(implementation, declarations, endings = %w[js d.ts])
    Conveyance::Plan.new(language, sources(implementation, declarations, endings), left: NOTHING_LEFT)
  end

  def sources(implementation, declarations, endings = %w[js d.ts])
    Conveyance::Sources.new(["lib/shop."].product(endings).map(&:join).zip([implementation, declarations]).to_h)
  end

  # Each move of a module without problems, as the lines it goes from and to.
  def moves(...)
    found = plan(...)

    assert_empty found.problems.map(&:to_s)
    found.moves.flat_map(&:landings).map { |landing| "#{landing.claim.name} #{landing.claim.place.line} -> #{landing.declaration.place.line}" }
  end

  def problems(...) = plan(...).problems.map(&:to_s)

  # Asserts that a move makes the files into these, and that a second one has nothing
  # to do.
  def assert_moved(before, after)
    moved = plan(*before)

    assert_empty moved.problems.map(&:to_s)
    assert_equal after, sources(*before).to_a.to_h.merge(new_texts(moved)).values
    assert_empty plan(*after).moves + plan(*after).problems
  end

  def assert_problem(message, implementation, declarations)
    assert_equal ["lib/shop.js:#{message}"], problems(implementation, declarations)
  end

  CHECKED = "has text in its comment, and also types or tags that TypeScript uses to check this file, because of @ts-check. Move the text by hand and leave the rest here, or take out what the check can do without."

  # Asserts that the comment on +name+ is a problem where TypeScript checks the file,
  # and only there.
  def assert_checked(name, implementation, declarations)
    found = problems("// @ts-check\n#{implementation}", declarations)

    assert_equal ["#{name} #{CHECKED}"], (found.map { |problem| problem.sub(%r{\Alib/shop\.js:\d+: }, "") }), implementation
    assert_empty problems(implementation, declarations), implementation
  end

  # What stays where it is, and is no problem.
  def assert_stays(implementation, declarations = "export function pay(amount: number): void;\n")
    found = plan(implementation, declarations)

    assert_empty found.moves.map(&:to_s) + found.problems.map(&:to_s), implementation
  end

  def test_a_comment_moves_whole_and_takes_the_margin_of_its_declaration
    assert_moved [<<~JS, <<~TS], [<<~MOVED_JS, <<~MOVED_TS]
      import { round } from "./round.js";

      /** The rate, as a {@link Till} has it. */
      export const rate = 1;

      /**
       * A till.
       *
       *     new Till().pay(1);
       *
       * @deprecated Use a card.
       */
      export class Till {
      \t/**
      \t * Pays.
      \t *   Indented.
      \t */
      \tpay(amount) {
      \t\t/** Not of the contract. */
      \t\tconst paid = round(amount);
      \t\treturn paid;
      \t}
      }
    JS
      export const rate: number;
      export class Till {
          pay(amount: number): number;
      }
    TS
      import { round } from "./round.js";

      export const rate = 1;

      export class Till {
      \tpay(amount) {
      \t\t/** Not of the contract. */
      \t\tconst paid = round(amount);
      \t\treturn paid;
      \t}
      }
    MOVED_JS
      /** The rate, as a {@link Till} has it. */
      export const rate: number;
      /**
       * A till.
       *
       *     new Till().pay(1);
       *
       * @deprecated Use a card.
       */
      export class Till {
          /**
           * Pays.
           *   Indented.
           */
          pay(amount: number): number;
      }
    MOVED_TS
  end

  def test_a_comment_with_code_on_its_lines_leaves_the_code
    assert_moved ["export class Till {\n  /** The total. */ total = 0;\n}\n/* eslint quotes: 0 */ /** Pays.\n */ export function pay() {}\n", "export class Till {\n  total: number;\n}\nexport function pay(): void;\n"],
      ["export class Till {\n  total = 0;\n}\n/* eslint quotes: 0 */\nexport function pay() {}\n", "export class Till {\n  /** The total. */\n  total: number;\n}\n/** Pays.\n */\nexport function pay(): void;\n"]
  end

  def test_a_comment_goes_above_the_directives_about_the_next_line
    ["// @ts-ignore", "// @ts-expect-error: later", "// eslint-disable-next-line no-explicit-any", "/* oxlint-disable-next-line */"].each do |directive|
      assert_moved ["/** Pays. */\nexport function pay() {}\n", "// Shop.\n// @ts-ignore\n#{directive}\nexport function pay(): void;\n"],
        ["export function pay() {}\n", "// Shop.\n/** Pays. */\n// @ts-ignore\n#{directive}\nexport function pay(): void;\n"]
    end
    assert_moved ["/** Pays. */\nexport function pay() {}\n", "// @ts-ignore\nexport function pay(): void;\n"], ["export function pay() {}\n", "/** Pays. */\n// @ts-ignore\nexport function pay(): void;\n"]
    assert_equal ["pay 1 -> 2"], moves("/** Pays. */\nexport function pay() {}\n", "// @ts-ignore\nexport function pay(): void;\n")
  end

  def test_an_empty_line_in_a_comment_gets_no_margin
    assert_moved ["export class Till {\n  /**\n   * Pays.\n\n   Then rests. */\n  pay() {}\n}\n", "export class Till {\n    pay(): void;\n}\n"],
      ["export class Till {\n  pay() {}\n}\n", "export class Till {\n    /**\n     * Pays.\n\n     Then rests. */\n    pay(): void;\n}\n"]
  end

  def test_finds_what_a_module_exports_under_each_form_of_its_name
    js = <<~JS
      /** A. */
      export const rate = 1;
      /** B. */
      function pay() {}
      /** C. */
      export default class Till {
        /** D. */
        constructor() {
          /** E. */
          this.total = 0;
        }
        /** F. */
        static open() {}
        /** G. */
        [Symbol.iterator]() {}
        /** H. */
        "two words"() {}
      }
      /** I. */
      Till.count = 1;
      /** J. */
      export const tax = {
        /** K. */
        rate: 1,
        /** L. */
        nested: Object.freeze({
          /** M. */
          deep() {},
        }),
      };
      export { pay as settle };
    JS
    ts = <<~TS
      export const rate: number;
      declare function pay(): void;
      export default class Till {
        constructor();
        total: number;
        static open(): void;
        [Symbol.iterator](): Iterator<number>;
        "two words"(): void;
        static count: number;
      }
      export const tax: {
        rate: number;
        nested: {
          deep(): void;
        };
      };
      export { pay as settle };
    TS

    assert_equal ["rate 1 -> 1", "tax 21 -> 11", "tax.rate 23 -> 12", "tax.nested 25 -> 13", "tax.nested.deep 27 -> 14", "settle 3 -> 2", "default 5 -> 3", "default#constructor 7 -> 4", "default.open 12 -> 6", "default#[Symbol.iterator] 14 -> 7", "default#two words 16 -> 8", "default#total 9 -> 5", "default.count 19 -> 9"].sort, moves(js, ts).sort
  end

  def test_finds_what_a_common_js_module_exports
    js = <<~JS
      /** A. */
      function pay() {}
      /** B. */
      function Till() {}
      /** C. */
      Till.prototype.open = function () {};
      module.exports = {
        pay,
        Till,
        settle: pay,
        /** D. */
        rate: 1,
      };
      /** E. */
      module.exports.tax = 2;
    JS
    ts = "export function pay(): void;\nexport class Till {\n  open(): void;\n}\nexport const rate: number;\nexport const tax: number;\n"

    assert_equal ["Till 3 -> 2", "Till#open 5 -> 3", "pay 1 -> 1", "rate 11 -> 5", "tax 14 -> 6"], moves(js, ts, %w[cjs d.cts]).sort
    assert_equal ["module.exports 1 -> 1", "fast 3 -> 3"], moves("/** Makes. */\nmodule.exports = function () {};\n/** Fast. */\nmodule.exports.fast = 1;\n", "declare function make(): void;\ndeclare namespace make {\n  let fast: number;\n}\nexport = make;\n", %w[cjs d.cts])
    assert_equal ["pay 1 -> 1"], moves("/** Pays. */\nexports.pay = () => {};\n", "export function pay(): void;\n", %w[cjs d.cts])
  end

  def test_finds_what_an_object_or_a_function_has_that_a_common_js_module_exports
    js = "/** Shops. */\nexports.shop = {\n  /** Pays. */\n  pay() {},\n};\n"
    ts = "export const shop: {\n  pay(): void;\n};\n"

    ["", "const shop = "].each { |start| assert_equal ["shop 1 -> 1", "shop.pay 3 -> 2"], moves(js.sub("exports", "#{start}exports"), ts, %w[cjs d.cts]), start }
    assert_equal ["lib/shop.cjs:1: pay(amount) has a comment of its own. Write it as a @param tag in the comment of the function."], problems("exports.pay = function (/** How much. */ amount) {};\n", "export function pay(amount: number): void;\n", %w[cjs d.cts])
  end

  def test_finds_what_a_function_gives_its_instances
    js = <<~JS
      /** A till. */
      function Till() {
        /** The total. */
        this.total = 0;
        const later = () => {
          /** The last sale. */
          this.last = 1;
        };
      }
      /** Opens. */
      Till.prototype.open = function () {
        /** Whether it is open. */
        this.opened = true;
        function help() {
          /** Not of a till. */
          this.helped = true;
        }
      };
      Till.prototype.sell = { handle() { /** Not of a till. */
        this.sold = 1;
      } };
      Object.defineProperty(Till.prototype, "rate", { value: 1 });
      /** The tax. */
      Object.defineProperty(Till.prototype, "tax", { value: 1 });
      Object.defineProperty(Till.prototype, name, { value: 1 });
      exports.Till = Till;
      function Drawer() {}
      Drawer.prototype = {
        /** Shuts. */
        shut() {},
      };
      exports.Drawer = Drawer;
    JS
    ts = <<~TS
      export class Till {
        total: number;
        last: number;
        open(): void;
        opened: boolean;
        rate: number;
        tax: number;
      }
      export class Drawer {
        shut(): void;
      }
    TS

    assert_equal ["Drawer#shut 29 -> 10", "Till 1 -> 1", "Till#last 6 -> 3", "Till#open 10 -> 4", "Till#opened 12 -> 5", "Till#tax 23 -> 7", "Till#total 3 -> 2"], moves(js, ts, %w[cjs d.cts]).sort
  end

  def test_finds_what_an_object_gets_later
    js = <<~JS
      const shop = {};
      /** Its tills. */
      shop.tills = {};
      /** Counts them. */
      shop.tills.count = () => 1;
      function open() {
        /** Not of the contract. */
        shop.tills.opened = true;
      }
      exports.shop = shop;
      /** The rate. */
      Object.defineProperty(exports, "rate", { value: 1 });
    JS
    ts = "export namespace shop {\n  namespace tills {\n    function count(): number;\n  }\n}\nexport const rate: number;\n"

    assert_equal ["rate 11 -> 6", "shop.tills 2 -> 2", "shop.tills.count 4 -> 3"], moves(js, ts, %w[cjs d.cts]).sort
    ["", "/** @type {{ tills: object }} */\n", "/** @type {import(\"./shop\").Shop} */\n"].each do |type|
      found = plan("#{type}const shop = { tills: {} };\n/** Counts them. */\nshop.tills.count = () => 1;\nexports.shop = shop;\n", ts, %w[cjs d.cts])

      assert_includes found.moves.flat_map { |move| move.comment.names.map(&:to_s) }, "shop.tills.count", type
    end
  end

  def test_finds_what_a_cast_object_has
    ts = "export const shop: {\n  pay(): void;\n};\n"

    assert_equal ["shop.pay 2 -> 2"], moves("export const shop = /** @type {const} */ ({\n  /** Pays. */\n  pay() {},\n});\n", ts)
    assert_equal ["shop.pay 3 -> 2"], moves("export const shop = /** @satisfies {object} */ (\n  {\n  /** Pays. */\n  pay() {},\n});\n", ts)
    assert_equal ["pay 1 -> 1"], moves("/** Pays.\n * @param amount How much. */\nfunction pay(amount) {}\nmodule.exports = /** @type {object} */ ({ pay });\n", "export function pay(amount: number): void;\n", %w[cjs d.cts])
  end

  def test_a_name_that_is_exported_in_the_middle_of_a_declaration_has_the_comment
    assert_equal ["rate 1 -> 1"], moves("/** The rate. */\nconst rate = (exports.rate = 1);\n", "export const rate: number;\n", %w[cjs d.cts])
    assert_equal ["rate 1 -> 1", "tax 1 -> 2"], moves("/** The rate. */\nexports.rate = exports.tax = 1;\n", "export const rate: number;\nexport const tax: number;\n", %w[cjs d.cts])
  end

  def test_the_first_name_of_something_is_the_one_listed
    assert_equal ["pay 2 -> 1"], moves("export { pay as charge };\n/** Pays. */\nexport function pay() {}\n", "export function pay(): void;\nexport { pay as charge };\n")
    assert_equal ["settle 1 -> 1"], moves("/** Pays. */\nfunction pay() {}\nexport { pay as settle, pay as charge };\n", "declare function pay(): void;\nexport { pay as charge, pay as settle };\n")
  end

  def test_the_tags_of_an_overload_are_no_parameters_of_their_own
    assert_problem "8: Till#pay #{CHECKED}", "// @ts-check\nexport class Till {\n  /**\n   * @overload\n   * @param {number} amount How much.\n   * @returns {void}\n   */\n  /** Pays.\n   * @param {number} amount How much. */\n  pay(amount) {}\n}\n", "export class Till {\n  pay(amount: number): void;\n}\n"
  end

  def test_a_file_without_exports_is_a_script_whatever_its_ending
    assert_equal ["pay 1 -> 1"], moves("/** Pays. */\nfunction pay() {}\n", "declare function pay(): void;\n", %w[mjs d.mts])
  end

  def test_a_link_to_a_name_that_nothing_declares_is_text
    js = "/** Pays. See {@link module} and {@link exports}. */\nexports.pay = () => {};\n"

    assert_equal ["pay 1 -> 1"], moves(js, "export function pay(): void;\n", %w[cjs d.cts])
  end

  def test_the_mark_that_a_compiler_leaves_in_a_module_is_no_export
    js = "/** The shop. */\nObject.defineProperty(exports, \"__esModule\", { value: true });\n/** Pays. */\nexports.pay = () => {};\n"

    assert_equal ["pay 3 -> 1"], moves(js, "export function pay(): void;\n", %w[cjs d.cts])
  end

  def test_a_function_that_is_its_prototypes_constructor_has_one_name
    js = "/** A till. */\nfunction Till() {}\nTill.prototype.constructor = Till;\n/** Opens. */\nTill.prototype.open = function () {};\nexports.Till = Till;\n"

    assert_equal ["Till 1 -> 1", "Till#open 4 -> 3"], moves(js, "export class Till {\n  constructor();\n  open(): void;\n}\n", %w[cjs d.cts])
  end

  def test_lists_the_comment_of_a_class_that_is_the_whole_module_once
    js = "/** A till. */\nmodule.exports = class Till {\n  /** Opens. */\n  open() {}\n};\n"

    assert_equal ["module.exports 1 -> 1", "module.exports#open 3 -> 2"], moves(js, "declare class Till {\n  open(): void;\n}\nexport = Till;\n", %w[cjs d.cts])
    assert_equal ["default 1 -> 1"], moves("/** A till. */\nexport default (class {});\n", "export default class Till {}\n")
  end

  def test_finds_the_methods_in_an_object_that_is_the_prototype
    js = "function Till() {}\nTill.prototype = {\n  constructor: Till,\n  /** Opens. */\n  open() {},\n};\n/** Closes. */\nTill.prototype.close = function () {};\nmodule.exports = Till;\n"

    assert_equal ["module.exports#open 4 -> 2", "module.exports#close 7 -> 3"].sort, moves(js, "declare class Till {\n  open(): void;\n  close(): void;\n}\nexport = Till;\n", %w[cjs d.cts]).sort
  end

  def test_finds_what_an_exported_instance_has
    js = "class Till {\n  /** Opens. */\n  open() {}\n}\nexport const till = new Till();\n"
    ts = "declare class Till {\n  open(): void;\n}\n"

    assert_equal ["till.open 2 -> 2"], moves(js, "#{ts}export const till: Till;\n")
    assert_equal ["default.open 2 -> 2"], moves(js.sub("export const till =", "export default"), "#{ts}declare const till: Till;\nexport default till;\n")
    assert_equal ["open 2 -> 2"], moves(js.sub("export const till", "module.exports"), "#{ts}declare const till: Till;\nexport = till;\n", %w[cjs d.cts])
    assert_problem "2: till.open has no declaration. Declare it in lib/shop.d.ts.", js, "export const till: object;\n"
  end

  def test_finds_what_an_exported_instance_inherits_and_is_given
    js = <<~JS
      class Drawer {
        /** Shuts. */
        shut() {}
      }
      class Till extends Drawer {}
      /** Opens. */
      Till.prototype.open = function () {};
      function Safe() {
        /** The total. */
        this.total = 0;
      }
      Object.defineProperty(Safe.prototype, "rate", { value: 1 });
      /** The tax. */
      Object.defineProperty(Safe.prototype, "tax", { value: 1 });
      export const till = new Till();
      export const safe = Object.freeze(new Safe());
    JS
    ts = <<~TS
      export const till: {
        shut(): void;
        open(): void;
      };
      export const safe: {
        total: number;
        tax: number;
      };
    TS

    assert_equal ["safe.tax 13 -> 7", "safe.total 9 -> 6", "till.open 6 -> 3", "till.shut 2 -> 2"], moves(js, ts).sort
  end

  TILL = "class Till {\n  /** Opens. */\n  open() {}\n}\n"

  TILL_TYPE = "declare class Till {\n  open(): void;\n}\n"

  def test_finds_what_an_exported_value_has_however_it_is_made
    [
      "function make() { return new Till(); }\nexport const till = make();",
      "const make = () => new Till();\nexport const till = make();",
      "const shop = { make() { return new Till(); } };\nexport const till = shop.make();",
      "function make(spare) {\n  if (spare) return spare;\n  return new Till();\n}\nexport const till = make();",
      "function make(count) { return count ? make(count - 1) : new Till(); }\nexport const till = make(1);",
      "async function make() { return new Till(); }\nexport const till = await make();",
      "export const till = (function () { const made = new Till(); return made; }());",
      "class Shop {\n  static till() { return (Shop.kept ??= new Till()); }\n}\nexport const till = Shop.till();",
      "class Shop {\n  static get till() { return new Till(); }\n}\nexport const till = Shop.till;",
      "export let till;\ntill = new Till();",
      "export let till;\nexport function start() { till ??= new Till(); }",
      "export let till;\ntill ||= new Till();",
      "export const till = Math.random() ? new Till() : null;",
      "export const till = new Till() || null;",
      "let spare;\nexport const till = (spare = new Till());",
      "const spare = new Till();\nexport const till = spare;",
      "Till.make = function () { return new this(); };\nexport const till = Till.make();",
    ].each { |made| assert_equal ["till.open 2 -> 2"], moves("#{TILL}#{made}\n", "#{TILL_TYPE}export const till: Till;\n"), made }
  end

  def test_finds_what_an_exported_value_has_that_is_part_of_another
    [
      "const spares = { first: new Till() };\nexport const till = spares.first;",
      "const spares = { first: new Till() };\nexport const till = spares[\"first\"];",
      "const make = () => ({ first: new Till() });\nexport const till = make().first;",
      "const spares = [null, new Till()];\nexport const till = spares[1];",
      "const spares = [new Till()];\nexport const till = spares[spares.length - 1];",
      "export const [, till] = [null, new Till()];",
      "const shop = { till: new Till() };\nexport const { till } = shop;",
      "const shop = { on: { first: new Till() } };\nexport const { on: { first: till } } = shop;",
      "const shop = {};\nexport const { till = Object.seal(new Till()) } = shop;",
      "const shop = {};\nexport let { till } = shop;\ntill = new Till();",
      "const shop = {};\nfunction start() { shop.till = new Till(); }\nexport const till = shop.till;",
      "class Shop {\n  constructor() { this.first = new Till(); }\n  till() { return this.first; }\n}\nexport const till = new Shop().till();",
      "export const till = Object.assign(new Till(), { rate: 1 });",
      "export const till = Object.seal(new Till());",
      "export const till = { ...new Till() };",
    ].each { |made| assert_equal ["till.open 2 -> 2"], moves("#{TILL}#{made}\n", "#{TILL_TYPE}export const till: Till;\n"), made }
  end

  # What an exported value doesn't have, though the code that makes it does.
  def test_leaves_the_comments_on_what_is_beside_the_value
    [
      "const tills = [new Till()];\nexport const till = tills.at;",
      "const tills = [null, new Till()];\nexport const till = tills[0];",
      "export const till = (new Till(), null);",
      "function make() {\n  function other() { return new Till(); }\n  return {};\n}\nexport const till = make();",
      "function* make() { return new Till(); }\nexport const till = make();",
      "async function make() { return new Till(); }\nexport const till = make();",
    ].each { |made| assert_stays "#{TILL}#{made}\n", "export const till: object;\n" }
  end

  def test_finds_what_a_field_gets_later
    js = "#{TILL}export class Shop {\n  till = null;\n  constructor() { this.till = new Till(); }\n}\n"
    ts = "#{TILL_TYPE}export class Shop {\n  till: Till;\n}\n"

    assert_equal ["Shop#till.open 2 -> 2"], moves(js, ts)
    assert_stays js.sub("this.till =", "function help() { this.till =").sub("(); }\n}", "(); } }\n}"), ts
  end

  def test_finds_what_a_function_passes_on
    [
      "function same(value) { return value; }\nexport const till = same(new Till());",
      "class Safe extends Till {\n  shut() { return this; }\n}\nexport const till = new Safe().shut();",
    ].each { |made| assert_equal ["till.open 2 -> 2"], moves("#{TILL}#{made}\n", "#{TILL_TYPE}export const till: Till;\n"), made }
  end

  def test_finds_what_a_function_gives_to_what_it_returns
    js = "function make() {\n  const made = {};\n  /** Opens. */\n  made.open = () => {};\n  function later() {\n    /** Not of the contract. */\n    made.shut = () => {};\n  }\n  return made;\n}\nexport const till = make();\n"

    assert_equal ["till.open 3 -> 2"], moves(js, "export const till: {\n  open(): void;\n};\n")
  end

  def test_finds_what_a_made_value_has_where_it_is_the_whole_module
    js = "#{TILL}function make() { return new Till(); }\n"

    assert_equal ["default.open 2 -> 2"], moves("#{js}export default make();\n", "#{TILL_TYPE}declare const till: Till;\nexport default till;\n")
    assert_equal ["open 2 -> 2"], moves("#{js}module.exports = make();\n", "#{TILL_TYPE}declare const till: Till;\nexport = till;\n", %w[cjs d.cts])
    assert_equal ["till.open 2 -> 2"], moves("#{js}exports.till = void 0;\nexports.till = make();\n", "#{TILL_TYPE}export const till: Till;\n", %w[cjs d.cts])
  end

  def test_finds_what_a_value_has_that_a_module_defines
    ["value: make()", "enumerable: true, get() { return make(); }", "get: function () { return make(); }"].each do |descriptor|
      js = "#{TILL}function make() { return new Till(); }\nObject.defineProperty(exports, \"till\", { #{descriptor} });\nObject.defineProperty(exports, \"rate\", descriptor);\n"

      assert_equal ["till.open 2 -> 2"], moves(js, "#{TILL_TYPE}export const till: Till;\nexport const rate: object;\n", %w[cjs d.cts]), descriptor
    end
  end

  def test_a_module_can_export_itself
    parts = (1..30).map { |number| "shop.part#{number} = Part#{number};\n" }.join
    js = "function shop() {}\n#{parts}/** Opens. */\nshop.open = () => {};\nmodule.exports = shop;\nshop.default = shop;\n"

    assert_equal ["open 32 -> 3"], moves(js, "declare function shop(): void;\ndeclare namespace shop {\n  function open(): void;\n}\nexport = shop;\n", %w[cjs d.cts])
  end

  def test_finds_what_a_made_value_has_where_something_else_has_it
    js = "#{TILL}function make() { return new Till(); }\n"

    assert_equal ["shop.till.open 2 -> 2"], moves("#{js}export const shop = { till: make() };\n", "#{TILL_TYPE}export const shop: { till: Till };\n")
    assert_equal ["Shop#till.open 2 -> 2"], moves("#{js}export class Shop {\n  till = make();\n}\n", "#{TILL_TYPE}export class Shop {\n  till: Till;\n}\n")
  end

  # As a compiler writes a class for an old browser.
  def test_finds_what_a_class_has_that_a_function_returns
    js = <<~JS
      /** A till. */
      var Till = (function () {
        function Till(
        /** What people call it. */
        name) {
          this.name = name;
        }
        /** Opens. */
        Till.prototype.open = function () {};
        return Till;
      }());
      exports.Till = Till;
      exports.till = new Till("first");
    JS
    ts = "export class Till {\n  name: string;\n  constructor(name: string);\n  open(): void;\n}\nexport const till: Till;\n"

    assert_equal ["Till 1 -> 1", "till.open 8 -> 4"], moves(js, ts, %w[cjs d.cts]).sort
  end

  def test_finds_what_either_of_two_values_has
    js = "class Till {\n  /** Opens. */\n  open() {}\n}\nclass Safe {\n  /** Locks. */\n  lock() {}\n}\nexport const kept = Math.random() ? new Till() : new Safe();\n"
    ts = "export const kept: {\n  open?(): void;\n  lock?(): void;\n};\n"

    assert_equal ["kept.lock 6 -> 3", "kept.open 2 -> 2"], moves(js, ts).sort
    assert_equal ["kept.lock 6 -> 5", "kept.open 2 -> 2"], moves(js, "#{TILL_TYPE}declare class Safe {\n  lock(): void;\n}\nexport {};\nexport const kept: Till | Safe;\n").sort
  end

  def test_two_values_that_have_each_other_have_an_end
    assert_equal ["till.open 2 -> 2"], moves("#{TILL}let spare = new Till();\nexport let till = spare;\nspare = till;\n", "#{TILL_TYPE}export let till: Till;\n")
    assert_stays "export const till = Math.random() ? new till() : null;\n", "export const till: object;\n"
  end

  def test_stops_at_what_a_made_value_has_without_a_declaration
    assert_problem "2: till.open has no declaration. Declare it in lib/shop.d.ts.", "#{TILL}function make() { return new Till(); }\nexport const till = make();\n", "export const till: object;\n"
    ["Object.seal(new Till())", "Object.assign({}, new Till())", "spare"].each { |made| assert_problem "2: till.open has no declaration. Declare it in lib/shop.d.ts.", "#{TILL}const spare = new Till();\nexport const till = #{made};\n", "export const till: object;\n" }
  end

  def test_tells_two_classes_apart_that_have_a_method_of_one_name
    js = "class Till {\n  /** Opens. */\n  open() {}\n}\nclass Safe {\n  /** Opens with a key. */\n  open() {}\n}\nconst make = (open) => (open ? new Till() : new Safe());\nexport const kept = make(true);\n"
    ts = "declare class Till {\n  open(): void;\n}\ndeclare class Safe {\n  open(): void;\n}\nexport {};\n"

    assert_moved [js, "#{ts}export const kept: Till | Safe;\n"], [js.gsub(%r{  /\*\* .* \*/\n}, ""), "declare class Till {\n  /** Opens. */\n  open(): void;\n}\ndeclare class Safe {\n  /** Opens with a key. */\n  open(): void;\n}\nexport {};\nexport const kept: Till | Safe;\n"]
    assert_problem "2: kept.open is declared more than once, at lib/shop.d.ts:2 and lib/shop.d.ts:5. Move its comment by hand onto the one that it documents.", js.sub("  /** Opens with a key. */\n", "").gsub("Till", "Drawer"), "#{ts}export const kept: Till | Safe;\n"
  end

  # Each has what `Till` has, or a part of it.
  TYPES = <<~TYPES.lines(chomp: true).freeze
    Till | null
    Till | undefined
    Till | (() => void)
    (Till & { rate: number }) | null
    Till & { rate: number }
    Kept
    Maybe<Till>
    Wider
    Shop["till"]
    Box<Till>["till"]
    If<Till>
    typeof spare
    { [K in keyof Till]: Till[K] }
    InstanceType<typeof Till>
    InstanceType<Maker>
    ReturnType<typeof make>
    Awaited<ReturnType<typeof load>>
    Readonly<Till>
    Partial<Till>
    Required<Till>
    Pick<Till, "open">
    Omit<Till, "rate">
    NonNullable<Till | null>
    Exclude<Till | string, string>
    Extract<Till | string, object>
    Record<"rate", string> & Till
  TYPES

  def test_finds_what_a_value_has_through_each_way_to_write_its_type
    js = "#{TILL}const make = () => new Till();\nexport const till = make();\n"
    ts = <<~TS
      #{TILL_TYPE.chomp}
      type Kept = Till | null;
      type Maybe<T> = T | null;
      type If<T> = T extends object ? T : never;
      type Maker = new () => Till;
      interface Wider extends Till { rate: number }
      interface Box<T> { till: T }
      interface Shop { till: Till }
      declare const spare: Till;
      declare function make(): Till;
      declare function load(): Promise<Till>;
      export {};
    TS

    TYPES.each { |type| assert_equal ["till.open 2 -> 2"], moves(js, "#{ts}export const till: #{type};\n"), type }
  end

  def test_finds_what_the_instances_have_of_a_class_that_a_value_is
    js = "class Till {\n  /** Makes. */\n  constructor() {}\n  /** Opens. */\n  open() {}\n}\nconst same = (value) => value;\nexport const Kept = same(Till);\n"
    ts = "declare class Till {\n  constructor();\n  open(): void;\n}\ninterface Maker {\n  new (): Till;\n}\nexport {};\n"

    ["typeof Till", "typeof Till | null", "Readonly<typeof Till> & typeof Till"].each { |type| assert_equal ["Kept#constructor 2 -> 2", "Kept#open 4 -> 3"], moves(js, "#{ts}export const Kept: #{type};\n").sort, type }
    assert_equal ["Kept#constructor 2 -> 6", "Kept#open 4 -> 3"], moves(js, "#{ts}export const Kept: Maker;\n").sort
    assert_equal ["Kept#open 4 -> 3"], moves(js.sub("/** Makes. */", ""), "#{ts}export const Kept: new () => Till;\n")
  end

  def test_finds_what_something_has_whose_type_depends_on_where_it_is
    js = "#{TILL}class Safe {\n  /** Locks. */\n  lock() {}\n}\nexport const shop = { one: { kept: new Till() }, two: { kept: new Safe() } };\n"
    ts = "#{TILL_TYPE}declare class Safe {\n  lock(): void;\n}\ninterface Box<T> {\n  kept: T | null;\n  next: Box<Box<T>>;\n}\nexport {};\nexport const shop: { one: Box<Till>; two: Readonly<Box<Safe>> };\n"

    assert_equal ["shop.one.kept.open 2 -> 2", "shop.two.kept.lock 6 -> 5"], moves(js, ts).sort
  end

  def test_the_order_of_two_things_of_one_class_does_not_matter
    js = "class Drawer {\n  /** Opens. */\n  open() {}\n}\nclass Till {\n  drawer = new Drawer();\n}\nexport const shop = { card: new Till(), cash: new Till() };\n"
    ts = "declare class Drawer {\n  open(): void;\n}\ndeclare class Till {\n  drawer: Drawer;\n}\nexport {};\nexport const shop: { cash: Till; card: Till };\n"

    assert_equal ["shop.card.drawer.open 2 -> 2"], moves(js, ts)
  end

  def test_says_what_to_do_when_the_type_is_from_another_file
    js = "#{TILL}const make = () => new Till();\nexport const till = make();\nexport const shop = { till };\n"

    [
      "import { Till } from \"./till\";\nexport const till: Till;\n",
      "import { Till } from \"./till\";\nexport const till: Till | null;\n",
      "export const till: import(\"./till\").Till;\n",
      "export const till: Till;\n",
      "import { Base } from \"./till\";\ninterface Kept extends Base { rate: number }\ninterface Till extends Kept, Till {}\nexport const till: Till;\n",
    ].each do |ts|
      assert_problem "2: till.open has no declaration in lib/shop.d.ts, since the type at lib/shop.d.ts:#{ts.lines.size} is from another file. Move the comment by hand to where that type declares it, or start it with /* to keep it here.", js, ts
      assert_stays js.sub("/** Opens", "/* Opens"), ts
    end
    ["export const till: any;\n", "export const tills: Till;\nexport const till: object;\n", "interface Wider extends Narrow {}\ninterface Narrow { rate: number }\nexport const till: Wider;\n"].each { |ts| assert_problem "2: till.open has no declaration. Declare it in lib/shop.d.ts.", js, ts }
  end

  def test_a_type_from_another_file_is_about_no_other_name
    js = "#{TILL}const make = () => new Till();\nexport const till = make();\nexport const tills = make();\nexport const other = wrap(new Till());\n"
    ts = "import { Till } from \"./till\";\nexport const till: { open(): void }[\"open\"];\nexport const other: Till;\n"

    assert_problem "2: till.open has no declaration. Declare it in lib/shop.d.ts.", js, ts
    assert_problem "2: Kept#open has no declaration in lib/shop.d.ts, since the type at lib/shop.d.ts:1 is from another file. Move the comment by hand to where that type declares it, or start it with /* to keep it here.", "#{TILL}const same = (value) => value;\nexport const Kept = same(Till);\n", "export const Kept: typeof Till;\n"
    assert_stays "#{TILL}export const other = wrap(new Till());\n", ts
  end

  def test_a_type_of_typescripts_library_is_no_name_of_the_file
    js = "/** Pays. See {@link Readonly}. */\nexport const pay = 1;\n"

    assert_equal ["pay 1 -> 2"], moves(js, "interface Till { rate: number }\nexport const pay: Readonly<Till>;\n")
    assert_equal ["till 1 -> 2"], moves("/** A till. */\nvar till = {};\n", "interface Till { rate: number }\ndeclare var till: Readonly<Till>;\n")
  end

  # The name of a class on the way to it doesn't make up for a value that has it.
  def test_stops_at_what_a_value_has_that_something_else_only_names
    till = "class Till {\n  on = {\n    /** Opens. */\n    open() {},\n  };\n}\nfunction make() { return new Till(); }\nconst spare = new Till();\n"

    assert_problem "3: shop.till.on.open has no declaration. Declare it in lib/shop.d.ts.", "#{till}export const shop = { spare, till: make() };\n", "export const shop: object;\n"
    assert_problem "3: Shop#till.on.open has no declaration. Declare it in lib/shop.d.ts.", "#{till}export class Shop {\n  till = spare;\n  constructor() { this.till = make(); }\n}\n", "export class Shop {}\n"
  end

  # Such as what a module exports for its tools.
  def test_an_object_with_the_name_of_something_stops_at_nothing
    js = "class Till {\n  /** Opens. */\n  open() {}\n  /** For the tests. */\n  reset() {}\n  /** Of all. */\n  static count(/** Of what. */ kind) {}\n}\nexport const parts = { Till, Other: Till };\n"

    assert_stays js, "export const parts: object;\n"
    assert_equal ["parts.Till#open 2 -> 2"], moves(js, "#{TILL_TYPE}export const parts: { Till: typeof Till };\n")
  end

  def test_a_property_that_gets_the_name_of_something_later_stops_at_nothing
    js = "class Till {\n  /** Opens. */\n  open() {}\n}\nexport default class Shop {\n  constructor() {\n    this.till = null;\n  }\n  start() {\n    const till = new Till();\n    this.till = till;\n  }\n}\n"

    assert_stays js, "export default class Shop {\n  start(): void;\n}\n"
  end

  def test_leaves_the_comment_on_a_constant_that_a_property_has_as_its_value
    js = "/** In percent. */\nconst RATE = 5;\nexport class Till {\n  constructor() { this.rate = RATE; }\n}\nTill.first = RATE;\n"
    ts = "export class Till {\n  static first: number;\n  constructor();\n  rate: number;\n}\n"

    assert_stays js, ts
    assert_stays js.sub("export class", "export default class"), ts.sub("export class", "export default class")
    assert_empty plan("/** In percent. */\nconst RATE = 5;\nmodule.exports = class {\n  constructor() { this.rate = RATE; }\n};\n", "declare class Till {\n  rate: number;\n}\nexport = Till;\n", %w[cjs d.cts]).moves
    assert_equal ["Till#pay 1 -> 2"], moves("/** Pays. */\nfunction pay() {}\nexport function Till() {}\nTill.prototype.pay = pay;\n", "export class Till {\n  pay(): void;\n}\n")
  end

  def test_a_value_with_too_many_names_ends_no_run
    names = (1..5000).map { |number| "const till#{number} = till#{number - 1};\n" }.join

    assert_equal ["rate 1 -> 1"], moves("/** The rate. */\nexport const rate = 1;\nconst till0 = {};\n#{names}export const till = till5000;\n", "export const rate: number;\nexport const till: object;\n")
  end

  def test_takes_out_a_part_of_what_a_function_from_elsewhere_gets
    js = "export const till = wrap({ first: {\n  /** Opens. */\n  open() {},\n} }).first;\n"

    assert_equal ["till.open 2 -> 2"], moves(js, "export const till: {\n  open(): void;\n};\n")
    assert_stays js, "export const till: object;\n"
  end

  def test_goes_by_the_names_in_what_a_function_from_elsewhere_gets
    js = "import { wrap } from \"./wrap.js\";\nexport const till = wrap({\n  /** Opens. */\n  open() {},\n  /** For the wrapper. */\n  retries: 3,\n}).on();\n"

    assert_equal ["till.open 3 -> 2"], moves(js, "export const till: {\n  open(): void;\n};\n")
    assert_stays js, "export const till: object;\n"
  end

  def test_goes_into_what_a_function_from_elsewhere_gets
    [
      "const tills = [new Till()];\nexport const till = tills.find(isOpen);",
      "const tills = new Map([[\"first\", new Till()]]);\nexport const till = tills.get(\"first\");",
      "export const till = once(() => new Till());",
      "function make() { return make; }\nexport const till = wrap(make, [new Till()]);",
    ].each { |made| assert_equal ["Till#open 2 -> 2"], moves("#{TILL}#{made}\n", "#{TILL_TYPE}export const till: Till;\n"), made }
  end

  def test_a_class_of_the_file_does_not_pass_on_what_it_gets
    js = "#{TILL}export const till = wrap(new Till({\n  /** Opens it in a different way. */\n  open() {},\n}));\n"

    assert_equal ["Till#open 2 -> 2"], moves(js, "#{TILL_TYPE}export const till: Till;\n")
  end

  def test_what_a_function_from_elsewhere_may_pass_on_stops_at_nothing
    js = "export const till = wrap({\n  /** Opens. */\n  open(/** Who does. */ name) {},\n});\n"

    assert_stays js, "export const till: {\n  /** Opens the drawer. */\n  open(name: string): void;\n};\n"
    assert_stays js, "export const till: { open(name: string): void };\n"
    assert_stays js, "export const till: {\n  open(name: string): void;\n  open(): void;\n};\n"
    assert_stays js.sub("Opens.", "Opens like {@link help}.").concat("function help() {}\n"), "export const till: {\n  open(name: string): void;\n};\n"
    assert_equal ["till.open 2 -> 2"], moves(js, "export const till: {\n  open(name: string): void;\n};\n")
    assert_equal ["till.open 2 -> 3"], moves(js, "export const till: {\n  /** Opens. */\n  open(name: string): void;\n};\n")
  end

  def test_a_guess_that_leads_to_two_declarations_needs_both_of_them_free
    js = "const kept = {\n  /** Opens. */\n  open() {},\n};\nexport const cash = wrap(kept);\nexport const card = wrap(kept);\n"
    ts = "export const cash: {\n  open(): void;\n};\nexport const card: {\n  /** Opens the drawer. */\n  open(): void;\n};\n"

    assert_stays js, ts
    assert_equal ["card.open 2 -> 6", "cash.open 2 -> 2"], moves(js, ts.sub("Opens the drawer.", "Opens.")).sort
  end

  def test_the_names_that_a_module_exports_count_before_those_on_the_way_to_something
    js = "export class Till {\n  /** Opens. */\n  open() {}\n}\nexport const parts = { Till };\nexport const till = wrap(new Till());\n"
    ts = "export class Till {\n  open(): void;\n}\ndeclare class Part {\n  /** Opens the part. */\n  open(): void;\n}\nexport const parts: { Till: typeof Part };\nexport const till: Part;\n"

    assert_equal ["Till#open 2 -> 2"], moves(js, ts)
  end

  def test_an_instance_does_not_have_what_makes_it
    assert_stays "class Till {\n  /** Makes. */\n  constructor(/** What people call it. */ name) { this.name = name; }\n}\nexport const till = new Till();\n", "declare class Till {\n  name: string;\n  constructor(name: string);\n}\nexport const till: Till;\n"
  end

  def test_stops_when_a_declaration_is_also_that_of_something_without_a_comment
    js = "export const cash = {\n  /** Opens the drawer. */\n  open() {},\n};\nexport const card = {\n  open() {},\n};\n"
    ts = "interface Till {\n  open(): void;\n}\nexport const cash: Till;\nexport const card: Till;\n"

    assert_problem "2: cash.open is declared at lib/shop.d.ts:2, which declares card.open too, so card.open would get its comment. Declare the two apart, or give them the same comment.", js, ts
    assert_equal ["card.open 6 -> 2", "cash.open 2 -> 2"], moves(js.sub("= {\n  open", "= {\n  /** Opens the drawer. */\n  open"), ts).sort
    assert_equal ["cash.open 2 -> 2"], moves(js.sub("export const card", "const card"), ts)
  end

  def test_stops_when_a_property_shares_a_declaration_with_one_that_has_no_comment
    js = "export const cash = {\n  /** In cents. */\n  get total() { return 1; },\n};\nexport const card = {\n  get total() { return 2; },\n};\n"
    ts = "interface Till {\n  total: number;\n}\nexport const cash: Till;\nexport const card: Till;\n"

    assert_problem "2: cash.total is declared at lib/shop.d.ts:2, which declares card.total too, so card.total would get its comment. Declare the two apart, or give them the same comment.", js, ts
  end

  def test_a_declaration_file_can_start_with_a_byte_order_mark
    assert_moved ["/** Pays. */\nexport function pay() {}\n", "\uFEFFexport function pay(): void;\n"],
      ["export function pay() {}\n", "\uFEFF/** Pays. */\nexport function pay(): void;\n"]
  end

  def test_one_message_for_a_comment_on_a_function_that_is_declared_more_than_once
    ts = "/** Charges. */\nexport function pay(amount: number): void;\nexport function pay(amount: string): void;\n"

    assert_problem "1: pay is declared more than once, at lib/shop.d.ts:2 and lib/shop.d.ts:3. Move its comment by hand onto the one that it documents.", "/** Pays. */\nexport function pay(amount) {}\n", ts
  end

  def test_explains_only_the_comments_that_have_several_declarations_to_go_to
    js = "export function pay(/** How much. */ amount) {}\n/** Pays. */\nexport function refund() {}\n"

    assert_empty language.read(sources(js, "export function pay(amount: number): void;\nexport function refund(): void;\n")).comments.flat_map(&:explained)
  end

  def test_pairs_each_kind_of_file_with_its_declarations
    [%w[js d.ts], %w[jsx d.ts], %w[mjs d.mts], %w[cjs d.cts]].each do |endings|
      assert_equal ["pay 1 -> 1"], moves("/** Pays. */\nexport function pay() {}\n", "export function pay(): void;\n", endings), endings.first
    end
  end

  def test_finds_a_declaration_through_the_type_of_what_is_exported
    js = "export const shop = {\n  /** Pays. */\n  pay() {},\n};\n/** Till. */\nexport class Till {\n  /** Opens. */\n  open() {}\n}\n"
    ts = "export interface Shop {\n  pay(): void;\n  parent: Shop;\n}\nexport const shop: Shop;\nexport interface Till {\n  open(): void;\n}\nexport const Till: { new (): Till };\n"

    assert_equal ["shop.pay 2 -> 2", "Till 5 -> 9", "Till#open 7 -> 7"], moves(js, ts)
  end

  # The files that a run is about, as --only chooses them.
  Only = Data.define(:files) do
    def include?(file) = files.include?(file)
  end

  def test_a_run_about_one_file_moves_its_comments_and_passes_over_a_problem_elsewhere
    files = { "a.js" => "/** One. */\nexport const one = 1;\n", "a.d.ts" => "export const one: number;\n", "b.js" => "/** Two. */\nexport const two = 2;\n", "b.d.ts" => "export {};\n" }
    plan = -> (chosen) { Conveyance::Plan.new(language, Conveyance::Sources.new(files), selection: Only.new(files: [chosen]), left: NOTHING_LEFT) }

    ["a.js", "a.d.ts"].each { |chosen| assert_equal [["a.js:1: one -> a.d.ts:1"], []], [plan.(chosen).moves.map(&:to_s), plan.(chosen).problems], chosen }
    assert_equal ["b.js:1: two has no declaration. Declare it in b.d.ts."], plan.("b.js").problems.map(&:to_s)
  end

  def test_two_modules_can_export_the_same_name
    files = { "a.js" => "/** One. */\nexport default 1;\n", "a.d.ts" => "declare const one: number;\nexport default one;\n", "b.js" => "/** Two. */\nexport default 2;\n", "b.d.ts" => "export {};\n" }
    plan = Conveyance::Plan.new(language, Conveyance::Sources.new(files), left: NOTHING_LEFT)

    assert_equal ["b.js:1: default has no declaration. Declare it in b.d.ts."], plan.problems.map(&:to_s)
    assert_equal ["a.js:1: default -> a.d.ts:1"], plan.moves.map(&:to_s)
  end

  def test_two_scripts_can_declare_the_same_name
    files = { "a.js" => "/** One. */\nfunction pay() {}\n", "a.d.ts" => "declare function pay(): void;\n", "b.js" => "/** Two. */\nfunction pay() {}\n", "b.d.ts" => "declare function pay(): void;\n" }

    assert_equal ["a.js:1: pay -> a.d.ts:1", "b.js:1: pay -> b.d.ts:1"], Conveyance::Plan.new(language, Conveyance::Sources.new(files), left: NOTHING_LEFT).moves.map(&:to_s)
  end

  def test_a_script_beside_the_declarations_of_a_module_exports_nothing
    assert_stays "/** Pays. */\nfunction pay() {}\n"
  end

  def test_two_files_can_have_one_declaration_file
    files = { "a.js" => "/** One. */\nexport const one = 1;\n", "a.jsx" => "/** Two. */\nexport const two = 2;\n", "a.d.ts" => "export const one: number;\nexport const two: number;\n" }
    plan = Conveyance::Plan.new(language, Conveyance::Sources.new(files), left: NOTHING_LEFT)

    assert_equal [["a.js:1: one -> a.d.ts:1", "a.jsx:1: two -> a.d.ts:2"], []], [plan.moves.map(&:to_s), plan.problems]
  end

  def test_a_comment_that_two_names_lead_to_is_listed_once_for_each_declaration
    js = "/** A till. */\nclass Till {\n  /** Opens. */\n  open() {}\n}\nexport default Till;\nexport { Till };\n"

    assert_equal ["Till 1 -> 1", "Till#open 3 -> 2"], moves(js, "export class Till {\n  open(): void;\n}\nexport default Till;\n")
    assert_equal ["default 1 -> 1", "default#open 3 -> 2"], moves(js, "export default class Till {\n  open(): void;\n}\n")
    assert_equal ["Till 1 -> 1", "default 1 -> 2"], moves("/** A till. */\nclass Till {}\nexport default Till;\nexport { Till };\n", "export class Till {}\nexport default class Other {}\n")
  end

  def test_a_getter_and_a_setter_each_have_a_comment
    js = "export class Till {\n  /** Reads. */\n  get total() { return 1; }\n  /** Writes. */\n  set total(total) {}\n}\n"

    assert_equal ["Till#total 2 -> 2", "set Till#total 4 -> 3"], moves(js, "export class Till {\n  get total(): number;\n  set total(total: number);\n}\n")
    assert_equal ["lib/shop.js:4: set Till#total gets a different comment at lib/shop.js:2 for the same declaration, lib/shop.d.ts:2. Make the two the same."], problems(js, "export class Till {\n  total: number;\n}\n")
    assert_equal ["Till#total 2 -> 2", "set Till#total 4 -> 2"], moves(js.sub("Writes", "Reads"), "export class Till {\n  total: number;\n}\n")
  end

  def test_leaves_what_documents_nothing_that_the_module_exports
    assert_stays <<~JS
      /** Helps. */
      function help() {}

      export class Till {
        /** Slots. */
        #slots = 3;
        /**
         * The drawer.
         * @private
         */
        drawer = 1;
        open() { /** Pays. */ help(); }
      }
      export * from "./other.js";
      /** At the end. */
    JS
  end

  def test_leaves_the_comment_on_what_an_object_only_uses
    assert_stays "/** In percent. */\nconst RATE = 5;\nexport const tax = { rate: RATE, on: { RATE } };\n", "export const tax: { rate: number };\n"
    assert_equal ["tax.rate 4 -> 2"], moves("/** In percent. */\nconst RATE = 5;\nexport const tax = {\n  /** The rate. */\n  rate: RATE,\n};\n", "export const tax: {\n  rate: number;\n};\n")
  end

  def test_a_default_object_exports_the_names_in_it
    assert_equal ["default.pay 1 -> 2"], moves("/** Pays. */\nfunction pay() {}\nexport default { pay };\n", "declare const shop: {\n  pay(): void;\n};\nexport default shop;\n")
  end

  def test_leaves_what_is_about_the_file
    ["@module shop", "The shop.\n * @packageDocumentation", "@file Sells.", "@fileoverview Sells.", "@fileOverview Sells.", "@overview Sells."].each do |text|
      assert_stays "/**\n * #{text}\n */\nexport function pay() {}\n"
    end
  end

  def test_leaves_an_empty_comment
    ["/** */", "/***/", "/**\n *\n */"].each { |comment| assert_stays "#{comment}\nexport function pay() {}\n" }
  end

  def test_leaves_a_notice_that_a_blank_line_is_below
    ["Copyright 2026 Shop", "@license MIT", "@licence MIT", "@copyright Shop", "@preserve Shop", "SPDX-License-Identifier: MIT"].each do |notice|
      assert_stays "/** #{notice} */\n \nexport function pay() {}\n"
      assert_problem "1: pay has a license or copyright notice in its comment. Put the notice in another comment, with a blank line below it.", "/** Pays.\n * #{notice} */\nexport function pay() {}\n", "export function pay(): void;\n"
    end
  end

  def test_leaves_the_directives_of_tools
    ["@ts-nocheck", "@jsx h", "@jsxImportSource preact", "@jest-environment jsdom", "@vitest-environment jsdom", "@flow", "@format", "prettier-ignore", "eslint-disable no-alert", "biome-ignore lint/style/useConst: later", "biome-ignore-all format: by hand", "istanbul ignore next", "c8 ignore start", "@__PURE__", "tslint:disable", "webpackChunkName: \"shop\"", "@ts-check\n * @jsx h"].each do |directive|
      assert_stays "/** #{directive} */\nexport function pay() {}\n"
      assert_problem "1: pay has a directive for a tool in its comment. Put the directive in another comment, which starts with // or /*.", "/** Pays.\n * #{directive} */\nexport function pay() {}\n", "export function pay(): void;\n"
    end
  end

  def test_words_that_only_look_like_a_directive_are_documentation
    ["Uses node:fs.", "node:fs is what it reads with.", "auto-enable the till.", "A file, a module, or a @module.", "eslint reads this."].each do |text|
      assert_equal ["pay 1 -> 1"], moves("/** #{text} */\nexport function pay() {}\n", "export function pay(): void;\n"), text
    end
  end

  def test_a_comment_that_declares_a_type_documents_nothing_else
    assert_moved ["/** @typedef {number} Cents A price. */\n\n/** Pays. */\nexport function pay() {}\n", "export type Cents = number;\nexport function pay(): void;\n"],
      ["/** @typedef {number} Cents A price. */\n\nexport function pay() {}\n", "export type Cents = number;\n/** Pays. */\nexport function pay(): void;\n"]
    assert_stays "/** @callback Paid */\nexport function pay() {}\n"
    assert_stays "/** @import { Till } from \"./till.js\" */\nexport function pay() {}\n"
  end

  def test_leaves_a_comment_that_has_only_types
    ["@param {number} amount", "@param {{ cents: number }} amount\n * @returns {void}", "@param {object} amount\n * @param {number} amount.cents", "@type {(amount: number) => void}", "@template T", "@class", "@enum {number}", "@enum {{ cents: number }}", "@param amount"].each do |tags|
      assert_stays "/**\n * #{tags}\n */\nexport function pay(amount) {}\npay(1);\n"
    end
    assert_stays "/** @extends {Till<number>} */\nexport class Card extends Till {\n  /** @type {number} */\n  total = 1;\n  pay(/** @type {number} */ amount) {}\n}\n", "/** A card. */\nexport class Card extends Till<number> {\n  total: number;\n  pay(amount: number): void;\n}\n"
  end

  def test_text_anywhere_beside_the_types_is_documentation
    ["@param {number} amount How much.", "@param {object} amount\n * @param {number} amount.cents How much.", "@type {() => void} Pays.", "@enum {number} How much.", "@type {() => void}\n * @deprecated", "@type {() => void}\n * @see Till"].each do |tags|
      assert_checked "pay", "/** #{tags} */\nexport function pay(amount) {}\n", "export function pay(amount: number): void;\n"
    end
  end

  def test_stops_at_what_typescripts_check_of_the_file_can_need
    ["@param {number} amount How much.", "@returns {void}", "@type {() => void}", "@template T", "@this {Till}", "@class", "@constructor", "@enum {number}", "@typedef {number} Cents\n * @param amount How much."].each do |tag|
      assert_checked "pay", "/** Pays.\n * #{tag} */\nexport function pay(amount) {}\n", "export function pay(amount: number): void;\n"
    end
    assert_checked "Till#total", "export class Till {\n  /** The total.\n   * @readonly */\n  total = 1;\n}\n", "export class Till {\n  readonly total: number;\n}\n"
  end

  def test_tags_without_types_move_unless_the_file_uses_the_function
    js = "/** Pays.\n * @param amount How much.\n * @returns The rest.\n * @see Till\n * @author Shop\n * @example pay(1)\n * @throws {Error} When closed.\n * @public */\nexport function pay(amount) {}\n"
    ts = "export function pay(amount: number): void;\n"

    assert_equal ["pay 2 -> 1"], moves("// @ts-check\n#{js}", ts)
    assert_checked "pay", "#{js}pay(1);\n", ts
    assert_equal ["pay 2 -> 1"], moves("// @ts-check\n/** Pays. */\nexport function pay(amount) {}\npay(1);\n", ts)
  end

  def test_a_call_of_a_function_with_another_form_counts_too
    ts = "export const pay: (amount: number) => void;\n"

    assert_checked "pay", "/** Pays.\n * @param amount How much. */\nexport const pay = (amount) => {};\npay(1);\n", ts
    assert_checked "pay", "/** Pays.\n * @param amount How much. */\nexport function pay(amount) {}\nconst paying = pay;\n", ts
    assert_checked "Till#pay", "export class Till {\n  /** Pays.\n   * @param amount How much. */\n  pay(amount) {}\n  all() { [1].map(this.pay); }\n}\n", "export class Till {\n  pay(amount: number): void;\n  all(): void;\n}\n"
    assert_checked "Till#constructor", "export class Till {\n  /** Makes.\n   * @param total The total. */\n  constructor(total) {}\n}\nnew Till(1);\n", "export class Till {\n  constructor(total: number);\n}\n"
  end

  def test_a_function_in_an_object_that_the_file_uses_is_used
    js = "/** Pays.\n * @param amount How much. */\nexport function pay(amount) {}\n"

    ["run({ pay });", "run({ on: { settle: (pay) } });", "const shop = { pay };\nrun(shop);", "export const shop = { pay };\nrun(shop);", "export const shop = { on: { pay } };\nexport const other = { shop };\nrun(other);", "const shop = { pay };\nconst { pay: paying } = shop;", "export const shop = { settle: pay };\nrun(shop.settle);", "function all() { return { pay }; }", "let paying;\npaying = pay;", "pay || all;"].each do |line|
      assert_checked "pay", "#{js}#{line}\n", "export function pay(amount: number): void;\n"
    end
  end

  # Each has a method `pay` whose comment has a @param tag without a type, and TypeScript
  # reports a call or a use of it that forgets the parameter.
  USED_METHODS = {
    "run(new Till());" => "export class Till { PAY }",
    "export const tills = [new Till()];" => "export class Till { PAY }",
    "class Drawer extends Till {}" => "export class Till { PAY }",
    "/** @param {Till} till */\nfunction all(till) { run(till); }" => "export class Till { PAY }",
    "Till.open();" => "export class Till { PAY all() { run(this); } }",
    "// Extends." => "export class Till extends Drawer { PAY }",
    "// Implements." => "/** @implements {Payer} */\nexport class Till { PAY }",
  }.freeze

  def test_a_method_of_something_that_the_file_uses_is_used
    USED_METHODS.each do |line, code|
      assert_checked "Till#pay", "#{code.sub('PAY', "\n/** Pays.\n * @param amount How much. */\npay(amount) {}\n")}\n#{line}\n", "export class Till {\n  pay(amount: number): void;\n}\n"
    end
  end

  def test_a_method_of_an_object_with_a_type_is_used
    method = "{\n/** Pays.\n * @param amount How much. */\npay(amount) {}\n}"
    ts = "export const till: {\n  pay(amount: number): void;\n};\n"

    ["/** @type {Payer} */\nexport const till = #{method};", "export const till = /** @satisfies {Payer} */ (#{method});", "export const till = #{method};\nrun(till);", "export const till = #{method};\n/** @type {typeof till} */\nlet other;"].each { |js| assert_checked "till.pay", "#{js}\n", ts }
    assert_equal ["till.pay 3 -> 2"], moves("// @ts-check\nexport const till = #{method};\ntill.open();\n", ts)
  end

  def test_everything_is_used_in_a_module_that_uses_itself
    js = "// @ts-check\n/** Pays.\n * @param amount How much. */\nfunction pay(amount) {}\nexports = module.exports = { pay };\nmodule.exports.open = 1;\n"
    ts = "export function pay(amount: number): void;\n"

    assert_equal ["pay 2 -> 1"], moves(js, ts, %w[cjs d.cts])
    assert_equal ["lib/shop.cjs:2: pay #{CHECKED}"], problems("#{js}run(module.exports);\n", ts, %w[cjs d.cts])
  end

  def test_a_method_that_an_assignment_adds_is_part_of_the_function
    js = "export function Till() {}\n/** Pays.\n * @param amount How much. */\nTill.prototype.pay = function (amount) {};\nTill.count = 1;\n"
    ts = "export class Till {\n  pay(amount: number): void;\n}\n"

    assert_equal ["Till#pay 3 -> 2"], moves("// @ts-check\n#{js}", ts)
    assert_checked "Till#pay", "#{js}run(new Till());\n", ts
    assert_checked "Till#pay", "#{js}Till.prototype.all = function () { run(this); };\n", ts
  end

  def test_a_file_whose_types_overflow_typescript_moves_all_but_parameter_tags
    js = "/** Makes. */\nexport const make = (name, value) => ({\n  toJSON() { return { [name]: this[value] }; },\n  toString() { return show(this[value]); },\n});\n"
    ts = "export const make: (name: string, value: string) => object;\n"

    assert_equal ["make 1 -> 1"], moves(js, ts)
    assert_checked "make", js.sub("Makes.", "Makes.\n * @param name The name."), ts
  end

  def test_exporting_a_function_does_not_use_it
    js = "// @ts-check\n/** Pays.\n * @param amount How much. */\nfunction pay(amount) {}\n"
    ts = "export function pay(amount: number): void;\n"

    ["const shop = { pay };\nexport { pay };", "export { pay };\nexport const till = new Till({ list: 1 });", "export { pay };", "export default pay;\nexport { pay };", "export { pay };\nexport const shop = { pay, on: { settle: pay } };"].each { |line| assert_equal ["pay 2 -> 1"], moves("#{js}#{line}\n", ts), line }
    ["module.exports = { pay };", "const shop = { pay };\nmodule.exports = shop;", "module.exports = { pay: pay, rate: 1 };", "exports.pay = pay;", "module.exports.pay = pay;"].each { |line| assert_equal ["pay 2 -> 1"], moves("#{js}#{line}\n", ts, %w[cjs d.cts]), line }
    assert_equal ["Till#pay 5 -> 2"], moves("// @ts-check\nfunction Till() {}\nmodule.exports = { Till };\n// Below.\n/** Pays.\n * @param amount How much. */\nTill.prototype.pay = function (amount) {};\n", "export class Till {\n  pay(amount: number): void;\n}\n", %w[cjs d.cts])
  end

  def test_stops_at_a_comment_on_a_parameter
    assert_problem "2: pay(amount) has a comment of its own. Write it as a @param tag in the comment of the function.", "export function pay(\n  /** How much. */\n  amount) {}\n", "export function pay(amount: number): void;\n"
  end

  def test_stops_at_a_comment_in_an_spdx_snippet
    marks = %w[Begin End].map { |mark| "// SPDX-Snippet#{mark}\n" }
    js = "/** Pays. */\nexport function pay() {}\n"
    ts = "export function pay(): void;\n"

    assert_problem "2: pay is in an SPDX snippet, and its comment would leave the license there. Move the comment by hand, with the snippet's notice.", marks.first + js, ts
    assert_equal ["pay 3 -> 1"], moves(marks.join + js, ts)
  end

  def test_stops_at_a_link_that_would_lead_nowhere
    js = "import { Drawer } from \"./drawer.js\";\nfunction help() {}\n/** Pays. See {@link help}, {@link Drawer.open the drawer}, {@link Nothing}, and {@link help}. */\nexport function pay() {}\n"
    ts = "export function pay(): void;\n"

    assert_equal %w[help Drawer].map { |name| "lib/shop.js:3: pay links to #{name}, which lib/shop.d.ts doesn't have. Declare or import it there." }, problems(js, ts)
    assert_equal ["pay 3 -> 3"], moves(js, "import { Drawer } from \"./drawer.js\";\ndeclare function help(): void;\n#{ts}")
    assert_problem "2: pay links to help, which lib/shop.d.ts doesn't have. Declare or import it there.", "function help() {}\n/** Pays.\n * @returns Like {@link help}. */\nexport function pay() {}\n", ts
  end

  def test_stops_at_a_function_that_is_declared_more_than_once
    assert_problem "1: pay is declared more than once, at lib/shop.d.ts:1 and lib/shop.d.ts:2 and lib/shop.d.ts:3. Move its comment by hand onto the one that it documents.", "/** Pays. */\nexport function pay(amount) {}\n", "export function pay(amount: number): void;\nexport function pay(amount: string): void;\nexport function pay(): void;\n"
  end

  def test_a_function_and_the_namespace_that_adds_to_it_are_one_declaration
    assert_equal ["pay 1 -> 1", "pay.fast 3 -> 3"], moves("/** Pays. */\nexport function pay() {}\n/** Fast. */\npay.fast = 1;\n", "export function pay(): void;\nexport namespace pay {\n  let fast: number;\n}\n")
    assert_equal ["tax 1 -> 1"], moves("/** Taxes. */\nexport const tax = {};\n", "export namespace tax {}\n")
  end

  def test_stops_at_a_declaration_behind_other_code
    js = "export const tax = {\n  /** The rate. */\n  rate: 1,\n};\n"

    assert_problem "2: tax.rate is declared behind other code at lib/shop.d.ts:1. Start a line with its declaration.", js, "export const tax: { rate: number };\n"
  end

  def test_a_name_that_only_a_type_has_is_not_declared
    assert_problem "1: Till has no declaration. Declare it in lib/shop.d.ts.", "/** A till. */\nexport class Till {}\n", "export interface Till {}\n"
  end

  def test_finishes_a_move_that_stopped
    assert_moved ["/** Pays.\n *  Twice. */\nexport function pay() {}\n", "  /**\n   * Pays.\n   *  Twice.\n   */\n  export function pay(): void;\n"],
      ["export function pay() {}\n", "  /**\n   * Pays.\n   *  Twice.\n   */\n  export function pay(): void;\n"]
  end

  def test_a_declaration_with_the_same_words_has_the_comment
    js = "/** Pays.  \n *  Twice. */\nexport const pay = 1;\n"

    assert_equal ["pay 1 -> 4"], moves(js, "/**\n * Pays.\n *  Twice. */\nexport const pay: number;\n")
  end

  def test_the_documentation_has_what_either_file_says_about_each_declaration
    js = "export class Till {\n  /** Reads. */\n  get total() { return 1; }\n  /** Writes. */\n  set total(total) {}\n}\n"
    said = language.render(sources(js, "/** A till. */\nexport class Till {\n  /** The total. */\n  total: number;\n  open(): void;\n}\n"))

    assert_equal({ "Till" => "A till.", "Till#total" => "Reads.\nWrites.\nThe total.", "Till#open" => "" }, said.to_h { |name, entry| [name.to_s, entry.text] })
    assert_equal "Reads.", language.render(sources(js.sub("Writes", "Reads"), "export class Till {\n  total: number;\n}\n")).values.last.text
    assert_equal %w[lib/shop.d.ts:2 lib/shop.d.ts:4 lib/shop.d.ts:5], said.values.map { |entry| entry.place.to_s }
  end

  def test_reads_a_comment_on_two_things_once
    js = "/** Settles. */\nexports.pay = exports.give = function () {};\n"
    ts = "export const pay: () => void;\nexport const give: () => void;\n"

    assert_equal [%w[pay give]], language.read(sources(js, ts)).comments.map { |comment| comment.names.map(&:to_s) }
    assert_moved [js, ts], ["exports.pay = exports.give = function () {};\n", "/** Settles. */\nexport const pay: () => void;\n/** Settles. */\nexport const give: () => void;\n"]
  end

  def test_a_comment_takes_no_notice_along_and_reveals_nothing
    comment = plan("/** Pays. */\nexport function pay() {}\n", "export function pay(): void;\n").moves.first.comment

    assert_equal ["", ""], [comment.notice, comment.revealed]
  end

  def test_two_comments_on_one_declaration_are_read_as_one
    assert_equal ["rate 1 -> 2"], moves("/** In percent.\n * The rate. */\nexport const rate = 1;\n", "/** The rate. */\nexport const /** In percent. */ rate: number;\n")
  end

  def test_a_declaration_with_another_comment_stops_the_move
    assert_problem "1: pay has a different comment on its declaration, lib/shop.d.ts:2. Keep one of the two.", "/** Pays. */\nexport function pay() {}\n", "/** Charges. */\nexport function pay(): void;\n"
  end

  def test_a_comment_that_another_one_hid_stops_the_move
    assert_problem "1: pay has another comment at lib/shop.js:2. Keep one of the two.", "/** Old. */\n/** Pays. */\nexport function pay() {}\n", "export function pay(): void;\n"
    assert_problem "1: pay has another comment at lib/shop.js:2. Keep one of the two.", "/** Pays. */\n/** Pays. */\nexport function pay() {}\n", "export function pay(): void;\n"
  end

  def test_names_every_file_that_typescript_cannot_read
    error = assert_raises(Conveyance::FileError) { plan("\nexport function pay( {\n", "export function;\n") }

    assert_equal ["lib/shop.js:2", "lib/shop.d.ts:1"], error.problems.map { |problem| problem.spot.to_s }
    assert_match(%r{\Alib/shop\.js:2: TypeScript can't read this \(.+\)\. Correct it\.$}, error.message)
  end

  def test_counts_only_the_lines_that_conveyance_does
    assert_equal ["pay 2 -> 2"], moves("const line = \"\u2028é𝒳\";\n/** Pays. */\nexport function pay() {}\n", "// \u2028\nexport function pay(): void;\n")
  end

  def test_keeps_the_line_ends_and_the_byte_order_mark_of_a_file
    assert_equal({ "lib/shop.d.ts" => "/** Pays.\r\n * Now. */\r\nexport function pay(): void;\r\n", "lib/shop.js" => "\uFEFFexport function pay() {}\r\n" }, new_texts(plan("\uFEFF/** Pays.\r\n * Now. */\r\nexport function pay() {}\r\n", "export function pay(): void;\r\n")))
  end

  def test_the_language_has_one_form
    root = Conveyance::ProjectFolder.new(path: __dir__, given: ".")

    assert_equal ["jsdoc", "package.json"], [Conveyance::JavaScript::Kind.new.label, Conveyance::JavaScript::Kind.new.layout.to_s]
    assert_instance_of Conveyance::JavaScript, Conveyance::JavaScript::Kind.new.language(nil, root)
    assert_equal "Move the JSDoc comments in .js files onto the .d.ts files beside them?", Conveyance::JavaScript::Kind.new.question
  end
end

# A project gets the same moves and messages from TypeScript 7.
class JavaScriptWithTypeScriptSevenTest < JavaScriptTest
  def language = PinnedTypeScript::LANGUAGES.fetch(PinnedTypeScript::SEVEN)

  def test_a_file_whose_types_overflow_typescript_moves_all_but_parameter_tags
    js = "/** Makes.\n * @param name The name. */\nexport const make = (name, value) => ({\n  toJSON() { return { [name]: this[value] }; },\n  toString() { return show(this[value]); },\n});\n"

    # TypeScript 7 can tell that the file doesn't use the function.
    assert_equal ["make 2 -> 1"], moves("// @ts-check\n#{js}", "export const make: (name: string, value: string) => object;\n")
  end
end
