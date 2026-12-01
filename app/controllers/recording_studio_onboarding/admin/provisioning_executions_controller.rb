# frozen_string_literal: true

module RecordingStudioOnboarding
  module Admin
    class ProvisioningExecutionsController < BaseController
      before_action :set_execution

      def show; end

      def retry
        return unless authorize_resource_action!("onboarding_provisioning", :retry, @execution)
        return redirect_not_failed unless @execution.failed?

        perform_retry!
        @execution.reload
        redirect_to admin_provisioning_execution_path(@execution),
                    notice: t("recording_studio.onboarding.admin.flashes.provisioning_retried")
      rescue StandardError => e
        redirect_to admin_provisioning_execution_path(@execution), alert: e.message
      end

      def perform_retry!
        perform_recording_studio_admin_action!(
          "onboarding_provisioning",
          :retry,
          @execution,
          audit_action: :retry
        ) { execute_retry }
      end

      def execute_retry
        RecordingStudioOnboarding.provision(
          @execution.provisioner,
          actor: @execution.actor,
          subject: @execution.subject,
          idempotency_key: @execution.idempotency_key
        )
      end

      private

      def redirect_not_failed
        redirect_to(
          admin_provisioning_execution_path(@execution),
          alert: t("recording_studio.onboarding.admin.flashes.retry_only_failed")
        )
      end

      def set_execution
        @execution = ProvisioningExecution.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        head :not_found
      end
    end
  end
end
