# frozen_string_literal: true

module RecordingStudioOnboarding
  module Admin
    class ChecklistsScreen < RecordingStudioAdmin::Screen
      key "onboarding_checklists"
      title { I18n.t("recording_studio.onboarding.admin.screens.checklists.title") }
      subtitle { I18n.t("recording_studio.onboarding.admin.screens.checklists.subtitle") }
      blast_radius :site

      query { |_context| RecordingStudioOnboarding::Admin.checklist_rows }

      summary do
        label { I18n.t("recording_studio.onboarding.admin.screens.checklists.summary") }
        hide_change
        hide_period
      end

      table do
        column :checklist_key, title: "Checklist"
        column :scope
        column :item_key, title: "Item"
        column :next_step, title: "Next step"
        paginate per_page: 50
      end
    end
  end
end
