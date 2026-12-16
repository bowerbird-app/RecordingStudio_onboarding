# frozen_string_literal: true

require "test_helper"

class PageFrameComponentTest < ViewComponent::TestCase
  test "default width is the admin frame" do
    render_inline(RecordingStudioOnboarding::PageFrameComponent.new) { "Admin" }

    html = rendered_content
    assert_includes html, 'data-testid="onboarding-page-frame"'
    assert_includes html, "max-width: 48rem"
    assert_includes html, "Admin"
    refute_includes html, "max-width: 32rem"
  end

  test "width option narrows the frame" do
    render_inline(RecordingStudioOnboarding::PageFrameComponent.new(width: "32rem")) { "Step" }

    html = rendered_content
    assert_includes html, 'data-testid="onboarding-page-frame"'
    assert_includes html, "max-width: 32rem"
    assert_includes html, "Step"
    refute_includes html, "max-width: 48rem"
  end

  test "width rejects a value that is not a rem length" do
    assert_raises(ArgumentError) do
      RecordingStudioOnboarding::PageFrameComponent.new(width: "32rem; color: red")
    end
  end
end
