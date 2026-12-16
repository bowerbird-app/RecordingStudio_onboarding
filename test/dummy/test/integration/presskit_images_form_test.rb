# frozen_string_literal: true

require "test_helper"

class PresskitImagesFormTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(
      email: "presskit-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    @workspace = create_owned_workspace(@user, "Press kit workspace")
    accept_live_terms_for_tests!(@user)
    sign_in @user
  end

  test "add images is one form button and a saved title advances" do
    page = create_page_under(@workspace, title: "Getting Started")
    page_recording = RecordingStudio::Recording.find_by!(recordable: page)
    run = RecordingStudioOnboarding.start(:first_presskit, actor: @user, subject: page)
    RecordingStudioOnboarding.advance(run, from: "introduction", actor: @user)
    run.reload
    assert_equal "add_images", run.current_step_key

    get recording_studio_onboarding.run_path(run)
    assert_response :success
    assert_select "[data-testid='card-add-images']"
    assert_select "[data-testid='host-submit'] button[type='submit']", text: "Save and continue", count: 1
    assert_select "[data-testid='control-advance']", count: 0
    assert_select "button", text: "Continue", count: 0

    post "/onboarding_forms/presskit_images", params: {
      run_id: run.id,
      from: "add_images",
      page: { title: " " }
    }
    assert_redirected_to recording_studio_onboarding.run_path(run)
    follow_redirect!
    assert_equal "add_images", run.reload.current_step_key
    assert_select "[data-testid='card-add-images']"
    assert_match(/Title can.?t be blank|Couldn.?t save/i, response.body)
    assert_equal "Getting Started", page.reload.title

    post "/onboarding_forms/presskit_images", params: {
      run_id: run.id,
      from: "add_images",
      page: { title: "Cover shots" }
    }
    assert_redirected_to recording_studio_onboarding.run_path(run)
    follow_redirect!
    assert_response :success
    assert_equal "Cover shots", page_recording.reload.recordable.title
    assert_equal "Getting Started", page.reload.title
    assert_equal "publish", run.reload.current_step_key
    assert_select "[data-testid='card-publish']"
  end

  test "complete_when advances add images on render when the title includes ready" do
    page = create_page_under(@workspace, title: "Photos ready")
    run = RecordingStudioOnboarding.start(:first_presskit, actor: @user, subject: page)
    RecordingStudioOnboarding.advance(run, from: "introduction", actor: @user)
    assert_equal "add_images", run.reload.current_step_key

    get recording_studio_onboarding.run_path(run)
    assert_response :success
    assert_equal "publish", run.reload.current_step_key
    assert_select "[data-testid='card-publish']"
    assert_select "[data-testid='card-add-images']", count: 0
  end

  private

  def create_owned_workspace(user, name)
    workspace = Workspace.create!(name: name)
    with_actor(user) do
      recording = RecordingStudio.create_root_recording!(workspace, actor: user)
      result = RecordingStudioAccessible.bootstrap_owner_access!(recording: recording, actor: user)
      raise result.error if result.failure?
    end
    workspace
  end

  def create_page_under(workspace, title:)
    page = Page.create!(title: title)
    with_actor(@user) do
      root = RecordingStudio.root_recording_for(workspace)
      RecordingStudio.record!(
        action: "created",
        recordable: page,
        root_recording: root,
        parent_recording: root,
        actor: @user
      )
    end
    page
  end
end
