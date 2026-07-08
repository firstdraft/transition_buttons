require "rails/railtie"

module TransitionButtons
  class Railtie < Rails::Railtie
    initializer "transition_buttons.view_helper" do
      ActiveSupport.on_load(:action_view) do
        include TransitionButtons::ViewHelper
      end
    end

    initializer "transition_buttons.routing" do
      ActionDispatch::Routing::Mapper.include(TransitionButtons::Routing)
    end
  end
end
