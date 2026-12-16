# frozen_string_literal: true

module RecordingStudioOnboarding
  class PageFrameComponent < ViewComponent::Base
    DEFAULT_WIDTH = "48rem"
    STEP_WIDTH = "32rem"

    def initialize(width: DEFAULT_WIDTH)
      super()
      raise ArgumentError, "width must be a rem length" unless rem_length?(width)

      @width = width
    end

    def call
      content_tag(:div, content, style: container_style, data: { testid: "onboarding-page-frame" })
    end

    private

    def rem_length?(width)
      width.is_a?(String) && width.match?(/\A\d+(?:\.\d+)?rem\z/)
    end

    def container_style
      "margin-inline: auto; width: 100%; max-width: #{@width}; padding: var(--space-6) var(--space-4);"
    end
  end
end
