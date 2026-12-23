# frozen_string_literal: true

module Conveyance
  class Ruby
    class Signature < ::RBS::AST::Visitor
      attr_reader :declarations

      def initialize(file, scope = Scope.new(name: ""), declarations = [])
        super()
        @file = file
        @scope = scope
        @declarations = declarations
      end

      def visit_declaration_class(node)
        name = @scope.constant(node.name)
        declare(node, [name])
        Signature.new(@file, Scope.new(name:), @declarations).visit_all(node.members)
      end

      alias visit_declaration_module visit_declaration_class

      def visit_declaration_interface(node)
        # An interface has no implementation for a comment to come from.
      end

      def visit_declaration_constant(node) = declare(node, [@scope.constant(node.name)])

      def visit_member_alias(node) = declare_member(node, node.new_name)

      def visit_member_method_definition(node) = declare_member(node, node.name)

      def visit_member_attr_reader(node) = declare_member(node, node.name)

      def visit_member_attr_accessor(node) = declare_member(node, node.name, "#{node.name}=")

      alias visit_member_attr_writer visit_member_attr_accessor

      private def declare_member(node, *names) = declare(node, names.flat_map { |name| @scope.members(node.kind, name) })

      private def declare(node, names)
        found = SignatureNode.new(node)
        @declarations << Declaration.new(place: found.place(@file), names:, margin: found.margin, comment: found.comment)
      end
    end
  end
end
