require "transition_buttons/state_machine_adapters/state_machines"
require "transition_buttons/authorizers/action_policy"

module TransitionButtons
  class Configuration
    # Object responding to #available_events, #current_state, #fire, #event_label.
    attr_accessor :state_machine_adapter

    # Object responding to #permitted?(user:, record:, event:, machine:).
    attr_accessor :authorizer

    # Machine to target when a helper/endpoint does not specify one.
    attr_accessor :default_machine

    def initialize
      @state_machine_adapter = StateMachineAdapters::StateMachines.new
      @authorizer = Authorizers::ActionPolicy.new
      @default_machine = :state
    end
  end
end
