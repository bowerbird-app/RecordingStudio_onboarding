# frozen_string_literal: true

require "test_helper"

class CompletionRateWidgetTest < ActiveSupport::TestCase
  test "completion rate widget metadata labels the number as a percent" do
    resolved = RecordingStudioOnboarding::Admin::CompletionRateWidget.resolve(
      RecordingStudioAdmin::Context.new
    )

    assert_equal "%", resolved.metadata[:unit_label]
  end
end
