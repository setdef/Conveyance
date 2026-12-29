# frozen_string_literal: true

require "open3"
require_relative "../doxygen"

class DoxygenTest < Minitest::Test
  include DoxygenProject

  def test_a_comment_moves_as_it_is_written_and_takes_the_margin_of_its_declaration
    assert_moved({ "order.c" => <<~C, "order.h" => <<~H }, { "order.c" => <<~MOVED_C, "order.h" => <<~MOVED_H })
      #include "order.h"

      /**
       * Pays \\p amount cents.
       *
       *     pay(1);
       * @param amount How much.
       */
      int pay(int amount)
      {
        return amount; /* Now. */
      }
    C
      #ifndef ORDER_H
      #define ORDER_H
      #ifdef __cplusplus
      extern "C" {
      #endif
        /* Money. */
        int pay(int);
      #ifdef __cplusplus
      }
      #endif
      #endif
    H
      #include "order.h"

      int pay(int amount)
      {
        return amount; /* Now. */
      }
    MOVED_C
      #ifndef ORDER_H
      #define ORDER_H
      #ifdef __cplusplus
      extern "C" {
      #endif
        /* Money. */
        /**
         * Pays \\p amount cents.
         *
         *     pay(1);
         * @param amount How much.
         */
        int pay(int);
      #ifdef __cplusplus
      }
      #endif
      #endif
    MOVED_H
  end

  def test_a_comment_in_front_of_the_code_on_a_line_leaves_the_line
    assert_moved({ "order.c" => "/** Pays. */ int pay(void) { return 1; }\nint a;\n", "order.h" => "int pay(void);\n" }, { "order.c" => "int pay(void) { return 1; }\nint a;\n", "order.h" => "/** Pays. */\nint pay(void);\n" })
  end

  def test_every_style_of_comment_moves
    ["/** Pays. */", "/*! Pays. */", "/// Pays.\n/// Now.", "//! Pays.\n//!\n//! Now.", "/*!\n  Pays.\n*/"].each do |comment|
      assert_moved({ "order.c" => "#{comment}\nint pay(void) { return 1; }\n", "order.h" => "int pay(void);\n" },
        { "order.c" => "int pay(void) { return 1; }\n", "order.h" => "#{comment}\nint pay(void);\n" })
    end
  end

  def test_a_row_of_stars_or_slashes_moves_with_its_comment
    ["/**********//**\n * Pays.\n **********/", "//////////\n/// Pays.\n/// Now.\n//////////"].each do |comment|
      assert_moved(in_order(comment), { "order.c" => in_order("")["order.c"].lstrip, "order.h" => "#{comment}\nint pay(int amount);\n" })
    end
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("  ////////// \t\n  /// Pays."))
    others = "/*********/\n/* A. */\n// B.\n//////////\n"

    assert_moved(in_order("#{others}/// Pays."), { "order.c" => in_order(others.chomp)["order.c"], "order.h" => "/// Pays.\nint pay(int amount);\n" })
  end

  def test_the_doxyfile_can_have_a_row_of_stars_start_a_comment
    comment = "/**********\n * Pays.\n **********/"

    assert_stays(in_order(comment))
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order(comment).merge("Doxyfile" => "JAVADOC_BANNER = YES\n"))
    ["/**********/", "/* Pays. */", "/* It was: /*** Pays. */"].each { |other| assert_stays(in_order(other).merge("Doxyfile" => "JAVADOC_BANNER = YES\n")) }
  end

  def test_the_marks_of_a_comment_make_no_difference
    ["/// Pays.\n/// Now.", "/**\n * Pays.\n * Now.\n */", "/*!\n    Pays.\n    Now.\n*/", "//////////\n//! Pays.  \n//! Now.\n//////////", "/*****//** Pays.\n * Now. **/", "/**********\n * Pays.\n * Now.\n **********/"].each do |comment|
      files = in_order(comment, "/** Pays.\n * Now. */\nint pay(int amount);\n").merge("Doxyfile" => "JAVADOC_BANNER = YES\n")

      assert_equal ["order.c:1: pay -> order.h:3"], moves(files), comment
    end
  end

  def test_a_comment_can_be_in_any_script
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** \u652f\u6255\u3046\u3002 */"))
  end

  def test_a_comment_behind_what_it_documents_goes_behind_the_declaration
    assert_moved({ "order.c" => "int paid = 0; /**< How much was paid. */\nint owed = 0; ///< What is owed,\n              ///< in cents.\n", "order.h" => "  extern int paid;\n  extern int owed;\nint pay(void);\n" },
      { "order.c" => "int paid = 0;\nint owed = 0;\n", "order.h" => "  extern int paid; /**< How much was paid. */\n  extern int owed; ///< What is owed,\n                ///< in cents.\nint pay(void);\n" })
  end

  # The names in a project of C++, which declares each on a line of its own.
  TILL = <<~CPP
    #pragma once
    namespace shop {
    template <typename T> class Drawer {
    public:
      T take(T most);
    };
    class Till {
    public:
      Till(int start);
      ~Till();
      explicit operator bool() const;
      int pay(int amount);
      int pay(double amount);
      int total() const;
      int &total();
      Till &operator+=(int amount);
      static int opened;
      struct Slip {
        int number(int);
      };
      template <class T> T count(T coins);
    protected:
      virtual void close() noexcept;
    };
    bool operator==(const Till &a, const Till &b);
    int open(int amount);
    template <class T>
    T most(T a, T b);
    }
  CPP

  # A definition of each, with the line of its declaration.
  DEFINED = {
    "template <typename T> T Drawer<T>::take(T most) { return most; }" => 5,
    "Till::Till(int start) : total_(start) {}" => 9,
    "Till::~Till() {}" => 10,
    "Till::operator bool() const { return true; }" => 11,
    "int Till::pay(int amount) { return amount; }" => 12,
    "int Till::pay(double amount) { return 1; }" => 13,
    "int Till::total() const { return 1; }" => 14,
    "int &Till::total() { return total_; }" => 15,
    "Till &Till::operator+=(int amount) { return *this; }" => 16,
    "int Till::opened = 0;" => 17,
    "int Till::Slip::number(int) { return 1; }" => 19,
    "template <class T> T Till::count(T coins) { return coins; }" => 21,
    "void Till::close() noexcept {}" => 23,
    "bool operator==(const Till &a, const Till &b) { return true; }" => 25,
    "int open(int amount) { return amount; }" => 26,
    "template <class T> T most(T a, T b) { return a; }" => 27,
  }.freeze

  def test_finds_what_people_write_in_cpp
    code = DEFINED.keys.each_with_index.map { |definition, index| "/// Number #{index}.\n#{definition}\n" }
    found = plan({ "till.cpp" => "#include \"till.hpp\"\nnamespace shop {\n#{code.join}}\n", "till.hpp" => TILL })

    assert_empty found.problems.map(&:to_s)
    assert_equal DEFINED.values, found.moves.flat_map(&:landings).map { |landing| landing.declaration.place.line }
    assert_equal ["shop::Drawer::take", "shop::Till::Till", "shop::Till::~Till", "shop::Till::operator bool"], found.moves.first(4).flat_map { |move| move.comment.names.map(&:to_s) }
  end

  def test_what_only_its_source_file_can_use_keeps_its_comment
    [
      "static int pay(void) { return 1; }",
      "struct slip { int number; /**< The number. */ };",
      "enum coin { CENT };",
      "typedef int cents;",
      "#define CENT 1",
      "inline int pay(void) { return 1; }",
      "int main(void) { return 0; }",
    ].each { |code| assert_stays({ "order.c" => "/** Theirs alone. */\n#{code}\n", "order.h" => "int refund(void);\n" }) }
    [
      "namespace {\n/** Pays. */\nint pay() { return 1; }\n}",
      "/** Most. */\nconst int kMost = 3;",
      "/** Most. */\nconstexpr int kMost = 3;",
      "/** A till. */\nclass Till {\n/** Pays. */\nint pay();\n};\n/** Pays now. */\nint Till::pay() { return 1; }",
    ].each { |code| assert_stays({ "order.cpp" => "#{code}\n", "order.hpp" => "int refund();\n" }) }
  end

  def test_a_comment_on_a_value_or_a_member_in_a_source_file_stays
    assert_stays({ "till.cpp" => "const char *Till::names[] = {\n  \"a\", ///< A.\n  /// B.\n  { \"b\" },\n};\n", "till.h" => "struct Till {\n  static const char *names[];\n};\n" })
    # Two files can each have a type with one name, and Doxygen takes them for one.
    assert_stays({ "a.c" => "struct slip {\n  int number; /**< Its number. */\n};\n", "b.c" => "struct slip {\n  int sum; /**< Its sum. */\n  int number;\n};\n", "a.h" => "int number(int slip);\nstruct note { int number; };\n" })
  end

  def test_what_other_files_can_use_has_to_be_declared
    declared = { "order.h" => "int refund(void);\n" }

    assert_equal ["order.c:1: pay has no declaration. Declare it in order.h."], problems(declared.merge("order.c" => "/** Pays. */\nint pay(void) { return 1; }\n"))
    assert_equal ["order.c:1: most has no declaration. Declare it in order.h."], problems(declared.merge("order.c" => "/** Most. */\nconst int most = 1;\n"))
    assert_equal ["order.cpp:1: names has no declaration. Declare it in order.h."], problems(declared.merge("order.cpp" => "/** Names. */\nconst char *names = 0;\n"))
    assert_equal ["order.cpp:1: most has no declaration. Declare it in order.h."], problems(declared.merge("order.cpp" => "/** Most. */\nconst int most() { return 1; }\n"))
    assert_equal ["order.cpp:1: Till::pay has no declaration. Declare it in order.h."], problems(declared.merge("order.cpp" => "/** Pays. */\nint Till::pay() { return 1; }\n"))
    assert_equal ["order.cpp:2: Till::pay has no declaration. Declare it in order.h."], problems(declared.merge("order.cpp" => "int a;\n/** Pays. */ int Till::pay() { return 1; }\n"))
  end

  def test_a_constant_of_a_class_goes_onto_its_declaration
    # Doxygen has the line of the definition with the name of the header.
    header = "struct Till {\n  static const char *names[];\n  int a;\n  int b;\n};\n"

    [2, 9].each do |lines|
      assert_equal ["till.cpp:#{lines + 1}: Till::names -> till.h:2"], moves({ "till.cpp" => "#{"\n" * lines}/** Names. */\nconst char *Till::names[] = { \"a\",\n\"b\" };\n", "till.h" => header })
    end
  end

  def test_a_constant_that_a_header_shares_moves
    assert_equal ["order.cpp:1: kMost -> order.h:1"], moves({ "order.cpp" => "/** Most. */\nconst int kMost = 3;\n", "order.h" => "extern const int kMost;\n" })
  end

  PAY = "/** Pays. */\nint pay(int amount) { return amount; }\n"

  def test_the_header_that_belongs_to_the_source_file_comes_first
    header = "int pay(int amount);\n"

    assert_equal ["src/order.c:1: pay -> include/shop/order.h:1"], moves({ "src/order.c" => PAY, "include/all.h" => header, "include/shop/order.h" => header })
    assert_equal ["src/order.c:1: pay -> include/all.h:1"], moves({ "src/order.c" => PAY, "include/all.h" => header, "include/shop/order.h" => "" })
    assert_equal ["order.c:1: pay has no declaration. Declare it in a/order.h or b/order.h."], problems({ "order.c" => PAY, "a/order.h" => "", "b/order.h" => "" })
    assert_equal ["src/order.c:1: pay is declared at include/a.h:1 and include/b.h:1. Keep one of them, or move it to src/order.h."], problems({ "src/order.c" => PAY, "include/a.h" => header, "include/b.h" => header })
  end

  def test_only_the_header_that_belongs_to_the_source_file_needs_a_place
    assert_equal ["order.c:1: pay -> order.h:1"], moves({ "order.c" => PAY, "all.h" => "int refund(void); int pay(int amount);\n", "order.h" => "int pay(int amount);\n" })
  end

  def test_a_header_that_does_not_belong_to_the_file_needs_a_place_too
    assert_equal ["order.c:1: pay is declared behind other code at all.h:1. Start a line with its declaration."], problems({ "order.c" => PAY, "all.h" => "int refund(void); int pay(int amount);\n" })
  end

  def test_a_message_has_each_declaration_once
    files = { "unix.c" => PAY, "windows.c" => PAY, "a.h" => "int pay(int amount);\n", "b.h" => "int pay(int amount);\n" }

    assert_equal ["unix.c", "windows.c"].map { |file| "#{file}:1: pay is declared at a.h:1 and b.h:1. Keep one of them, or move it to #{file.sub('.c', '.h')}." }, problems(files)
  end

  def test_two_comments_on_a_declaration_are_not_one_with_the_words_of_both
    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:2. Keep one of the two."], problems(in_order("/** Pays.\n * Now. */", "/** Pays. */\nint pay(int amount); ///< Now.\n"))
  end

  def test_a_header_can_declare_a_name_twice
    twice = -> (one, other) { "#if A\n#{one}int pay(int amount);\n#else\n#{other}int pay(int amount);\n#endif\n" }

    assert_moved({ "order.c" => PAY, "order.h" => twice["", "/** Pays. */\n"] }, { "order.c" => PAY.lines.last, "order.h" => twice["", "/** Pays. */\n"] })
    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:3. Keep one of the two."], problems({ "order.c" => PAY, "order.h" => twice["/** Other. */\n", ""] })
  end

  def test_what_no_file_defines_has_an_entry_for_each_name
    sources = Conveyance::Sources.new("a.h" => "/** A. */\nint a(void);\n/** B. */\nint b(void);\n", "a.c" => "/** C. */\nstatic int c(void) { return 1; }\n", "b.c" => "/** D. */\nstatic int c(void) { return 1; }\n")

    assert_equal [["a", "A."], ["b", "B."], ["c", "C."], ["c", "D."]], (LANGUAGE.render(sources).map { |name, entry| [name.to_s, entry.text] }.reject { |_name, text| text.empty? }.sort)
  end

  def test_each_overload_that_only_a_header_has_keeps_an_entry
    header = "/** A. */\nint pay(int a);\n/** B. */\nint pay(double b);\n"

    assert_equal %w[A. B.], (LANGUAGE.render(Conveyance::Sources.new("a.h" => header)).values.map(&:text).reject(&:empty?).sort)
  end

  def test_a_type_and_a_function_can_have_one_name
    files = { "till.c" => "/** Opens. */\nint till(void) { return 1; }\n", "till.h" => "/** A till. */\nstruct till { int a; };\nint till(void);\n" }

    assert_equal ["till.c:1: till -> till.h:3"], moves(files)
    assert_equal ["A till.", "Opens."], (LANGUAGE.render(Conveyance::Sources.new(files)).values.map(&:text).reject(&:empty?).sort)
  end

  def test_a_project_can_have_many_files
    files = (1..12).to_h { |number| ["a#{number}.h", "int a#{number}(void);\n"] }

    assert_equal ["z.c:1: a12 -> a12.h:1"], moves(files.merge("z.c" => "/** A. */\nint a12(void) { return 1; }\n"))
  end

  def test_the_ending_of_a_file_can_be_in_capitals
    assert_equal ["TILL.CPP:1: Till::pay -> TILL.H:2"], moves({ "TILL.CPP" => "/** Pays. */\nint Till::pay() { return 1; }\n", "TILL.H" => "struct Till {\nint pay();\n};\n" })
  end

  def test_a_function_in_a_namespace_goes_into_the_header_that_belongs_to_its_file
    header = "namespace shop {\nint pay(int amount);\n}\n"
    code = "namespace shop {\n#{PAY}}\n"

    assert_equal ["order.cpp:2: shop::pay -> order.h:2"], moves({ "order.cpp" => code, "all.h" => header, "order.h" => header })
  end

  def test_the_comments_of_every_branch_move
    code = <<~C
      #ifdef _WIN32
      /** Opens. */
      int open_till(int port) {
        if (port) {
      #else
      /** Closes. */
      int close_till(int port) {
        if (port) {
      #endif
          return 1;
        }
        return 0;
      }
      #if 0
      /** Gone. */
      int gone(void) { return 1; }
      #endif
      /** Pays. */
      int pay(void) { return 1; }
    C

    assert_equal ["order.c:2: open_till -> order.h:1", "order.c:6: close_till -> order.h:2", "order.c:18: pay -> order.h:3"],
      moves({ "order.c" => code, "order.h" => "int open_till(int port);\nint close_till(int port);\nint pay(void);\n" })
  end

  def test_a_comment_in_another_way_to_write_part_of_a_declaration_stops
    message = "This comment is in a branch of an #if that is another way to write part of a declaration, and Conveyance reads the first of them alone. Write the whole declaration in each branch, or start the comment with /* to keep it here."
    code = -> (condition, before = "") { "#{before}#if #{condition}\nstatic\n#else\n/** Pays. */\nextern\n#endif\nint pay(void) { return 1; }\n" }
    header = { "order.h" => "int pay(void);\n" }

    assert_equal ["order.c:4: #{message}"], problems(header.merge("order.c" => code["A"]))
    assert_equal ["order.c:5: #{message}"], problems(header.merge("order.c" => "#if B\n#{code['A']}#endif\n"))
    ["1", "0\n#if A"].each { |condition| assert_stays(header.merge("order.c" => "#{code[condition]}#{"#endif\n" if condition.start_with?('0')}")) }
    assert_stays(header.merge("order.c" => "int a(int b) {\n#{code['A']}}\n"))
    assert_stays(header.merge("order.c" => "static int a(\n#if A\nint b\n#else\nint c /**< C. */\n#endif\n) { return 1; }\n"))
    assert_equal ["order.c:8: pay -> order.h:1"], moves(header.merge("order.c" => "#if A\nstatic\n#else\n/** @cond A */\nextern\n#endif\nint a;\n/** Pays. */\nint pay(void) { return 1; }\n"))
  end

  def test_the_macros_and_labels_of_qt_are_no_part_of_a_declaration
    code = "/** Opens. */\nTill::Till(int cash) {}\n/** Pays. */\nvoid Till::pay(int amount) {}\n"
    ["Q_OBJECT", "Q_PROPERTY(int a READ a)", "SHOP_NONCOPYABLE(Till)"].product(["public slots:", "signals:", "public Q_SLOTS:"]).each do |macro, label|
      header = "class Till : public QObject {\n  #{macro}\n\npublic:\n  explicit Till(int cash);\n\n#{label}\n  void pay(int amount);\n};\n"
      moved = header.sub("  explicit", "  /** Opens. */\n  explicit").sub("  void", "  /** Pays. */\n  void")

      assert_moved({ "till.cpp" => code, "till.h" => header }, { "till.cpp" => code.lines.grep_v(/\*/).join, "till.h" => moved })
    end
  end

  def test_a_function_that_two_files_define_goes_onto_its_declaration
    files = { "order.h" => "int pay(int amount);\n", "unix.c" => PAY, "windows.c" => "int pay(int a) { return a; }\n" }

    assert_equal ["unix.c:1: pay -> order.h:1"], moves(files)
    assert_equal ["unix.c:1: pay -> order.h:1"], moves(files.merge("another.c" => files["windows.c"]))
    assert_equal ["windows.c:1: pay has another comment at unix.c:1. Keep one of the two."], problems(files.merge("windows.c" => PAY))
    assert_equal ["windows.c:1: pay has another comment at unix.c:1. Keep one of the two."], problems({ "windows.c" => PAY, **files.slice("order.h", "unix.c") })
  end

  def test_an_inline_function_elsewhere_is_not_the_one_with_the_comment
    # Doxygen gives the comment to both.
    inline = "static inline int pay(int amount) { return 1; }\n"

    assert_equal ["order.c:1: pay is declared at a.h:1, #{unlike('a new header, order.h, or in one that this file includes')}"], problems({ "a.h" => inline, "order.c" => PAY })
    assert_equal ["order.c:1: pay has no declaration. Declare it in a new header, order.h, or in one that this file includes."], problems({ "a.c" => inline.delete_prefix("static "), "order.c" => PAY })
  end

  def test_a_declaration_can_say_the_types_in_another_way
    assert_equal ["order.cpp:1: pay -> order.h:1"], moves({ "order.cpp" => "/** Pays. */\nint pay() { return 1; }\n", "order.h" => "int pay(void);\n" })
  end

  def test_overloads_keep_apart_when_their_lines_get_other_numbers
    header = "int pay(int amount);\n#{"\n" * 7}int pay(double amount);\n"

    assert_equal ["order.cpp:1: pay -> a.h:1"], moves({ "order.cpp" => "/// Pays.\n/// Now.\nint pay(int amount) { return 1; }\nint pay(double amount) { return 1; }\n", "a.h" => header })
  end

  def test_a_qualifier_tells_two_methods_apart
    header = "struct Till {\n  int pay() &;\n  int pay() &&;\n  int pay() const &;\n};\n"
    code = ["&", "&&", "const &"].map { |how| "/** Pays #{how}. */\nint Till::pay() #{how} { return 1; }\n" }

    assert_equal ["till.cpp:1: Till::pay -> till.h:2", "till.cpp:3: Till::pay -> till.h:3", "till.cpp:5: Till::pay -> till.h:4"], moves({ "till.cpp" => code.join, "till.h" => header })
  end

  def test_a_callback_of_another_type_is_another_function
    code = "/** Calls. */\nint call(void (*f)(two)) { return 1; }\n"

    assert_equal ["order.cpp:1: call -> order.h:2"], moves({ "order.cpp" => code, "order.h" => "int call(void (*f)(one));\nint call(void (*f)(two));\n" })
  end

  def test_a_callback_of_a_type_with_a_name_is_told_from_another
    # Doxygen takes the two for one.
    ["void (*%s)(int)", "__int64 %s(int)"].each do |type|
      header = "typedef #{type % 'one'};\ntypedef #{type % 'two'};\nint call(one *f, int a[2]);\nint call(two *f, int a[2]);\n"
      calls = %w[one two].map { |name| moves({ "order.cpp" => "/** Calls. Now. */\nint call(#{name} *g, int b[2]) { return 1; }\n", "order.h" => header }) }

      assert_equal [["order.cpp:1: call -> order.h:3"], ["order.cpp:1: call -> order.h:4"]], calls
    end
  end

  def test_two_constructors_with_other_callbacks_both_move
    [["typedef void (*one)(int);", "typedef void (*two)(int, int);"], ["using one = void (*)(int);", "using two = void (*)(int, int);"], ["typedef struct till *(*one)(int);", "typedef struct __attribute__((packed)) { int a; } three;\ntypedef struct till *(*two)(char);"]].each do |types|
      header = "/** A callback. */\n#{types.join("\n")}\nclass Call {\npublic:\n  Call(one f, bool now);\n  Call(two f, bool now = true);\n};\n"
      line = header.lines.index { |text| text.include?("Call(one") } + 1
      code = "/** Calls one. */\nCall::Call(one f, bool now) {}\n/** Calls two. */\nCall::Call(two g,\n  bool now) {}\n"

      assert_equal ["call.cpp:1: Call::Call -> call.h:#{line}", "call.cpp:3: Call::Call -> call.h:#{line + 1}"], moves({ "call.cpp" => code, "call.h" => header })
    end
  end

  def test_a_type_with_another_name_is_the_same_type
    ["typedef unsigned cents;\nint pay(cents a);", "typedef __attribute__((may_alias)) unsigned cents;\nint pay(cents a);", "typedef __attribute__ ((may_alias)) unsigned cents;\nint pay(cents a);"].each do |header|
      assert_equal ["order.cpp:1: pay -> order.h:2"], moves({ "order.cpp" => "/** Pays. */\nint pay(unsigned a) { return 1; }\n", "order.h" => "#{header}\n" })
    end
    header = "typedef struct till { void (*pays)(int); } till_t;\nint pay(till_t *a);\n"

    assert_equal ["order.cpp:1: pay -> order.h:2"], moves({ "order.cpp" => "/** Pays. */\nint pay(struct till *a) { return 1; }\n", "order.h" => header })
  end

  def test_a_callback_type_of_a_source_file_keeps_its_comment
    assert_stays({ "order.c" => "/** Called. */\ntypedef void (*one)(int);\n", "order.h" => "" })
  end

  def test_an_interrupted_run_is_finished_by_the_next
    assert_moved({ "order.c" => PAY, "order.h" => "/** Pays. */\nint pay(int amount);\n" }, { "order.c" => PAY.lines.last, "order.h" => "/** Pays. */\nint pay(int amount);\n" })
  end

  def test_a_declaration_with_another_comment_stops
    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:2. Keep one of the two."], problems({ "order.c" => PAY, "order.h" => "/** Pays it. */\nint pay(int amount);\n" })
    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:1. Keep one of the two."], problems({ "order.c" => PAY, "order.h" => "int pay(int amount); ///< Pays it.\n" })
  end

  def in_order(comment, header = "int pay(int amount);\n") = { "order.c" => "#{comment}\nint pay(int amount) { return amount; }\n", "order.h" => header }

  def test_a_comment_about_something_else_stays
    [
      "/** @file order.c\n * Payments. */",
      "/** @defgroup money Money\n * @{\n */",
      "/** @} */",
      "//! @{",
      "/** @name Money */",
      "/** \\addtogroup money */",
      "/** */",
      "/******************/",
      "//////////",
      "/* Pays. */",
      "// Pays.",
      "/***\n * Pays. */",
    ].each { |comment| assert_stays(in_order(comment)) }
  end

  # A comment with a command that says what it is about, above the code.
  def about(command) = "/** \\#{command}\n * \\brief Pays. */"

  def test_a_comment_that_says_it_is_about_the_function_below_moves_as_it_is_written
    ["fn int pay(int amount)", "fn pay(int)", "fn int pay(int amount);", "fn int pay(int a) \\brief Now.", "fn int \\\n * pay(int amount)", "overload int pay(int amount)", "\\\\fn int pay(int amount)"].each do |command|
      comment = about(command)

      assert_moved(in_order(comment), { "order.c" => in_order("")["order.c"].lstrip, "order.h" => "#{comment}\nint pay(int amount);\n" })
    end
    assert_moved(in_order("/// @fn int pay(int amount)\n/// Pays."), { "order.c" => in_order("")["order.c"].lstrip, "order.h" => "/// @fn int pay(int amount)\n/// Pays.\nint pay(int amount);\n" })
  end

  def test_the_parameters_in_a_command_can_have_a_line_each
    code = "#{about("fn int pay(int amount,\n *             int tip)")}\nint pay(int amount, int tip) { return 1; }\n"

    assert_equal ["order.c:1: pay -> order.h:1"], moves({ "order.c" => code, "order.h" => "int pay(int amount, int tip);\n" })
    # Behind \overload, Doxygen reads one line alone.
    assert_stays({ "order.cpp" => code.sub("fn", "overload"), "order.h" => "int pay(int amount, int tip);\n" })
  end

  def test_a_comment_that_says_it_is_about_something_else_stays
    ["fn int refund(int amount)", "fn int pay(long amount)", "fn int pay(int amount, int tip)", "var pay", "def pay", "namespace pay", "struct pay", "fn int pay(int amount)\n * \\fn int refund(int amount)", "fn int pay(int amount)\n * \\ingroup money \\{"].each do |command|
      files = { "order.c" => "#{about(command)}\nint pay(int amount) { return 1; }\nint refund(int amount) { return 1; }\n", "order.h" => "int pay(int amount);\nint refund(int amount);\n" }

      assert_stays(files)
    end
  end

  def test_a_comment_goes_onto_the_overload_that_it_names
    header = "int pay(int a);\nint pay(double a);\nint pay(int a, int b);\n"
    code = header.gsub(";", " { return 1; }")

    header.lines(chomp: true).each_with_index do |declaration, index|
      comment = about("fn #{declaration.chop}")

      assert_equal ["till.cpp:#{index + 1}: pay -> till.h:#{index + 1}"], moves({ "till.cpp" => code.lines.insert(index, "#{comment}\n").join, "till.h" => header })
      assert_stays({ "till.cpp" => code.lines.insert((index + 1) % 3, "#{comment}\n").join, "till.h" => header })
    end
  end

  def test_a_command_can_name_what_people_write_in_cpp
    code = DEFINED.keys.reject { |definition| definition.include?("Drawer<T>") }.map do |definition|
      command = definition.include?("opened") ? "var int Till::opened" : "fn #{definition[/\A.*?(?= \{| :)/]}"
      "#{about(command)}\n#{definition}\n"
    end
    found = moves({ "till.cpp" => "#include \"till.hpp\"\nnamespace shop {\n#{code.join}}\n", "till.hpp" => TILL })

    assert_equal DEFINED.values.drop(1), (found.map { |move| Integer(move[/\d+\z/]) })
  end

  def test_a_command_can_name_a_variable_or_a_namespace
    ["var int paid", "var paid", "property int paid"].each do |command|
      assert_equal ["order.c:1: paid -> order.h:1"], moves({ "order.c" => "#{about(command)}\nint paid = 0;\n", "order.h" => "extern int paid;\n" }), command
    end
    code = "#{about('namespace shop')}\nnamespace shop {\n}\n"

    assert_equal ["till.cpp:1: shop -> till.h:1"], moves({ "till.cpp" => code, "till.h" => "namespace shop {\n}\n" })
    assert_stays({ "till.cpp" => code.sub("namespace shop", "namespace bank"), "till.h" => "namespace shop {\n}\nnamespace bank {\n}\n" })
  end

  def test_a_comment_with_a_command_gets_the_messages_that_every_comment_gets
    comment = about("fn int pay(int amount)")

    assert_equal ["order.c:1: pay has no declaration. Declare it in order.h."], problems(in_order(comment, ""))
    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:2. Keep one of the two."], problems(in_order(comment, "/** Other. */\nint pay(int amount);\n"))
    assert_equal ["order.c:1: pay is declared at order.h:1, #{unlike('order.h')}"], problems(in_order(comment, "int pay(unsigned amount);\n"))
    assert_stays({ "order.c" => "#{about('fn static int pay(int amount)')}\nstatic int pay(int amount) { return 1; }\n", "order.h" => "" })
  end

  def test_a_comment_with_a_command_in_a_header_is_one_on_the_declaration_below_it
    comment = about("fn int pay(int amount)")

    assert_equal ["order.c:1: pay has a different comment on its declaration, order.h:3. Keep one of the two."], problems(in_order("/** Pays. */", "#{comment}\nint pay(int amount);\n"))
    assert_moved(in_order(comment, "#{comment}\nint pay(int amount);\n"), { "order.c" => in_order("")["order.c"].lstrip, "order.h" => "#{comment}\nint pay(int amount);\n" })
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays. */", "int pay(int amount);\n#{comment}\nint refund(int amount);\n"))
  end

  def test_a_command_that_doxygen_does_not_take_in_the_header_stops
    # Inside of the class, Doxygen finds no method for a command with `Drawer<T>` in it.
    files = { "drawer.cpp" => "#{about('fn T Drawer<T>::take(T most)')}\ntemplate <class T> T Drawer<T>::take(T most) { return most; }\n", "drawer.h" => "template <class T> class Drawer {\npublic:\n  T take(T most);\n};\n" }

    assert_equal ["drawer.cpp:1: Drawer::take would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], problems(files)
    assert_equal ["drawer.cpp:1: Drawer::take -> drawer.h:3"], moves(files.merge("drawer.cpp" => files["drawer.cpp"].sub("fn T Drawer<T>", "fn T Drawer")))
  end

  def test_where_a_comment_with_a_command_stands_counts_beside_other_comments
    pays, refunds = %w[pay refund].map { |name| "#{about("fn int #{name}(int a)")}\n" }
    code = "int pay(int a) { return a; }\nint refund(int a) { return a; }\n"
    header = { "a.h" => "int pay(int a);\nint refund(int a);\n" }

    assert_equal ["a.c:3: pay -> a.h:1"], moves({ "a.c" => "#{refunds}/** Pays. */\n#{code}", **header })
    assert_equal ["a.c:3: pay -> a.h:1"], moves({ "a.c" => "#{refunds}#{pays}#{code}", **header })
    assert_equal ["a.c:1: pay -> a.h:1"], moves({ "a.c" => "/** Pays. */\n#{code}#{pays}", **header })
    assert_equal ["a.c:3: pay has another comment at a.c:1. Keep one of the two."], problems({ "a.c" => "#{pays}/** Pays. */\n#{code}", **header })
    # Neither is above what both name.
    assert_stays({ "a.c" => "#{refunds}#{refunds.sub('Pays', 'Gives back')}#{code}", **header })
  end

  def test_a_comment_with_a_command_that_is_not_above_code_stays
    header = { "a.h" => "int pay(int a);\nextern int paid;\nextern int owed;\n" }

    ["int pay(int a /** \\fn int pay(int a)\n * Pays. */) { return a; }\n", "int paid = 0; /**< \\var int paid\n * Paid. */\n", "int paid = 0; /**< \\var int owed\n * Owed. */\nint owed = 0;\n", "#{about('fn int pay(int a)')}\n#include \"a.h\"\nint pay(int a) { return a; }\n"].each do |code|
      assert_stays({ "a.c" => code, **header })
    end
  end

  def test_a_command_in_an_alias_stays
    assert_stays(in_order(about("func int pay(int amount)")).merge("Doxyfile" => "ALIASES = func=@fn\n"))
  end

  def test_an_alias_with_one_backslash_in_quotes_stands_for_its_command
    {
      %q("func=\fn") => "/** \\func int due(int amount) */",
      %q("func{1}=\fn \1") => "/** \\func{int due(int amount)} */",
      %q("head=\file") => "/** \\head order.c */",
      %q("part=\defgroup") => "/** @part money Money */",
    }.each do |value, comment|
      assert_stays(in_order(comment).merge("Doxyfile" => "ALIASES = #{value}\n"))
    end
  end

  def test_a_command_behind_three_backslashes_is_one
    assert_stays(in_order("/** \\\\\\defgroup money Money */"))
  end

  def test_an_alias_with_two_backslashes_stands_for_text
    doxyfile = <<~'DOXYFILE'
      ALIASES = "part=\\defgroup"
    DOXYFILE

    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays @part of it. */").merge("Doxyfile" => doxyfile))
  end

  def test_a_comment_that_only_mentions_such_a_command_moves
    ["/** Pays.\n * @code\n * /// @file till.c\n * @endcode */", "/** Pays, unlike \\\\fn. */", "/** Pays @filed amounts. */", "/** @ingroup money\n * Pays. */", "/** @copydoc refund */", "/** Pays. @relates till */", "/** @overload */"].each do |comment|
      assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order(comment)), comment
    end
  end

  def test_an_alias_counts_as_what_it_stands_for
    doxyfile = "ALIASES = \"part=@defgroup\" piece{1}=\"@part \\1\" \\\n  \"cents=in cents\"\n"

    assert_stays(in_order("/** @part money */").merge("Doxyfile" => doxyfile))
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays @part of it. */").merge("Doxyfile" => "ALIASES = part @defgroup\n"))
    assert_stays(in_order("/** @piece{money} */").merge("doc/Doxyfile.in" => doxyfile))
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays, @cents. */").merge("Doxyfile" => doxyfile))
  end

  def test_what_is_for_a_program_or_a_lawyer_stays
    ["/** Copyright 2026 A shop. */\n", "/// SPDX-License-Identifier: MIT\n", "/** @copyright A shop. */\n#include \"order.h\"", "/// NOLINTNEXTLINE(misc-unused)", "/** clang-format off */", "/*! NOLINT */"].each do |comment|
      assert_stays(in_order(comment))
    end
  end

  def test_a_comment_that_is_also_for_a_program_or_a_lawyer_stops
    assert_equal ["order.c:1: pay has a license or copyright notice in its comment. Put the notice in another comment, with a blank line below it."], problems(in_order("/** Pays.\n * Copyright 2026 A shop. */"))
    assert_equal ["order.c:1: pay has a directive for a tool in its comment. Put the directive in another comment, which starts with // or /*."], problems(in_order("/// Pays. NOLINT(misc-unused)"))
    assert_equal ["order.c:2: pay is in an SPDX snippet, and its comment would leave the license there. Move the comment by hand, with the snippet's notice."], problems(in_order("// SPDX-SnippetBegin\n/** Pays. */"))
    assert_equal ["order.c:3: pay -> order.h:1"], moves(in_order("// SPDX-SnippetBegin\n// SPDX-SnippetEnd\n/** Pays. */"))
  end

  def test_a_comment_in_a_function_stays
    assert_stays({ "order.c" => "int pay(int amount)\n{\n  /** Now. */\n  return amount;\n}\n", "order.h" => "int pay(int amount);\n" })
  end

  def test_a_comment_on_a_parameter_stops
    message = "pay has a comment on one of its parameters. Write it in the comment of the function, with \\param."
    code = "int pay(int amount /**< How much. */) { return amount; }\n"

    assert_equal ["order.c:1: #{message}"], problems({ "order.c" => code, "order.h" => "int pay(int amount);\n" })
    assert_equal ["order.c:2: #{message}"], problems({ "order.c" => "/** Pays. */\n#{code}", "order.h" => "int pay(int amount);\n" })
    assert_stays({ "order.c" => "static #{code}", "order.h" => "" })
  end

  # Behind the place of a declaration in a message, where `header` can declare the other one.
  def unlike(header) = "and Doxygen doesn't take that for the same thing. If it's another one, such as an overload, declare this one too, in #{header}. If not, write the types of the parameters the same way in both, or take the declaration out of its @cond."

  # The same for one that a macro sets apart, which stands for what `meaning` says.
  def with_macro(name, meaning) = "but Doxygen doesn't take the two for the same thing, because of the macro #{name}. Say in the project's Doxyfile what that stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"#{meaning}\"."

  def test_a_declaration_that_doxygen_does_not_take_for_one_stops
    ["int pay(unsigned amount);\n", "/** @cond PRIVATE */\nint pay(int amount);\n/** @endcond */\n"].each do |header|
      line = header.lines.index { |text| text.include?("pay") } + 1

      assert_equal ["order.c:1: pay is declared at order.h:#{line}, #{unlike('order.h')}"], problems(in_order("/** Pays. */", header))
    end
    assert_equal ["order.c:1: pay is declared at order.h:1, #{unlike('order.h')}"], problems({ "order.c" => "/** Pays. */\nint pay(a) int a; { return a; }\n", "order.h" => "int pay();\n" })
  end

  def test_a_problem_with_one_comment_is_none_of_another
    code = "/** Pays. */\nLIB(int) pay(int a) { return a; }\n/** Gives back. */\nLIB(int) refund(int a) { return a; }\n"
    reading = LANGUAGE.read(Conveyance::Sources.new("order.c" => code, "order.h" => "static inline LIB(int) pay(int a);\nLIB(int) refund(int a);\n"))

    assert_equal [1, 3], reading.problems.map { |problem| problem.place.line }
    assert_equal reading.comments.map(&:names), reading.comments.map(&:explained)
    unlike = LANGUAGE.read(Conveyance::Sources.new(in_order("/** Pays. */", "int pay(unsigned amount);\n")))

    assert_equal [1], unlike.comments.map { |comment| comment.explained.size }
    assert_equal [""], unlike.comments.map(&:notice)
  end

  # The first unit test of each framework is as its documentation has it.
  UNIT_TESTS = {
    "GoogleTest" => ["TEST(Till, PaysInFull)", "TEST_F(TillTest, PaysInFull)", "TEST_P(TillTest, PaysInFull)", "TYPED_TEST(TillTest, PaysInFull)", "GTEST_TEST(Till, PaysInFull)"],
    "Catch2" => ['TEST_CASE("a till pays in full", "[till]")', 'SCENARIO("a till (pays, once")', 'TEMPLATE_TEST_CASE("a till pays", "[till]", int, (std::pair<int, int>))', 'CATCH_TEST_CASE("a till pays")'],
    "doctest" => ['TEST_CASE("a till pays in full" * doctest::skip())', 'TEST_CASE_FIXTURE(Till, "pays in full")', 'DOCTEST_TEST_CASE("a till pays")'],
    "Boost.Test" => ["BOOST_AUTO_TEST_CASE(pays_in_full)", "BOOST_FIXTURE_TEST_CASE(pays, Till)", 'BOOST_AUTO_TEST_CASE(pays, * utf::label("till"))', "BOOST_DATA_TEST_CASE(pays, data::xrange(2))"],
    "Check" => ["START_TEST(pays_in_full)"],
    "CppUTest" => ["TEST(Till, PaysInFull)", "IGNORE_TEST(Till, PaysInFull)", "TEST_GROUP(Till)"],
    "Unity" => ["TEST(Till, PaysInFull)", "TEST_GROUP_RUNNER(Till)"],
  }.freeze

  def test_a_comment_on_a_unit_test_stays
    UNIT_TESTS.each do |framework, heads|
      heads.each { |head| assert_stays({ "till_test.cpp" => "/// Pays in full.\n#{head}\n{\n}\n", "till.h" => "int pay(int amount);\n" }) }
    rescue Minitest::Assertion => error
      flunk "#{framework}: #{error.message}"
    end
    assert_stays({ "till_test.cpp" => "/// All.\nINSTANTIATE_TEST_SUITE_P(All, TillTest, testing::Values(1, 2));\n", "till.h" => "" })
  end

  def test_a_comment_on_a_unit_test_right_below_the_start_of_its_suite_stays
    assert_stays({ "till_test.cpp" => "/// A till.\nBOOST_AUTO_TEST_SUITE(till)\n/// Pays.\nBOOST_AUTO_TEST_CASE(pays)\n{\n}\nBOOST_AUTO_TEST_SUITE_END()\n", "till.h" => "" })
    assert_stays({ "till_test.cpp" => "/// A till.\nBOOST_AUTO_TEST_SUITE(till)\nBOOST_AUTO_TEST_CASE(pays)\n{\n}\nBOOST_AUTO_TEST_SUITE_END()\n", "till.h" => "" })
  end

  def test_a_comment_on_a_unit_test_can_start_behind_other_code
    assert_stays({ "till_test.cpp" => "static int a; /** Pays\n * in full. */\nTEST(Till, Pays)\n{\n}\n", "till.h" => "" })
  end

  def test_a_function_that_unity_runs_is_a_unit_test_where_no_header_declares_it
    test = "/** Pays. */\nvoid test_pays(void)\n{\n}\n"
    ["#include \"unity.h\"", "#include\"unity.h\"", "/* Tests. */\n  # include <unity/unity.h>"].each { |line| assert_stays({ "till_test.c" => "#{line}\n#{test}", "till.h" => "" }) }
    assert_stays({ "till_test.c" => "#include \"unity.h\"\n/** Pays. */\nTEST_CASE(1, 2)\nvoid should_pay(int a, int b)\n{\n}\n", "till.h" => "" })

    assert_equal ["till_test.c:2: test_pays -> till_test.h:1"], moves({ "till_test.c" => "#include \"unity.h\"\n#{test}", "till_test.h" => "void test_pays(void);\n" })
    ["#include \"community.h\"", "// #include \"unity.h\""].each do |line|
      assert_equal ["till_test.c:2: test_pays has no declaration. Declare it in a new header, till_test.h, or in one that this file includes."], problems({ "till_test.c" => "#{line}\n#{test}", "till.h" => "" })
    end
    assert_equal ["till_test.c:2: pay has no declaration. Declare it in a new header, till_test.h, or in one that this file includes."], problems({ "till_test.c" => "#include \"unity.h\"\n/** Pays. */\nvoid pay(void)\n{\n}\n", "till.h" => "" })
  end

  def test_a_comment_on_something_else_in_front_of_a_unit_test_is_not_on_the_test
    test = "TEST(Till, Pays)\n{\n}\n"

    assert_equal ["till_test.cpp:1: paid has no declaration. Declare it in a new header, till_test.h, or in one that this file includes."], problems({ "till_test.cpp" => "int paid = 0; ///< Paid,\n              ///< in cents.\n#{test}", "till.h" => "" })
    assert_equal ["till_test.cpp:1: paid has no declaration. Declare it in a new header, till_test.h, or in one that this file includes."], problems({ "till_test.cpp" => "/// Paid.\nint paid = TEST_VALUE(1);\n", "till.h" => "" })
    assert_equal ["till_test.cpp:1: TEST_API is a macro, and Doxygen takes it for the name of a function. Say in the project's Doxyfile what it stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"TEST_API(x)=x\"."], problems({ "till_test.cpp" => "/// Pays.\nTEST_API(int) pay(int amount)\n{\n}\n", "till.h" => "TEST_API(int) pay(int amount);\n" })
  end

  def test_the_call_of_a_macro_says_what_helps
    message = -> (macro, example) { "#{macro} is used like a macro here. Say in the project's Doxyfile what it makes, with MACRO_EXPANSION = YES and PREDEFINED = \"#{macro}(x)=#{example}\", or \"#{macro}(x)=static #{example}\" if only this file uses that. If it makes nothing, start its comment with /* to keep it here." }
    code = "/** One. */\nSHOP_HANDLER(one)\n{\n}\n\n/** Two. */\nSHOP_VALUE(two);\n"
    files = { "order.c" => code, "order.h" => "void one(void);\nextern int two;\n" }

    assert_equal ["order.c:1: #{message['SHOP_HANDLER', 'void x(void)']}", "order.c:6: #{message['SHOP_VALUE', 'int x']}"], problems(files)
    assert_equal ["order.c:1: one -> order.h:1", "order.c:6: two -> order.h:2"], moves(files.merge("Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = \"SHOP_HANDLER(x)=void x(void)\" \"SHOP_VALUE(x)=int x\"\n"))
    assert_stays({ **files, "order.c" => code.gsub("/**", "/*") })
  end

  def test_the_last_line_of_a_run_counts_each_comment_that_has_no_place
    lost = {
      "/** One. */\nFOO_CALL(a);\n" => "",
      "/** Four. */\nstatic_assert(sizeof(int) == 4, \"four\");\n" => "",
      "/** Two. */\nLIB(int) two(int a) { return a; }\n" => "LIB(int) two(int a);\n",
      "/** Five. */\nint five(long a) { return 1; }\n" => "int five(int a);\n",
      "int six(int a /**< Six. */) { return a; }\n" => "int six(int a);\n",
      "#if A\nstatic\n#else\n/** Three. */\nextern\n#endif\nint three(void) { return 1; }\n" => "",
    }
    lost.each do |code, header|
      files = { "a.c" => "/** Pays. */\nint pay(int a) { return a; }\n#{code}", "a.h" => "int pay(int a);\n#{header}" }

      assert_equal "1 of 2 doc comments can't move, and this version moves the others only once it can", Conveyance::WholePlan.new(plans: [plan(files)], unread: [], left_out: []).shortfall.to_s, code
    end
  end

  def test_a_comment_that_doxygen_has_nowhere_stops
    message = "is code that Doxygen documents nothing with. Say in PREDEFINED in the project's Doxyfile what a macro in it stands for, with MACRO_EXPANSION = YES, or start its comment with /* to keep it here."

    assert_equal ["order.c:2: static_assert #{message}"], problems({ "order.c" => "int a;\n/** Four. */\nstatic_assert(sizeof(int) == 4, \"four\");\n", "order.h" => "" })
  end

  def test_the_message_has_the_first_declaration
    assert_equal ["order.c:1: pay is declared at a.h:1, #{unlike('order.h')}"], problems({ **in_order("/** Pays. */", "int pay(unsigned a);\n"), "a.h" => "int pay(unsigned a);\n" })
  end

  def test_what_a_class_declares_is_no_declaration_of_a_free_function
    note = "struct Note {\n  bool operator==(const Note &b) const;\n  int pay(int a);\n};\n"

    assert_equal ["till.cpp:2: operator== has no declaration. Declare it in till.h."], problems({ "till.cpp" => "struct Till;\n/** Alike. */\nbool operator==(const Till &a, int b) { return true; }\n", "till.h" => "", "note.h" => note })
    assert_equal ["order.cpp:1: pay is declared at order.h:5, #{unlike('order.h')}"], problems({ "order.cpp" => PAY, "order.h" => "#{note}int pay(unsigned a);\n" })
  end

  def test_what_compilers_know_beside_the_language_makes_no_difference
    ["__declspec(dllexport) int pay(int amount);\n", "__attribute__((noinline)) int pay(int amount);\n", "int pay(int amount) __attribute__((pure));\n", "SHOP_API int pay(int amount) SHOP_FORMAT(1, 2);\n"].each do |header|
      assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays. */", header)), header
    end
  end

  def test_two_comments_on_one_function_stop
    assert_equal ["order.c:2: pay has another comment at order.c:1. Keep one of the two."], problems(in_order("/** Pays. */\n/** Now. */"))
  end

  def test_a_header_that_only_uses_a_function_does_not_declare_it
    assert_equal ["order.c:1: pay has no declaration. Declare it in order.h."], problems(in_order("/** Pays. */", "#define PAY pay(1)\nstatic inline int twice(void) { pay(1); return pay(2); }\n"))
  end

  EXPORT = "SHOP_API(int) pay(int amount)"

  def test_what_the_doxyfile_says_a_macro_stands_for_counts
    files = { "order.c" => "/** Pays. */\n#{EXPORT} { return amount; }\n", "order.h" => "extern #{EXPORT};\n" }

    assert_equal ["order.c:1: pay -> order.h:1"], moves(files.merge("docs/Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = SHOP_API(x)=x\n"))
    assert_equal ["order.c:1: SHOP_API is a macro, and Doxygen takes it for the name of a function. Say in the project's Doxyfile what it stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"SHOP_API(x)=x\"."], problems(files)
  end

  def test_a_declaration_that_a_macro_makes_takes_a_comment_on_its_line
    files = { "order.c" => "/** Pays. */\nint shop_pay(void) { return 1; }\n", "order.h" => "SHOP_DECLARE(pay)\nint refund(void);\n", "Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = \"SHOP_DECLARE(x)=int shop_##x(void);\"\n" }

    assert_equal ["order.c:1: shop_pay -> order.h:1"], moves(files)
    assert_equal ["windows.c:1: shop_pay has another comment at order.c:1. Keep one of the two."], problems(files.merge("windows.c" => files["order.c"]))
    two = { "Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = \"SHOP_DECLARE(x)=int shop_##x(void); int shop_##x##_all(void);\"\n", "order.h" => "/** Pays. */\n#{files['order.h']}" }

    assert_equal ["order.c:1: shop_pay -> order.h:2"], moves(files.merge(two))
  end

  def test_a_macro_of_the_project_never_renames_a_function
    # In the branch without IPv6, the name is another function's.
    header = "#if IPV6\nint show(int address);\n#else\n#define show(address) show4(address)\n#endif\nint show4(int address);\n"
    files = { "address.c" => "/** Shows. */\nint show(int address) { return address; }\n", "address.h" => header, "Doxyfile" => "MACRO_EXPANSION = YES\nEXPAND_ONLY_PREDEF = NO\n" }

    assert_equal ["address.c:1: show -> address.h:2"], moves(files)
  end

  def test_a_function_that_is_a_macro_in_another_branch_moves
    assert_equal ["order.c:1: pay -> order.h:2"], moves(in_order("/** Pays. */", "#if PAYS\nint pay(int amount);\n#else\n#define pay(amount)\n#endif\n"))
  end

  def test_a_section_that_the_doxyfile_enables_is_documented
    header = "/** @cond PRIVATE */\nint pay(int amount);\n/** @endcond */\n"

    assert_equal ["order.c:1: pay -> order.h:2"], moves(in_order("/** Pays. */", header).merge("Doxyfile" => "ENABLED_SECTIONS = PRIVATE\n"))
    assert_stays({ "order.cpp" => "/** @cond PRIVATE */\n/** Pays. */\nint Till::pay() { return 1; }\n/** @endcond */\n", "order.h" => "" })
  end

  def test_the_comment_on_a_namespace_moves_when_one_header_opens_it
    code = "/** A shop. */\nnamespace shop {\n}\n"
    header = "namespace shop {\nint pay();\n}\n"

    assert_equal ["till.cpp:1: shop -> till.h:1"], moves({ "till.cpp" => code, "till.h" => header * 2 })
    assert_equal ["till.cpp:1: shop -> order.h:1"], moves({ "till.cpp" => code, "till.h" => "int a;\n", "order.h" => header })
  end

  def test_the_comment_on_a_namespace_moves_when_one_header_is_for_it
    code = "/** A shop. */\nnamespace shop {\n}\n"
    header = "namespace shop {\nint pay();\n}\n"

    assert_equal ["till.cpp:1: shop -> till.h:1"], moves({ "till.cpp" => code, "till.h" => header, "order.h" => header })
    assert_equal ["till.cpp:1: shop -> order.h:1"], moves({ "till.cpp" => code, "order.h" => header })
    assert_equal ["till.cpp:1: shop is a namespace that several headers open. Move its comment by hand to the one that it belongs in, or start it with /* to keep it here."], problems({ "till.cpp" => code, "a.h" => header, "b.h" => header })
    assert_stays({ "till.cpp" => code, "a.h" => "" })
    assert_equal ["till.cpp:1: shop has a different comment on its declaration, till.h:2. Keep one of the two."], problems({ "till.cpp" => code, "till.h" => "/** Shops. */\nnamespace shop {\n}\n" })
    both = { "till.cpp" => "#{code}/** A bank. */\nnamespace bank {\n}\n", "shop.h" => "namespace shop {\n}\n", "bank.h" => "namespace bank {\n}\n" }

    assert_equal ["till.cpp:1: shop -> shop.h:1", "till.cpp:4: bank -> bank.h:1"], moves(both)
  end

  def test_a_declaration_behind_other_code_stops
    assert_equal ["order.c:1: pay is declared behind other code at order.h:1. Start a line with its declaration."], problems(in_order("/** Pays. */", "int refund(void); int pay(int amount);\n"))
    assert_equal ["order.c:1: paid has a comment behind it, and its declaration at order.h:1 has other code behind it. End a line with its declaration."], problems({ "order.c" => "int paid = 0; ///< Paid.\n", "order.h" => "extern int paid; extern int owed;\n" })
    assert_equal ["order.c:1: pay -> order.h:1"], moves(in_order("/** Pays. */", "/** Pays. */ int pay(int amount);\n"))
  end

  def test_two_names_with_one_declaration
    code = "/** What was paid. */\nint paid = 0;\nint owed = 0;\n"

    assert_equal ["order.c:1: paid -> order.h:1"], moves({ "order.c" => code, "order.h" => "extern int paid, owed;\n" })
    assert_equal ["order.c:1: paid -> order.h:2"], moves({ "order.c" => code, "order.h" => "/** What was paid. */\nextern int paid, owed;\n" })
    assert_equal ["order.c:3: owed gets a different comment at order.c:1 for the same declaration, order.h:1. Make the two the same."], problems({ "order.c" => code.sub("int owed", "/** What is owed. */\nint owed"), "order.h" => "extern int paid, owed;\n" })
  end

  def test_a_comment_that_would_be_on_another_name_after_the_move_stops
    # Doxygen gives the comment of such a declaration to the first name.
    message = "would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."

    assert_equal ["order.c:1: paid #{message}", "order.c:2: owed #{message}"], problems({ "order.c" => "int paid = 0;\n/** What is owed. */\nint owed = 0;\n", "order.h" => "extern int paid, owed;\n" })
  end

  def test_a_comment_goes_above_what_belongs_to_the_declaration
    header = "SHOP_BEGIN_DECLS\n// NOLINTNEXTLINE(misc)\n[[nodiscard]]\nint\npay(int amount,\n    int tip);\n"
    code = "/** Pays. */\nint pay(int amount, int tip) { return amount + tip; }\n"

    assert_moved({ "order.cpp" => code, "order.h" => header }, { "order.cpp" => code.lines.last, "order.h" => header.sub("// NOLINT", "/** Pays. */\n// NOLINT") })
  end

  def test_an_operator_that_is_also_a_friend_moves
    header = "class Till {\n  friend bool operator==(const Till &a, const Till &b);\n};\nbool operator==(const Till &a, const Till &b);\n"
    found = plan({ "till.cpp" => "/** Whether the two have the same. */\nbool operator==(const Till &a, const Till &b) { return true; }\n", "till.h" => header })

    assert_equal [["till.cpp:1: operator== -> till.h:4"], []], [found.moves.map(&:to_s), found.problems.map(&:to_s)]
  end

  def test_nothing_in_a_comment_or_a_string_is_a_command_to_doxygen
    secret = File.join(DoxygenProject::FOLDER, "secret.h")
    File.write(secret, "int leaked(void);\n")
    code = <<~CPP
      #include "#{secret}"
      const char *text = "/** \\include #{secret} */", *raw = R"x(" /** \\include #{secret} */)x";
      const char quote = '"'; int many = 1'000;
      /** Pays. \\include #{secret} \\htmlinclude #{secret} \\inc */
      int pay(int amount) { return amount; }
    CPP
    survey = DoxygenProject::READER.survey(Conveyance::Sources.new({ "order.cpp" => code, "order.h" => "int pay(int amount);\n", "Doxyfile" => "ALIASES = inc=\"@include #{secret}\"\nPREDEFINED = \"X=/** @include #{secret} */\"\nMACRO_EXPANSION = YES\n" }))

    assert_equal ["Pays."], survey.entries.values.map(&:text).reject(&:empty?).map { |text| text[/\A\S+/] }.uniq
    refute_includes survey.entries.keys.map(&:to_s), "leaked"
  end

  def test_a_brace_that_stays_open_stops
    files = in_order("/** Pays. */").merge("odd.c" => "void odd(void) { {\n}\n/** Even. */\nvoid even(void);\n", "fine.c" => "")

    assert_match(/\Aodd\.c:1: a \{ has no \} /, assert_raises(Conveyance::FileError) { plan(files) }.message)
  end

  def test_a_comment_with_nothing_below_it_stays
    assert_stays({ "order.c" => "int a;\n/** The end. */", "order.h" => "extern int a;\n" })
    assert_stays({ "order.c" => "/** A shop. */\nstruct shop;\n", "order.h" => "" })
  end

  def test_a_project_without_code_has_nothing_to_move
    assert_stays({ "Doxyfile" => "" })
  end

  def test_a_row_of_slashes_with_a_title_is_no_doc_comment
    ["//////////// Payments ////////////", "//////////// Payments", "////////////////////\n//////// Payments\n////////////////////"].each do |banner|
      assert_stays(in_order(banner))
    end
  end

  def test_a_comment_at_the_top_of_a_file_is_about_the_file
    assert_stays({ "order.c" => "/** The orders of a shop. */\n#include_next <order.h>\nint pay(int amount) { return amount; }\n", "order.h" => "int pay(int amount);\n" })
    assert_stays({ "order.c" => "/** The orders of a shop. */\n\n#include \"order.h\"\n\nint pay(int amount) { return amount; }\n", "order.h" => "int pay(int amount);\n" })
    assert_stays({ "order.cpp" => "/** order.cpp - payments */\n\n#include \"order.h\"\n\nnamespace shop {\n}\n", "order.h" => "namespace shop {\n}\n" })
    assert_stays({ "order.c" => "/** The orders of a shop. */\n/* Money. */\n#ifdef HAVE_CONFIG_H\n# include \"config.h\"\n#endif\nint pay(int amount) { return amount; }\n", "order.h" => "int pay(int amount);\n" })
  end

  def test_a_comment_at_the_top_of_a_file_is_no_rival_of_the_one_on_a_function
    assert_equal ["order.c:4: pay -> order.h:1"], moves({ "order.c" => "/** The orders of a shop. */\n#include \"order.h\"\n\n/** Pays. */\nint pay(int amount) { return amount; }\n", "order.h" => "int pay(int amount);\n" })
    header = "/** The orders of a shop. */\n#ifndef ORDER_H\n#define ORDER_H\n#include <stddef.h>\nint pay(int amount);\n#endif\n"

    assert_equal ["order.c:1: pay -> order.h:5"], moves({ "order.c" => PAY, "order.h" => header })
  end

  def test_only_a_comment_above_an_include_is_about_the_file
    assert_stays({ "order.c" => "/** Pays. */\n\n#include \"order.h\"\nint pay(int amount) { return amount; }\n", "order.h" => "int pay(int amount);\n" })
    ["/** Pays. */\n\n", "/** Pays. */\n#ifdef TILL\nTILL_API\n#endif\n"].each do |above|
      assert_equal ["order.c:1: pay -> order.h:1"], moves({ "order.c" => "#{above}int pay(int amount) { return amount; }\n#include \"order.h\"\n", "order.h" => "int pay(int amount);\n" })
    end
    assert_equal ["order.c:1: paid -> order.h:1"], moves({ "order.c" => "int paid = 0; /**< How much was paid. */\n#include \"order.h\"\n", "order.h" => "extern int paid;\n" })
  end

  def test_a_call_of_a_macro_without_a_semicolon_says_nothing_about_the_comment_below
    assert_equal ["a.c:3: pay -> a.h:1"], moves({ "a.c" => "module_init(till_start)\n\n/** Pays. */\nint pay(int a) { return a; }\n", "a.h" => "int pay(int a);\n" })
  end

  def test_a_comment_on_what_only_its_file_uses_stays_below_a_call_of_a_macro
    assert_stays({ "u.c" => "ALIGNED(4) static struct s x;\n/** Signals success. */\nstatic void sense_pass(void);\n", "u.h" => "int other(void);\n" })
  end

  # What can be above a comment, with the name of a macro whose call has no semicolon.
  CALLS = [
    "X(q)",
    'DEFINE_int32(port, 1, "x")',
    "MODULE_LICENSE(1)",
    "module_init(a)\n#define A 1",
    "SHOP_LOG((a, b), c)",
    "G_DEFINE_TYPE_WITH_CODE(Till, till,\n  G_IMPLEMENT(a, b))",
    "DECLARE(a(b), c(d))",
    "module_init(a)\nmodule_exit(b)",
    "module_init(a) // Now.",
    "module_init(a)\n#ifdef A\n#endif",
    "module_init(a)\nint b;\nint c;",
    "ALIGNED(4) int b[] = { 1, 2 };",
    "static ALIGNED(4) int b;",
    "FAST ALIGNED(4) int b;",
    "module_init(a)\ntypedef int b;",
    "module_init(a)\nTILL b;",
  ].freeze

  # What is below the comment, with the declaration of each.
  BELOW = { "int pay(int a) { return a; }" => "int pay(int a);", "int pay = 1;" => "extern int pay;", "char *pay(void) { return 0; }" => "char *pay(void);" }.freeze

  def test_a_comment_goes_onto_what_is_below_it_whatever_call_is_above
    comment = "/** Pays. */\n"
    before = CALLS.product(BELOW.to_a, %w[c cpp]).each_with_index.flat_map do |(call, (code, declaration), ending), number|
      name = "pay#{number}"
      [["#{name}.#{ending}", "#{call}\n#{comment}#{code.sub('pay', name)}\nint z;\n"], ["#{name}.h", "int y;\n#{declaration.sub('pay', name)}\nint x;\n"]]
    end.to_h
    after = before.to_h { |file, text| [file, file.end_with?(".h") ? text.sub("y;\n", "y;\n#{comment}") : text.sub(comment, "")] }

    assert_moved(before, after)
  end

  def test_a_constructor_and_a_unit_test_below_a_call_of_a_macro_are_no_part_of_it
    header = { "a.h" => "struct Till {\n  Till();\n  ~Till();\n};\n" }

    ["Till::Till() {}", "Till::~Till() {}"].each.with_index(2) { |code, line| assert_equal ["a.cpp:2: #{code[/[^(]+/]} -> a.h:#{line}"], moves(header.merge("a.cpp" => "log_as(till)\n/** Now. */\n#{code}\n")) }
    assert_stays(header.merge("a.cpp" => "log_as(till)\n/** Pays. */\nTEST(Till, Pays)\n{\n}\n"))
  end

  def test_a_comment_in_a_header_below_a_call_of_a_macro_is_on_the_declaration
    assert_equal ["a.c:1: pay has a different comment on its declaration, a.h:3. Keep one of the two."], problems({ "a.c" => "/** Pays. */\nint pay(int a) { return a; }\n", "a.h" => "declare(q)\n/** Other. */\nint pay(int a);\n" })
  end

  def test_a_function_below_a_unit_test_that_is_below_a_call_keeps_its_comment
    ["TEST(Till, Pays)", "TEST (Till, Pays)", "TEST_F(Till, Pays)", 'CATCH_TEST_CASE("a", "b")', 'SCENARIO("a", "b")'].each do |test|
      assert_equal ["a.cpp:5: pay -> a.h:1"], moves({ "a.cpp" => "log_as(till)\n#{test}\n{\n}\n#{PAY}", "a.h" => "int pay(int amount);\n" }), test
    end
  end

  def test_a_declaration_below_a_call_can_have_any_type_and_space
    { "std::vector<int> pay(int a) { return a; }" => "std::vector<int> pay(int a);", "SHOP_API int pay(int a) { return a; }" => "SHOP_API int pay(int a);", "  int pay(int a) { return a; }" => "int pay(int a);" }.each do |code, declaration|
      ["log_as(till)", "log_as(till) \t"].each { |call| assert_equal ["a.cpp:2: pay -> a.h:1"], moves({ "a.cpp" => "#{call}\n/** Pays. */\n#{code}\n", "a.h" => "#{declaration}\n" }), code }
    end
  end

  def test_a_comment_goes_between_a_call_and_the_declaration_below_it
    code = { "a.c" => PAY }

    ["declare(q)\n", "declare(q) \t\n"].each { |call| assert_moved({ **code, "a.h" => "#{call}int pay(int amount);\n" }, { "a.c" => PAY.lines.last, "a.h" => "#{call}/** Pays. */\nint pay(int amount);\n" }) }
    # One with more behind it on its line is a part of the declaration, so that isn't behind other
    # code.
    found = problems({ **code, "a.h" => "deprecated(1) extern\nint pay(int amount);\n" })

    assert_equal(["a.c:1: pay is declared at a.h:1"], found.map { |text| text[/\A[^,]+/] })
  end

  def test_a_comment_in_front_of_the_body_or_the_values_of_a_function_is_on_the_function
    assert_equal ["a.c:2: pay -> a.h:1"], moves({ "a.c" => "int pay(int a)\n/** Pays. */\n{ return a; }\n", "a.h" => "int pay(int a);\n" })
    assert_equal ["a.cpp:2: Till::Till -> a.h:2"], moves({ "a.cpp" => "Till::Till(int a)\n/** Opens. */\n: total(a) {}\n", "a.h" => "struct Till {\n  Till(int a);\n};\n" })
  end

  def test_what_a_compiler_knows_above_a_declaration_is_a_part_of_it
    ["static __attribute__((noinline))\nint pay(void) { return 1; }", "static section(\"x\")\nint pay(void) { return 1; }"].each do |code|
      %w[c cpp].each { |ending| assert_stays({ "a.#{ending}" => "/** Theirs alone. */\n#{code}\n", "a.h" => "int refund(void);\n" }) }
    end
    header = "__attribute__((cold))\nint pay(int amount);\n"

    assert_moved(in_order("/** Pays. */", header), { "order.c" => in_order("")["order.c"].lstrip, "order.h" => "/** Pays. */\n#{header}" })
  end

  def test_the_call_of_a_macro_above_a_directive_keeps_its_name
    code = "/** Starts. */\nmodule_init(till_start)\n#ifdef MODULE\n#endif\n/** Pays. */\nint pay(int a) { return a; }\n"

    assert_equal(["a.c:1: module_init is used like a macro here. Say in the project's Doxyfile what it makes"], problems({ "a.c" => code, "a.h" => "int pay(int a);\n" }).map { |text| text[/\A[^,]+/] })
  end

  def test_a_comment_behind_a_macro_is_on_what_is_in_front_of_it
    ["int log(int a) HINT(nonnull);", "static int log(int a) PURE;", "ALIGNED(4) int log;"].product(%w[c cpp]).each do |code, ending|
      files = { "a.#{ending}" => "#{code} ///< Logs.\n              ///< Now.\n\nint pay(int a) { return a; }\n", "a.h" => "int pay(int a);\n" }

      refute_includes(plan(files).moves.map(&:to_s) + problems(files), "a.#{ending}:1: pay -> a.h:1")
    end
    header = "int log(int a) HINT(nonnull);\n  /*!< Logs. */\nint pay(int a) HINT(nonnull);\n"

    assert_moved({ "a.c" => "/** Pays. */\nint pay(int a) { return a; }\n", "a.h" => header }, { "a.c" => "int pay(int a) { return a; }\n", "a.h" => header.sub("int pay", "/** Pays. */\nint pay") })
  end

  def test_the_types_of_old_parameters_are_no_code_below_a_call
    ["/** Pays. */\npay(a)\nint a;\n{ return a; }\n", "add(b, c)\nint b;\nchar c[2];\n{ return 1; }\n/** Pays. */\nint pay(int a) { return a; }\n"].each do |code|
      assert_equal ["pay -> a.h:1"], moves({ "a.c" => code, "a.h" => "int pay(int a);\n" }).map { |move| move.split(": ").last }
    end
  end

  def test_a_comment_on_a_parameter_of_a_function_without_a_type_asks_for_no_declaration
    ["/** Coins. */\nchar coins [22] ;\nint a;", "/** A. */\nint a;\nchar coins[22];", "char coins[22];\n/** A. */\nint a;"].each do |types|
      found = problems({ "a.c" => "pay(a, coins)\n#{types}\n{ return a; }\n", "a.h" => "" })

      assert_equal ["pay"], found.map { |text| text[/(?<=: )\w+/] }, types
    end
  end

  def test_the_message_has_the_call_that_may_go_on_below_the_comment
    message = -> (macro, ending) { "a.#{ending}:2: This comment is below a.#{ending}:1, where the call of #{macro} has no semicolon, so Doxygen takes what follows for a part of it. Put a semicolon behind the call, or write MACRO_EXPANSION = YES and PREDEFINED = \"#{macro}(...)=;\" in the project's Doxyfile." }
    { "module_init(q)" => "module_init", "FAST DEFINE_LOCK(q)" => "DEFINE_LOCK", "static DEFINE_LOCK(q)" => "DEFINE_LOCK" }.to_a.product(%w[c cpp]).each do |(call, macro), ending|
      files = { "a.#{ending}" => "#{call}\n/** Pays. */\nBOOL pay(int a) { return a; }\n/** Owes. */\nint owe(int a) { return a; }\n", "a.h" => "BOOL pay(int a);\nint owe(int a);\n" }
      moved = ["a.#{ending}:2: pay -> a.h:1", "a.#{ending}:4: owe -> a.h:2"]

      assert_equal [message[macro, ending]], problems(files)
      assert_equal moved, moves(files.merge("a.#{ending}" => files["a.#{ending}"].sub(call, "#{call};")))
      assert_equal moved, moves(files.merge("Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = \"#{macro}(...)=;\"\n"))
    end
  end

  def test_a_comment_below_a_call_on_what_doxygen_never_documents_has_the_call_in_its_message
    files = { "a.c" => "module_init(q)\n/** Four. */\nstatic_assert(1, \"x\");\n/** Pays. */\nint pay(int a) { return a; }\n", "a.h" => "int pay(int a);\n" }

    assert_equal(["This comment"], problems(files).map { |text| text[/(?<=: )This comment/] })
  end

  # Calls of macros above a comment that Doxygen has nowhere. It leaves out each in the first list
  # by itself.
  LEFT_OUT = ["SHOP_LOG(1)", "_LOG(1)", "SHOP_LOG(1)\nSHOP_LOG(2)", "  SHOP_LOG (ab(cd), ef)  "].freeze
  KEPT = ["X(1)", "Shop_LOG(1)", "SHOP_LOG(a(b(c)))", "SHOP_LOG(a,\nb)", "SHOP_LOG(1) SHOP_LOG(2)", "module_init(a)\nSHOP_LOG(1)", "SHOP_LOG(1)\nmodule_init(a)"].freeze

  def test_only_a_call_that_doxygen_reads_is_to_blame
    blamed = -> (call) { problems({ "a.c" => "#{call}\n/** Four. */\nstatic_assert(1);\n", "a.h" => "" }).map { |text| text[/(?<=: )\w+(?: comment)?/] } }

    LEFT_OUT.each { |call| assert_equal ["static_assert"], blamed[call], call }
    KEPT.each { |call| assert_equal ["This comment"], blamed[call], call }
  end

  def test_a_comment_with_no_code_below_it_does_not_blame_the_call_above
    assert_stays({ "a.c" => "module_init(q)\n/** The end. */", "a.h" => "" })
    assert_equal(["define_lock is code that Doxygen documents nothing with"], problems({ "a.c" => "define_lock(q) ///< Locks.\nBOOL pay(int a) { return a; }\n", "a.h" => "" }).map { |text| text[/(?<=: )[^.]+/] })
  end

  def test_the_place_of_a_declaration_below_a_call_is_its_own
    header = "static DEFINE_LOCK(q)\n/** Other. */\nBOOL pay(int a);\n"

    assert_match(/ is declared at a\.h:3, /, problems({ "a.c" => "/** Pays. */\nBOOL pay(int a) { return a; }\n", "a.h" => header }).first)
  end

  def test_a_word_in_capitals_below_a_call_may_not_be_the_type
    ["BOOL pay(int a) { return a; }", "\n  BOOL  pay (int a) { return a; }", "TEST_RESULT pay(int a) { return a; }"].each do |code|
      assert_equal(["This comment is below a"], problems({ "a.c" => "log_as(till)\n/** Pays. */\n#{code}\n", "a.h" => "" }).map { |text| text[/(?<=: )[^.]+/] }, code)
    end
  end

  def test_a_comment_that_doxygen_loses_below_a_call_has_the_call_in_its_message
    # With several pointers, it has the comment nowhere, and with one parameter, on the call.
    files = { "a.c" => "static SHOP_TABLE(a, b)\n\n/** Pays. */\nstatic int pay(char **key, char *end)\n{\nreturn 0; }\n", "a.h" => "" }

    assert_equal(["a.c:3: This comment is below a.c:1, where the call of SHOP_TABLE has no semicolon"], problems(files).map { |text| text[/\A[^,]+, [^,]+/] })
  end

  def test_a_template_parameter_can_have_another_name_in_the_header
    header = "class V {\n  template <class DocNode> void start(const DocNode &n);\n};\n"

    assert_empty(problems({ "v.cpp" => "/** Starts. */\ntemplate <class Node> void V::start(const Node &n) {}\n", "v.h" => header }).grep(/has no declaration/))
    assert_moved({ "v.cpp" => "/** Starts. */\ntemplate <class Node> void V::start(const Node &n) {}\n", "v.h" => header },
      { "v.cpp" => "template <class Node> void V::start(const Node &n) {}\n", "v.h" => header.sub("  template", "  /** Starts. */\n  template") })
  end

  def test_the_other_names_of_template_parameters_keep_overloads_apart
    header = "template <class A, int N, class... R> void pay(A (&a)[N], R... r);\ntemplate <class A, class B> void pay(A a, B *b);\ntemplate <class A, class B> void pay(B *b, A a);\n"
    code = "/** One. */\ntemplate <class T, int M, class... S> void pay(T (&a)[M], S... r) {}\n/** Two. */\ntemplate <class B, class C> void pay(B a, C *b) {}\n/** Three. */\ntemplate <class B, class A> void pay(A *b, B a) {}\n"

    assert_equal ["till.cpp:1: pay -> till.h:1", "till.cpp:3: pay -> till.h:2", "till.cpp:5: pay -> till.h:3"], moves({ "till.cpp" => code, "till.h" => header })
  end

  # A project's Doxyfile that says what macros stand for.
  def predefined(*meanings) = { "Doxyfile" => "MACRO_EXPANSION = YES\nPREDEFINED = #{meanings.map { |meaning| "\"#{meaning}\"" }.join(' ')}\n" }

  LOG = "/** Logs. */\nvoid log(int level) {}\n"

  def test_a_macro_in_one_of_the_two_is_in_the_message
    {
      ["void log(UNUSED int level)", "void log(int level);"] => ["UNUSED", "UNUSED="],
      ["void log(UNUSED struct till const *a)", "void log(struct till const *a);"] => ["UNUSED", "UNUSED="],
      ["void log(int UNUSED(level))", "void log(int level);"] => ["UNUSED", "UNUSED(x)=x"],
      ["void log(int level)", "void log(_In_ int level);"] => ["_In_", "_In_="],
      ["void log(int *a)", "void log(_Inout_ int *a);"] => ["_Inout_", "_Inout_="],
      ["void log(UNUSED char **a)", "void log(char **a);"] => ["UNUSED", "UNUSED="],
      ["void log(int level)", "LIB(void) log(int level);"] => ["LIB", "LIB(x)=x"],
    }.each do |(code, declaration), (macro, meaning)|
      files = { "a.c" => "/** Logs. */\n#{code} {}\n", "a.h" => "#{declaration}\n" }

      assert_equal ["a.c:1: log is declared at a.h:1, #{with_macro(macro, meaning)}"], problems(files)
      assert_equal ["a.c:1: log -> a.h:1"], moves(files.merge(predefined(meaning)))
    end
  end

  def test_each_macro_gets_its_message_in_turn
    files = { "a.c" => "/** Logs. */\nvoid log(IN int a, UNUSED int b) {}\n", "a.h" => "void log(int a, int b);\n" }

    assert_equal ["a.c:1: log is declared at a.h:1, #{with_macro('IN', 'IN=')}"], problems(files)
    assert_equal ["a.c:1: log is declared at a.h:1, #{with_macro('UNUSED', 'UNUSED=')}"], problems(files.merge(predefined("IN=")))
    assert_equal ["a.c:1: log -> a.h:1"], moves(files.merge(predefined("IN=", "UNUSED=")))
  end

  def test_a_macro_that_both_files_have_can_be_the_reason
    files = { "a.c" => "/** Pays. */\nEXPORT(int)\npay(int a) { return a; }\n", "a.h" => "EXPORT(int) pay(int a);\n" }

    assert_equal ["a.c:1: pay is declared at a.h:1, #{with_macro('EXPORT', 'EXPORT(x)=x')}"], problems(files)
    assert_equal ["a.c:1: pay -> a.h:1"], moves(files.merge(predefined("EXPORT(x)=x")))
  end

  def test_a_type_in_capitals_or_a_macro_in_both_is_no_reason
    [["void log(DWORD level)", "void log(unsigned long level);"], ["void log(FILE *a, int b)", "void log(void *a, int b);"], ["void log(IN int a)", "void log(IN long a);"]].each do |code, declaration|
      assert_equal ["a.c:1: log is declared at a.h:1, #{unlike('a.h')}"], problems({ "a.c" => "/** Logs. */\n#{code} {}\n", "a.h" => "#{declaration}\n" })
    end
    known = { "a.c" => "/** Logs. */\nvoid log(UNUSED int level) {}\n", "a.h" => "void log(long level);\n", **predefined("UNUSED=") }

    assert_equal ["a.c:1: log is declared at a.h:1, #{unlike('a.h')}"], problems(known)
  end

  def test_a_declaration_of_another_function_with_the_name_can_have_one_beside_it
    files = { "one/a.c" => LOG, "one/a.h" => "", "two/b.h" => "void log(char *text);\n" }

    assert_equal ["one/a.c:1: log is declared at two/b.h:1, #{unlike('one/a.h')}"], problems(files)
    assert_equal ["a.c:1: log is declared at two/b.h:1, #{unlike('one/a.h or three/a.h')}"], problems({ "a.c" => LOG, **files.slice("one/a.h", "two/b.h"), "three/a.h" => "" })
    assert_equal ["one/a.c:1: log -> one/a.h:1"], moves(files.merge("one/a.h" => "void log(int level);\n"))
  end

  def test_a_header_that_does_not_exist_is_called_a_new_one
    files = { "a.c" => "#include \"b.h\"\n#{LOG}", "b.h" => "int z;\n" }

    assert_equal ["a.c:2: log has no declaration. Declare it in a new header, a.h, or in one that this file includes."], problems(files)
    ["a.h", "b.h"].each { |header| assert_equal ["a.c:2: log -> #{header}:1"], moves(files.merge(header => "void log(int level);\n")) }
    assert_equal ["a.cpp:1: Till::pay has no declaration. Declare it in a new header, a.h, or in one that this file includes."], problems({ "a.cpp" => "/** Pays. */\nint Till::pay() { return 1; }\n", "b.h" => "" })
  end

  def test_a_macro_can_make_what_only_its_file_uses
    { "SHOP_HANDLER(erase)\n{\n}\n" => ["SHOP_HANDLER(x)", "void x(void)", "void erase(void);"], "SHOP_HANDLER(erase, 2)\n{\n}\n" => ["SHOP_HANDLER(x, y)", "void x(void)", "void erase(void);"], "SHOP_VALUE(erase, max(1, most(2, 3)), \"a, b\");\n" => ["SHOP_VALUE(x, y, z)", "int x", "extern int erase;"], "SHOP_VALUE(erase, most(1, 2), most(3, 4), 5, 6);\n" => ["SHOP_VALUE(x, y, z, aa, ab)", "int x", "extern int erase;"], "SHOP_VALUE(erase);\n" => ["SHOP_VALUE(x)", "int x", "extern int erase;"] }.each do |code, (macro, made, declaration)|
      files = { "a.c" => "/** Erases. */\n#{code}", "a.h" => "#{declaration}\n" }

      assert_equal(["#{macro}=#{made}", "#{macro}=static #{made}"], problems(files).first.scan(/"([^"]+)"/).flatten)
      assert_equal ["a.c:1: erase -> a.h:1"], moves(files.merge(predefined("#{macro}=#{made}")))
      assert_stays(files.merge("a.h" => "", **predefined("#{macro}=static #{made}")))
    end
  end

  # Code that declares nothing a comment could be on, as the grammar of C or C++ has it. Doxygen
  # puts a comment above it on the next function, and each has a `%s` where that one is.
  NAMELESS = {
    "static_assert(sizeof(int) == 4, \"four\");\n%s" => "static_assert",
    "_Static_assert(sizeof(int) == 4, \"four\");\n%s" => "_Static_assert",
    "extern \"C\" {\n%s}\n" => "extern",
    "#ifdef __cplusplus\nextern \"C\" {\n#endif\n%s#ifdef __cplusplus\n}\n#endif\n" => "extern",
    "extern \"C++\"\n{\n%s}\n" => "extern",
    "extern\"C\" {\n%s}\n" => "extern",
    "namespace a = b;\n%s" => "namespace a",
    "import till;\n%s" => "import till",
    "export import <vector>;\n%s" => "export import",
    "export  import till;\n%s" => "export import till",
    ";\n%s" => nil,
    "}\n%s" => nil,
  }.freeze

  def test_a_comment_on_code_that_takes_none_never_moves_onto_the_function_below
    NAMELESS.to_a.product(%w[c cpp]).each do |(code, name), ending|
      file = "a.#{ending}"
      above = code.start_with?("}") ? "extern \"C\" {\n" : ""
      [PAY, PAY.sub("/** Pays. */\n", "")].each do |pay|
        text = "#{above}/** Four bytes. */\n#{code % pay}"
        found = plan({ file => text, "a.h" => "int pay(int amount);\n" })
        line = text.lines.index("/** Pays. */\n")

        assert_equal (line ? ["#{file}:#{line + 1}: pay -> a.h:1"] : []), found.moves.map(&:to_s), text
        assert_equal [*name].map { |start| "#{start} is code that Doxygen documents nothing with" }, found.problems.map { |problem| problem.to_s[/(?<=: )[^.]+/] }, text
      end
    end
  end

  def test_a_comment_on_code_that_takes_none_in_a_header_is_not_on_the_declaration_below
    NAMELESS.each_key do |code|
      above = code.start_with?("}") ? "extern \"C\" {\n" : ""
      header = "#{above}/** Four bytes. */\n#{code % "int pay(int amount);\n"}"

      assert_moved({ "a.cpp" => PAY, "a.h" => header }, { "a.cpp" => PAY.lines.last, "a.h" => header.sub("int pay", "/** Pays. */\nint pay") })
    end
  end

  def test_a_comment_on_an_assertion_is_not_on_the_namespace_below
    code = "/** Four bytes. */\nstatic_assert(sizeof(int) == 4);\nnamespace shop {\n}\n"

    assert_empty plan({ "a.cpp" => code, "a.h" => "namespace shop {\n}\n" }).moves.map(&:to_s)
  end

  def test_a_comment_on_a_macro_above_code_that_takes_none_is_on_the_macro
    NAMELESS.each_key do |code|
      above = code.start_with?("}") ? "extern \"C\" {\n" : ""

      assert_equal ["pay -> a.h:1"], moves({ "a.cpp" => "#{above}/** Four. */\n#define FOUR 4\n#{code % PAY}", "a.h" => "int pay(int amount);\n" }).map { |move| move.split(": ").last }, code
    end
    header = "/** Four. */\n#define FOUR 4\nextern \"C\" {\nint pay(int amount);\n}\n"

    assert_equal ["Four."], LANGUAGE.render(Conveyance::Sources.new("a.h" => header)).values.map(&:text).reject(&:empty?)
  end

  def test_a_comment_on_a_macro_with_the_name_of_an_assertion_stays
    # C has static_assert from <assert.h>, and projects define it for compilers that lack it.
    code = "/** Asserts. */\n#define static_assert _Static_assert\n"

    assert_stays({ "a.c" => code, "a.h" => "" })
    assert_equal ["a.c:3: pay -> a.h:3"], moves({ "a.c" => "#{code}#{PAY}", "a.h" => "#{code}int pay(int amount);\n" })
  end

  def test_a_comment_above_code_that_is_off_is_on_what_is_below
    assert_equal ["a.c:1: pay -> a.h:1"], moves({ "a.c" => "/** Pays. */\n#if 0\nstatic_assert(1);\n#endif\nint pay(int amount) { return amount; }\n", "a.h" => "int pay(int amount);\n" })
  end

  def test_a_comment_above_a_macro_that_is_off_is_on_what_is_below
    assert_equal ["a.c:1: pay -> a.h:1"], moves({ "a.c" => "/** Pays. */\n#if 0\n#define FOUR 4\n#endif\nint pay(int amount) { return amount; }\n", "a.h" => "int pay(int amount);\n" })
    found = problems({ "a.c" => "/** Four. */\n#if 0\n#define FOUR 4\n#endif\nstatic_assert(1);\n", "a.h" => "" })

    assert_equal(["static_assert is code that Doxygen documents nothing with"], found.map { |text| text[/(?<=: )[^.]+/] })
  end

  def test_what_only_looks_like_code_that_takes_none_keeps_its_comment
    ["extern \"C\" int pay(int amount) { return amount; }\n", "int pay(int amount) { return amount; }\n;\n", "extern int pay(int amount)\n{ return amount; }\n"].each do |code|
      assert_equal ["a.cpp:1: pay -> a.h:1"], moves({ "a.cpp" => "/** Pays. */\n#{code}", "a.h" => "int pay(int amount);\n" }), code
    end
    # As GNU's style has the space.
    assert_equal ["a.c:1: data_import -> a.h:1"], moves({ "a.c" => "/** Imports. */\nint data_import (int a) { return a; }\n", "a.h" => "int data_import (int a);\n" })
    header = "int pay(int amount)\n/** Pays. */\n;\n"

    assert_moved({ "a.c" => PAY, "a.h" => header }, { "a.c" => PAY.lines.last, "a.h" => header })
  end

  # A function as C had them before 1989, with a comment on each parameter in turn.
  OLD = [
    "/** A. */\nint a;\nchar *b;\n",
    "int a;\n/** B. */\nchar *b;\n",
    "int a; /**< A. */\nchar *b;\n",
    "int a;\nchar *b; ///< B.\n",
    "register int a;\n\n/** B. */\nstruct till *b;\n",
  ].freeze

  def test_a_comment_on_an_old_parameter_never_moves_onto_the_function
    header = "int add();\nint pay(int amount);\n"
    OLD.product(["", "/** Adds. */\n"]).each do |types, own|
      code = "#{own}int add(a, b)\n#{types}{ return a; }\n"
      line = code.lines.index { |text| text.match?(/ [AB]\. ?/) } + 1
      found = plan({ "a.c" => "#{code}#{PAY}", "a.h" => header })

      assert_includes found.problems.map(&:to_s), "a.c:#{line}: add has a comment on one of its parameters. Write it in the comment of the function, with \\param.", code
      refute(found.moves.any? { |move| move.to_s.start_with?("a.c:#{line}:") }, code)
      assert_equal "a.c:#{code.lines.size + 1}: pay -> a.h:2", found.moves.last.to_s
    end
  end

  def test_a_comment_on_an_old_parameter_of_a_static_function_stays
    OLD.each { |types| assert_stays({ "a.c" => "static int add(a, b)\n#{types}{ return a; }\n", "a.h" => "" }) }
  end

  def test_a_comment_in_front_of_the_body_of_an_old_function_is_on_the_function
    ["int add(a, b)\nint a;\nint b;\n/** Adds. */\n{ return a; }\n", "/** Adds. */\nint add(a, b)\nint a;\nint b;\n{ return a; }\n"].each do |code|
      assert_equal(["add -> a.h:1"], moves({ "a.c" => code, "a.h" => "int add(int a, int b);\n" }).map { |move| move.split(": ").last })
    end
  end

  def test_a_comment_below_a_macro_with_the_same_name_in_it_is_not_on_a_parameter
    ["LIST(till)\n/** Pays. */\nint till;\n", "LIST(till)\nint till;\n/** Pays. */\nint till2;\n"].each do |code|
      name = code[/till\d?(?=;\n\z)/]

      assert_equal(["#{name} -> a.h:1"], moves({ "a.c" => code, "a.h" => "extern int #{name};\n" }).map { |move| move.split(": ").last })
    end
  end

  def test_a_header_under_leave_with_an_open_brace_stops_nothing
    Dir.mktmpdir(nil, DoxygenProject::FOLDER) do |root|
      { ".config/conveyance/config.kdl" => "leave \"log.h\"\nmove { doxygen }\n", "log.h" => "BLOCK {\n/** Logs. */\nvoid log(void);\n", "a.c" => "/** Pays. */\nint pay(int a) { return a; }\n", "a.h" => "/** Pays. */\nint pay(int a);\n" }.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(root, path)))
        File.write(File.join(root, path), text)
      end
      output, = Open3.capture2e(RbConfig.ruby, "-Ilib", "exe/conveyance", "-C", root, "check", "doxygen")

      refute_match(/log\.h/, output)
      # The line above also holds for a run that crashes.
      assert_match(/a\.c:1: pay -> /, output)
    end
  end

  def test_a_comment_whose_header_under_leave_has_an_open_brace_stays
    Dir.mktmpdir(nil, DoxygenProject::FOLDER) do |root|
      FileUtils.mkdir_p(%w[include src].map { |folder| File.join(root, folder) })
      File.write(File.join(root, "include/log.h"), "BLOCK {\n/** Logs. */\nvoid log(void);\n")
      File.write(File.join(root, "src/log.c"), "/** Logs. */\nvoid log(void) {}\n")
      found = Conveyance::LanguageFiles.in(Conveyance::Project.new(root, leave: ["include"]), LANGUAGE).plan(Conveyance::WholeProject.new)

      assert_empty found.moves.map(&:to_s) + found.problems.map(&:to_s)
    end
  end

  def test_a_method_that_is_overridden_keeps_its_comment
    base = { "tool.h" => "class Tool {\npublic:\n  virtual void pressed(int a);\n};\n", "tool.cpp" => "/** Handles a press. */\nvoid Tool::pressed(int a) {}\n" }

    %w[Ann Zed].each do |name|
      override = { "#{name}.h" => "class #{name} : public Tool {\npublic:\n  void pressed(int a) override;\n};\n", "#{name}.cpp" => "void #{name}::pressed(int a) {}\n" }

      assert_equal ["tool.cpp:1: Tool::pressed -> tool.h:3"], moves(base.merge(override)), name
      # One source file can define both, and the class can be in it too.
      assert_equal ["tool.cpp:1: Tool::pressed -> tool.h:3"], moves(override.slice("#{name}.h").merge(base, "tool.cpp" => base["tool.cpp"] + override["#{name}.cpp"])), name
      assert_equal ["tool.cpp:1: Tool::pressed -> tool.h:3"], moves(base.merge("tool.cpp" => base["tool.cpp"] + override.values.join)), name
    end
  end

  # A class whose names others take over with `using`, and what defines each.
  LENT = "class Till {\npublic:\n  void pay(int amount);\n  static int most;\n  Till &operator=(int amount);\n};\n"
  LENT_CODE = { "void Till::pay(int amount) {}" => 3, "int Till::most = 1;" => 4, "Till &Till::operator=(int amount) { return *this; }" => 5 }.freeze

  def test_what_a_using_takes_over_keeps_its_comment
    LENT_CODE.to_a.product(%w[Ann Zed]).each do |(code, line), name|
      name_there = code[/Till::([^ (]+)/, 1]
      taken = "class #{name} : public Till {\npublic:\n  using Till::#{name_there};\n};\n"
      moved = ["Till::#{name_there} -> till.h:#{line}"]
      commented = "/** Theirs. */\n#{code}\n"

      [{ "till.cpp" => commented, "till.h" => LENT + taken }, { "till.cpp" => commented, "till.h" => LENT, "a.h" => taken }, { "till.cpp" => taken + commented, "till.h" => LENT }].each do |files|
        assert_equal(moved, moves(files).map { |move| move.split(": ").last }, files.to_s)
      end
    end
  end

  def test_what_a_using_takes_over_from_a_namespace_keeps_its_comment
    header = "namespace bank {\nint pay(int amount);\n}\n"
    code = "/** Pays. */\nint bank::pay(int amount) { return amount; }\n"

    assert_equal ["till.cpp:1: bank::pay -> till.h:2"], moves({ "till.cpp" => code, "till.h" => "#{header}namespace shop {\nusing bank::pay;\n}\nusing bank::pay;\n" })
    assert_equal ["till.cpp:2: bank::pay -> till.h:2"], moves({ "till.cpp" => "using bank::pay;\n#{code}", "till.h" => header })
  end

  def test_an_attribute_that_says_using_leaves_the_comment_to_move
    files = { "till.cpp" => "/** Pays. */\nvoid pay(int amount) {}\n", "till.h" => "[[using gnu: hot]] void pay(int amount);\n" }

    assert_equal ["till.cpp:1: pay -> till.h:1"], moves(files)
  end

  def test_a_comment_on_a_using_in_a_source_file_stays
    assert_stays({ "till.cpp" => "/** Theirs. */\nusing bank::pay;\n", "till.h" => "namespace bank {\nint pay(int amount);\n}\n" })
    assert_stays({ "till.cpp" => "class Shop : public Till {\n  /** Theirs. */\n  using Till::pay;\n};\n", "till.h" => LENT })
  end

  def test_a_comment_on_a_type_that_a_using_defines_counts_as_one
    assert_equal ["Cents."], LANGUAGE.render(Conveyance::Sources.new("a.h" => "/** Cents. */\nusing cents = int;\n")).values.map(&:text).reject(&:empty?)
  end

  def test_the_message_about_a_parameter_has_the_class_of_the_function
    files = { "till.cpp" => "void Till::pay(int amount /**< How much. */) {}\n", "till.h" => "#{LENT}class Zed : public Till {\npublic:\n  using Till::pay;\n};\n" }

    assert_equal ["till.cpp:1: Till::pay has a comment on one of its parameters. Write it in the comment of the function, with \\param."], problems(files)
  end

  def test_a_special_version_of_a_template_leaves_the_comments_of_the_template_alone
    # Doxygen has the other methods of the template on the page of the special version too.
    header = "template <class T> class Drawer {\npublic:\n  void open(T a);\n  void close(T a);\n};\n"
    code = "/** Closes. */\ntemplate <class T> void Drawer<T>::close(T a) {}\n"

    ["template <> class Drawer<int> {\n  void open(int a);\n};\n", "template <class T> class Drawer<T *> {\n  void open(T *a);\n};\n"].each do |special|
      assert_equal ["drawer.cpp:1: Drawer::close -> drawer.h:4"], moves({ "drawer.cpp" => code, "drawer.h" => header + special })
      assert_equal ["drawer.cpp:4: Drawer::close -> drawer.h:4"], moves({ "drawer.cpp" => special + code, "drawer.h" => header })
    end
  end
end
