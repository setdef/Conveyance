# frozen_string_literal: true

require_relative "move_check"

# Moves the comments of a C and C++ project with MoveCheck. The app's PATH needs
# a Doxygen.
class DoxygenCheck
  # Each file as it is before the move and after it.
  PROJECT = {
    "Doxyfile" => ["PROJECT_NAME = till\n", "PROJECT_NAME = till\n"],
    "include/till.h" => [<<~BEFORE, <<~AFTER],
      int till_refund(int cents);
    BEFORE
      /** Pays a customer back, in cents. */
      int till_refund(int cents);
    AFTER
    "src/till.c" => [<<~BEFORE, <<~AFTER],
      #include "till.h"

      /** Pays a customer back, in cents. */
      int till_refund(int cents) { return cents; }
    BEFORE
      #include "till.h"

      int till_refund(int cents) { return cents; }
    AFTER
    "include/drawer.hpp" => [<<~BEFORE, <<~AFTER],
      namespace shop {
      class Drawer {
      public:
          void unlock();
      };
      }
    BEFORE
      namespace shop {
      class Drawer {
      public:
          /// Unlocks the drawer,
          /// and counts what is in it.
          void unlock();
      };
      }
    AFTER
    "src/drawer.cpp" => [<<~BEFORE, <<~AFTER],
      #include "drawer.hpp"

      namespace shop {
      /// Unlocks the drawer,
      /// and counts what is in it.
      void Drawer::unlock() {}
      }
    BEFORE
      #include "drawer.hpp"

      namespace shop {
      void Drawer::unlock() {}
      }
    AFTER
  }.freeze

  # +app+ is an AppCheck::Run.
  def initialize(app:)
    @app = app
  end

  def call = MoveCheck.new(app: @app, kind: "doxygen", project: PROJECT).call
end
