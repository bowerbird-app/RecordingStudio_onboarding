# frozen_string_literal: true

module Dummy
  module Onboarding
    # Form card. The host saves the page title, then advances.
    class AddImagesComponent < ViewComponent::Base
      include HostSubmit

      def initialize(run:, step:)
        @run = run
        @step = step
      end

      def call
        content_tag(:div, class: "flex w-full flex-col gap-4", data: { testid: "card-add-images" }) do
          safe_join([
            render(FlatPack::PageTitle::Component.new(
                     title: "Add images",
                     subtitle: "Give the page a title.",
                     variant: :h2
                   )),
            error_alert,
            helpers.form_with(
              url: helpers.main_app.onboarding_presskit_images_path,
              method: :post,
              class: "flex flex-col gap-4",
              data: { testid: "presskit-images-form" }
            ) do
              safe_join([
                helpers.hidden_field_tag(:run_id, @run.id),
                helpers.hidden_field_tag(:from, @step.key),
                render(FlatPack::TextInput::Component.new(
                         name: "page[title]",
                         label: "Page title",
                         value: @run.scope.try(:title),
                         error: Array(helpers.flash[:form_error]).first,
                         required: true
                       )),
                host_submit_button("Save and continue")
              ])
            end
          ])
        end
      end

      private

      def error_alert
        message = helpers.flash[:form_error]
        return unless message.present?

        render FlatPack::Alert::Component.new(
          title: "Couldn’t save",
          description: message.to_s,
          style: :danger
        )
      end
    end
  end
end
