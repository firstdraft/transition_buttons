module TransitionButtons
  module Authorizers
    # Authorizer backed by ActionPolicy.
    #
    # Convention: a transition event maps to the policy rule of the same name
    # with a `?` suffix (event `:publish` -> rule `publish?`). When the policy
    # defines no such rule we deny by default, so adding an event without a
    # matching rule can never silently expose it.
    class ActionPolicy
      def permitted?(user:, record:, event:, machine:)
        policy = ::ActionPolicy.lookup(record).new(record, user: user)
        rule = :"#{event}?"
        return false unless policy.respond_to?(rule)

        policy.apply(rule)
      end
    end
  end
end
