module TransitionButtons
  # Single source of truth shared by the view helper and the controller, so the
  # buttons a user sees and the transitions the endpoint accepts can never drift
  # apart. The view renders `permitted_events`; the controller re-derives the
  # same set server-side before firing (the buttons are a hint, never the
  # security boundary).
  class EventResolver
    attr_reader :machine

    def initialize(record:, user:, machine: nil, adapter: nil, authorizer: nil)
      @record = record
      @user = user
      @machine = (machine || TransitionButtons.config.default_machine).to_sym
      @adapter = adapter || TransitionButtons.config.state_machine_adapter
      @authorizer = authorizer || TransitionButtons.config.authorizer
    end

    # Events the state machine allows from the current state (guards applied).
    def domain_events
      @domain_events ||= Array(@adapter.available_events(@record, machine: @machine)).map(&:to_sym)
    end

    def domain_event?(event)
      domain_events.include?(event.to_sym)
    end

    # The intersection the UI cares about: legal AND authorized for this user.
    def permitted_events
      domain_events.select { |event| authorized?(event) }
    end

    def permitted?(event)
      domain_event?(event) && authorized?(event)
    end

    def current_state
      @adapter.current_state(@record, machine: @machine)
    end

    # Fires the event. Returns the adapter's truthy/falsey result. Does NOT
    # enforce authorization itself — callers (the controller) must check
    # `permitted?` first; this keeps the security decision explicit at the
    # boundary rather than buried in a side effect.
    def fire(event)
      @adapter.fire(@record, event.to_sym, machine: @machine)
    end

    private

    def authorized?(event)
      @authorizer.permitted?(user: @user, record: @record, event: event.to_sym, machine: @machine)
    end
  end
end
