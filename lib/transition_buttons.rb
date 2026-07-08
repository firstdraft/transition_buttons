require "transition_buttons/version"
require "transition_buttons/configuration"
require "transition_buttons/event_resolver"
require "transition_buttons/view_helper"
require "transition_buttons/controller"
require "transition_buttons/routing"
require "transition_buttons/railtie" if defined?(Rails::Railtie)

# Authorization-aware state machine transition buttons for Rails.
#
# Renders one button per event the current user may perform on a record (the
# intersection of "legal from the current state" and "authorized for this
# user"), each POSTing to a member `transition` route that re-checks both
# server-side before firing.
module TransitionButtons
  class Error < StandardError; end

  class << self
    def config
      @config ||= Configuration.new
    end

    def configure
      yield config
    end

    # Test/reset hook.
    def reset_config!
      @config = Configuration.new
    end
  end
end
