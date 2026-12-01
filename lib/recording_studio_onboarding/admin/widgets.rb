# frozen_string_literal: true

module RecordingStudioOnboarding
  module Admin
    OpenRunsWidget = RecordingStudioAdmin::Widget.new("onboarding.open_runs") do
      type :number
      title { I18n.t("recording_studio.onboarding.admin.widgets.open_runs.title") }
      info { I18n.t("recording_studio.onboarding.admin.widgets.open_runs.info") }
      value { FlowRun.open_runs.count }
      hide_change
      hide_period
      blast_radius :site
      link_to { |context| context.admin_screen_path("onboarding_runs") }
    end

    CompletionRateWidget = RecordingStudioAdmin::Widget.new("onboarding.completion_rate") do
      type :number
      title { I18n.t("recording_studio.onboarding.admin.widgets.completion_rate.title") }
      info { I18n.t("recording_studio.onboarding.admin.widgets.completion_rate.info") }
      value do
        total = FlowRun.count
        next 0 if total.zero?

        ((FlowRun.where(status: "completed").count.to_f / total) * 100).round(1)
      end
      metadata do
        { unit_label: I18n.t("recording_studio.onboarding.admin.widgets.completion_rate.unit_label") }
      end
      hide_change
      hide_period
      blast_radius :site
      link_to { |context| context.admin_screen_path("onboarding_funnel") }
    end

    FailedProvisionsWidget = RecordingStudioAdmin::Widget.new("onboarding.failed_provisions") do
      type :number
      title { I18n.t("recording_studio.onboarding.admin.widgets.failed_provisions.title") }
      info { I18n.t("recording_studio.onboarding.admin.widgets.failed_provisions.info") }
      value { ProvisioningExecution.failed.count }
      hide_change
      hide_period
      blast_radius :site
      link_to { |context| context.admin_screen_path("onboarding_provisioning") }
    end
  end
end
