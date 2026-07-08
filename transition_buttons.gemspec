require_relative "lib/transition_buttons/version"

Gem::Specification.new do |spec|
  spec.name = "transition_buttons"
  spec.version = TransitionButtons::VERSION
  spec.authors = ["First Draft"]
  spec.email = ["raghu@firstdraft.com"]

  spec.summary = "Authorization-aware state machine transition buttons for Rails"
  spec.description = "Render one button per event the current user may perform on a " \
    "record, each POSTing to a member transition route that re-authorizes server-side. " \
    "Pluggable state machine and authorization backends; ships with state_machines and ActionPolicy."
  spec.homepage = "https://github.com/firstdraft/transition_buttons"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir["lib/**/*.rb", "README.md", "LICENSE.txt", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "railties", ">= 7.0"
  spec.add_dependency "actionview", ">= 7.0"

  # Default backends. Swappable via TransitionButtons.configure, but depended on
  # for the out-of-the-box experience.
  spec.add_dependency "state_machines", ">= 0.6"
  spec.add_dependency "action_policy", ">= 0.6"
end
