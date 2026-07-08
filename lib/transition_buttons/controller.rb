module TransitionButtons
  # Mixed into a host controller to add a `transition` action:
  #
  #   class PostsController < ApplicationController
  #     include TransitionButtons::Transitionable
  #   end
  #
  # Paired with the `transitionable` route helper:
  #
  #   resources :posts do
  #     transitionable
  #   end
  #
  # This action is the real security boundary. The view's buttons are only a
  # hint; here we independently re-resolve which events are legal-and-authorized
  # for the current user before firing, and refuse anything else.
  module Transitionable
    extend ActiveSupport::Concern

    def transition
      record = transition_buttons_record
      machine = (params[:machine].presence || TransitionButtons.config.default_machine).to_sym
      event = params.require(:event).to_sym

      # Record who triggered the transition for the audit trail, if supported.
      record.current_actor = current_user if record.respond_to?(:current_actor=)

      resolver = EventResolver.new(record: record, user: current_user, machine: machine)

      if !resolver.domain_event?(event)
        transition_buttons_render_unavailable(record, event, machine)
      elsif !resolver.permitted?(event)
        transition_buttons_render_forbidden(record, event, machine)
      elsif resolver.fire(event)
        transition_buttons_render_success(record, event, machine)
      else
        # Legal and authorized, but the machine still refused (e.g. a guard that
        # flipped between resolution and firing). Surface it rather than hide it.
        transition_buttons_render_unavailable(record, event, machine)
      end
    end

    private

    # --- Overridable hooks --------------------------------------------------

    # Defaults to inferring the model from the controller name and finding by
    # :id (PostsController -> Post.find(params[:id])). Override for anything
    # non-conventional (scoping to current_user, nested resources, etc.).
    def transition_buttons_record
      controller_name.classify.constantize.find(params[:id])
    end

    def transition_buttons_render_success(record, event, _machine)
      respond_to do |format|
        format.html { redirect_back fallback_location: url_for(record), notice: "#{event.to_s.humanize} succeeded." }
        format.json { render json: record }
      end
    end

    def transition_buttons_render_forbidden(record, event, _machine)
      respond_to do |format|
        format.html { redirect_back fallback_location: url_for(record), alert: "You are not allowed to #{event}." }
        format.json { head :forbidden }
      end
    end

    def transition_buttons_render_unavailable(record, event, _machine)
      respond_to do |format|
        format.html { redirect_back fallback_location: url_for(record), alert: "#{event.to_s.humanize} is not available right now." }
        format.json { head :unprocessable_entity }
      end
    end
  end
end
