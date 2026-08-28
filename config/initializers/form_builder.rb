Rails.application.config.to_prepare do
  Rails.application.config.action_view.default_form_builder = RubyUiFormBuilder
end
