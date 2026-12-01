# frozen_string_literal: true

module RecordingStudioOnboarding
  module Admin
    class RunsResource < RecordingStudioAdmin::Resource
      key "onboarding_runs"
      section "onboarding"
      title { I18n.t("recording_studio.onboarding.admin.resources.runs.title") }
      blast_radius :site

      action :reset,
             text: -> { I18n.t("recording_studio.onboarding.admin.resources.runs.reset") },
             method: :post,
             required_role: :admin,
             url: ->(row, _ctx) { RecordingStudioOnboarding::Admin::Paths.admin_reset_run_path(row) }
      action :restart,
             text: -> { I18n.t("recording_studio.onboarding.admin.resources.runs.restart") },
             method: :post,
             required_role: :admin,
             url: ->(row, _ctx) { RecordingStudioOnboarding::Admin::Paths.admin_restart_run_path(row) }
    end
  end
end
