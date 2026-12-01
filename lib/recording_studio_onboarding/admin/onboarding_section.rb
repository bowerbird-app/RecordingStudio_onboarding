# frozen_string_literal: true

module RecordingStudioOnboarding
  module Admin
    class OnboardingSection < RecordingStudioAdmin::Section
      key "onboarding"
      title { I18n.t("recording_studio.onboarding.admin.section.title") }
      subtitle { I18n.t("recording_studio.onboarding.admin.section.subtitle") }
      blast_radius :site

      widget "onboarding.open_runs"
      widget "onboarding.completion_rate"
      widget "onboarding.failed_provisions"

      link :flows,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.flows") },
           url: ->(context) { context.admin_screen_path("onboarding_flows") }
      link :previews,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.previews") },
           url: ->(context) { context.admin_screen_path("onboarding_previews") }
      link :runs,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.runs") },
           url: ->(context) { context.admin_screen_path("onboarding_runs") }
      link :funnel,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.funnel") },
           url: ->(context) { context.admin_screen_path("onboarding_funnel") }
      link :provisioning,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.provisioning") },
           url: ->(context) { context.admin_screen_path("onboarding_provisioning") }
      link :checklists,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.checklists") },
           url: ->(context) { context.admin_screen_path("onboarding_checklists") }
      link :setup_lookup,
           text: ->(_context) { I18n.t("recording_studio.onboarding.admin.section.setup_lookup") },
           url: ->(_context) { RecordingStudioOnboarding::Admin::Paths.admin_setup_lookup_path }
    end
  end
end
