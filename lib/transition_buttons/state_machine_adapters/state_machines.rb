module TransitionButtons
  module StateMachineAdapters
    # Adapter for the `state_machines` gem.
    #
    # state_machines prefixes its generated helpers with the machine's attribute
    # name, so a machine declared as `state_machine :review_state` exposes
    # `review_state_events`, `fire_review_state_event`, `review_state_name`, and
    # `Klass.human_review_state_event_name`. We build those names from `machine`.
    class StateMachines
      # Events permitted by the machine's guards from the current state.
      # `state_machines` evaluates if/unless guards here by default, so this is
      # the domain-legal set, before authorization.
      def available_events(record, machine:)
        record.public_send("#{machine}_events")
      end

      def current_state(record, machine:)
        record.public_send("#{machine}_name")
      end

      # Returns true/false (state_machines does not raise when an event is
      # disallowed), letting the caller translate a false into an HTTP 422.
      def fire(record, event, machine:)
        record.public_send("fire_#{machine}_event", event)
      end

      def event_label(record, event, machine:)
        humanizer = "human_#{machine}_event_name"
        klass = record.class
        if klass.respond_to?(humanizer)
          klass.public_send(humanizer, event)
        else
          event.to_s.humanize
        end
      end
    end
  end
end
