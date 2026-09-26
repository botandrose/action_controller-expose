# frozen_string_literal: true

require "action_controller/expose/version"
require "action_controller"

module ActionController
  module Expose
    # Declares helper-accessible reader methods on the controller.
    #
    #   expose :foo, :bar           # attr_reader + helper_method (controller assigns @foo / @bar)
    #   expose def foo = ...        # helper_method only; keeps the method as written
    #   expose :foo, -> { ... }     # memoized: first call runs the lambda, later calls return the cached result
    #   expose(:foo) { ... }        # same, with a block
    #
    # The memoizing form uses instance_variable_defined? so nil/false cache.
    def expose(*names, &block)
      if block
        define_exposed(names.first, &block)
      elsif names.length == 2 && names.last.respond_to?(:call)
        define_exposed(names.first, &names.last)
      else
        names.each do |name|
          attr_reader name unless method_defined?(name, false) || private_method_defined?(name, false)
          helper_method name
        end
      end
    end

    private

    def define_exposed(name, &block)
      ivar = "@#{name}"
      define_method(name) do
        return instance_variable_get(ivar) if instance_variable_defined?(ivar)
        instance_variable_set(ivar, instance_exec(&block))
      end
      helper_method name
    end
  end
end

ActionController::Base.extend ActionController::Expose
