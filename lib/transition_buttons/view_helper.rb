module TransitionButtons
  module ViewHelper
    # Renders one button per event the current user may perform on `record`
    # right now, each POSTing to the record's member `transition` route.
    #
    #   <%= transition_buttons_for(@post) %>
    #   <%= transition_buttons_for(@post, machine: :review_state) %>
    #   <%= transition_buttons_for(@post, user: some_user, class: "btn") %>
    #
    # `user:` defaults to `current_user` when the view exposes it. Remaining
    # keyword options are forwarded to each `button_to` as HTML options.
    def transition_buttons_for(record, machine: nil, user: nil, **html_options)
      resolver = transition_buttons_resolver(record, machine: machine, user: user)
      adapter = TransitionButtons.config.state_machine_adapter
      path = transition_buttons_path(record)

      buttons = resolver.permitted_events.map do |event|
        button_to(
          adapter.event_label(record, event, machine: resolver.machine),
          path,
          method: :post,
          params: {event: event, machine: resolver.machine},
          **html_options
        )
      end

      safe_join(buttons)
    end

    # The raw permitted-event list, for callers who want to render their own UI.
    #
    #   <% available_events(@post).each do |event| %> ... <% end %>
    def available_events(record, machine: nil, user: nil)
      transition_buttons_resolver(record, machine: machine, user: user).permitted_events
    end

    private

    def transition_buttons_resolver(record, machine:, user:)
      EventResolver.new(
        record: record,
        user: user || transition_buttons_current_user,
        machine: machine
      )
    end

    def transition_buttons_current_user
      return current_user if respond_to?(:current_user, true)

      nil
    end

    # Resolves the record's member `transition` route, e.g. /posts/42/transition.
    # Relies on the `transitionable` routing helper (a member POST :transition).
    def transition_buttons_path(record)
      polymorphic_path([:transition, record])
    end
  end
end
