module TransitionButtons
  # Adds a `transitionable` helper to the routes DSL:
  #
  #   resources :posts do
  #     transitionable          # => POST /posts/:id/transition  (transition_post)
  #   end
  #
  # Equivalent to writing `member { post :transition }`, but named so intent is
  # obvious and so the route name stays consistent with what the view helper's
  # `polymorphic_path([:transition, record])` expects.
  module Routing
    def transitionable
      member { post :transition }
    end
  end
end
