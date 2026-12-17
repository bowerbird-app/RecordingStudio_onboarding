# frozen_string_literal: true

require "test_helper"

class RecordingStudioOnboardingTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.13.3", ::RecordingStudioOnboarding::VERSION
  end

  def test_async_provisioning_api_is_public
    assert_respond_to RecordingStudioOnboarding, :complete_provisioning!
    assert_respond_to RecordingStudioOnboarding, :fail_provisioning!
    refute RecordingStudioOnboarding.configuration.provision_async?
  end

  def test_lockfiles_pin_patched_omniauth
    root = File.expand_path("..", __dir__)
    [
      "Gemfile.lock",
      "test/dummy/Gemfile.lock",
      "gemfiles/without_terms.gemfile.lock"
    ].each do |relative_path|
      lockfile = File.read(File.join(root, relative_path))

      assert_includes lockfile, "omniauth (2.2.0)", relative_path
      refute_includes lockfile, "omniauth (2.1.4)", relative_path
    end
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioOnboarding::Engine
  end

  def test_gemspec_pins_recording_studio_6_1
    gemspec = File.read(File.expand_path("../recording_studio_onboarding.gemspec", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_user", ">= 0.30.0", "< 1.0"'
    assert_includes gemspec, 'spec.add_dependency "rails", ">= 8.1.0", "< 9.0"'
    assert_includes gemspec, 'spec.add_dependency "view_component", ">= 4.14.0", "< 5"'
    refute_includes gemspec, '"~> 4.2"'
  end

  def test_gemspec_excludes_cursor_config
    spec = Gem::Specification.load(File.expand_path("../recording_studio_onboarding.gemspec", __dir__))
    cursor_files = spec.files.select { |path| path == ".cursor" || path.split("/").include?(".cursor") }

    assert_empty cursor_files, "gemspec must not package .cursor/ (got #{cursor_files.inspect})"
  end

  def test_cursor_environment_is_repo_managed_without_snapshot
    path = File.expand_path("../.cursor/environment.json", __dir__)
    json = JSON.parse(File.read(path))

    assert json["name"].present?
    assert_equal ".cursor/install.sh", json["install"]
    assert_equal ".cursor/start.sh", json["start"]
    refute json.key?("snapshot"), "snapshot pins a Personal build and skips install"
    refute json.key?("agentCanUpdateSnapshot")
  end

  def test_cursor_install_still_fetches_skills
    install_script = File.read(File.expand_path("../.cursor/install.sh", __dir__))

    assert_includes install_script, "fetch-skills.sh"
  end

  def test_dummy_gemfile_pins_verified_6x_github_tags
    gemfile_path = File.expand_path("dummy/Gemfile", __dir__)
    gemfile = File.read(gemfile_path)
    lock = File.read("#{gemfile_path}.lock")

    [
      ["recording_studio", "~> 7.8", "bowerbird-app/RecordingStudio", "v7.8.0"],
      ["recording_studio_accessible", "~> 0.58", "bowerbird-app/RecordingStudio_accessible", "v0.58.0"],
      ["recording_studio_user", "~> 0.42", "bowerbird-app/RecordingStudio_users", "v0.42.1"],
      ["recording_studio_notifications", "~> 0.21", "bowerbird-app/RecordingStudio_notifications", "v0.21.0"],
      ["recording_studio_notifications_email", "~> 0.5", "bowerbird-app/RecordingStudio_notifications_email", "v0.5.4"],
      ["recording_studio_admin", "~> 2.20", "bowerbird-app/RecordingStudio_admin", "v2.20.0"],
      ["recording_studio_api", "~> 1.21", "bowerbird-app/RecordingStudio_api", "v1.21.2", "require: false"],
      ["recording_studio_attachable", "~> 0.34", "bowerbird-app/RecordingStudio_attachable", "v0.34.0"],
      ["recording_studio_cache", "~> 0.8", "bowerbird-app/RecordingStudio_cache", "v0.8.0"],
      ["recording_studio_icons", "~> 0.5", "bowerbird-app/RecordingStudio_icons", "v0.5.0", "require: false"],
      ["recording_studio_logs", "~> 0.9", "bowerbird-app/RecordingStudio_logs", "v0.9.0"],
      ["recording_studio_metrics", "~> 0.10", "bowerbird-app/RecordingStudio_metrics", "v0.10.0"],
      ["recording_studio_moveable", "~> 6.1", "bowerbird-app/RecordingStudio_moveable", "v6.1.0", "require: false"],
      ["recording_studio_trashable", "~> 1.3", "bowerbird-app/RecordingStudio_trashable", "v1.3.0", "require: false"],
      ["recording_studio_root_switchable", "~> 0.17", "bowerbird-app/RecordingStudio_root_switchable", "v0.17.0"],
      ["recording_studio_dashboard", "~> 0.8", "bowerbird-app/RecordingStudio_dashboard", "v0.8.0"],
      ["flat_pack", "~> 0.2", "bowerbird-app/flatpack", "v0.2.0"]
    ].each do |name, requirement, repo, tag, extra|
      assert_github_pin(gemfile, name, requirement, [repo, tag], extra)
    end
    assert_includes gemfile, 'gem "puma", "8.1.2"'
    assert_includes gemfile, 'gem "msgpack", ">= 1.8.7"'
    assert_includes lock, "recording_studio_dashboard (0.8.0)"
    assert_includes lock, "puma (8.1.2)"
    assert_includes lock, "msgpack (1.8.7)"
    refute_includes lock, "puma (8.0.2)"
    refute_includes lock, "msgpack (1.8.5)"
    refute_includes lock, "msgpack (1.8.6)"
    refute_includes gemfile, "recording_studio_terms_and_conditions"
    refute_includes gemfile, "recording_studio_publishable"
    refute_includes gemfile, "widen_family_requirements"
    refute_includes lock, "recording_studio_terms_and_conditions"
    refute_includes lock, "recording_studio_publishable"
    refute File.exist?(File.expand_path("support/widen_family_requirements.rb", __dir__))
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v4.2.2"'
    refute_includes gemfile, 'tag: "v4.2.1"'
    refute_includes gemfile, 'tag: "v4.2.0"'
    refute_includes gemfile, 'tag: "v0.1.196"'
    refute_includes gemfile, 'tag: "v2.0.5"'
    refute_includes gemfile, 'tag: "v0.1.177"'
    refute_includes gemfile, 'tag: "v0.1.133"'
    refute_includes gemfile, 'tag: "0.3.1"'
  end

  def test_without_terms_gemfile_omits_terms_and_publishable
    gemfile_path = File.expand_path("../gemfiles/without_terms.gemfile", __dir__)
    lock_path = "#{gemfile_path}.lock"
    gemfile = File.read(gemfile_path)

    assert File.exist?(lock_path), "expected committed #{lock_path}"
    lock = File.read(lock_path)
    refute_includes gemfile, "recording_studio_terms_and_conditions"
    refute_includes gemfile, "recording_studio_publishable"
    refute_includes gemfile, "widen_family_requirements"
    refute_includes lock, "recording_studio_terms_and_conditions"
    refute_includes lock, "recording_studio_publishable"
    assert_github_pin(gemfile, "recording_studio", "~> 7.8", ["bowerbird-app/RecordingStudio", "v7.8.0"])
    assert_github_pin(
      gemfile, "recording_studio_user", "~> 0.42", ["bowerbird-app/RecordingStudio_users", "v0.42.1"]
    )
    assert_github_pin(
      gemfile, "recording_studio_notifications", "~> 0.21",
      ["bowerbird-app/RecordingStudio_notifications", "v0.21.0"]
    )
    assert_github_pin(
      gemfile, "recording_studio_notifications_email", "~> 0.5",
      ["bowerbird-app/RecordingStudio_notifications_email", "v0.5.4"]
    )
    assert_github_pin(
      gemfile, "recording_studio_dashboard", "~> 0.8",
      ["bowerbird-app/RecordingStudio_dashboard", "v0.8.0"]
    )
    assert_includes lock, "recording_studio_dashboard (0.8.0)"
    assert_includes lock, "puma (8.1.2)"
    assert_includes lock, "msgpack (1.8.7)"
    refute_includes lock, "msgpack (1.8.5)"
  end

  def test_dummy_schema_includes_accessible_depends_on_recording_id
    schema = File.read(File.expand_path("dummy/db/schema.rb", __dir__))
    migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20260911024811_add_depends_on_recording_id_to_recording_studio_accesses.rb",
        __dir__
      )
    )

    assert_includes schema, 't.uuid "depends_on_recording_id"'
    assert_includes schema, "index_recording_studio_accesses_on_depends_on_recording_id"
    assert_includes migration, "add_column :recording_studio_accesses, :depends_on_recording_id, :uuid"
    assert_includes schema, 'create_table "recording_studio_access_invitations"'
    assert_includes schema, "idx_rs_access_invitations_token_digest"
    assert_includes schema, 'create_table "recording_studio_access_constraints"'
    assert_includes schema, "index_recording_studio_access_constraints_on_action"
    assert_includes schema, 'create_table "recording_studio_access_rules"'
    assert_includes schema, "index_recording_studio_access_rules_on_action"
    assert_includes schema, 't.uuid "root_recording_id", null: false'
    assert_includes schema, "index_rs_events_on_root_and_timeline"
    events_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261114090000_add_root_recording_id_to_recording_studio_events.rb",
        __dir__
      )
    )
    assert_includes events_migration, "add_column :recording_studio_events, :root_recording_id, :uuid"
    invitation_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261001000011_create_recording_studio_access_invitations.rb",
        __dir__
      )
    )
    assert_includes invitation_migration, "create_table :recording_studio_access_invitations"
  end

  def test_template_does_not_ship_copied_core_hooks_or_base_service
    refute File.exist?(File.expand_path("../lib/recording_studio_onboarding/hooks.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_onboarding/services/base_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_onboarding/services/example_service.rb", __dir__))
  end

  def test_example_capability_residue_is_removed
    refute File.exist?(File.expand_path("../lib/recording_studio_onboarding/capabilities/example.rb", __dir__))
    refute RecordingStudio.registered_capabilities.key?(:example)
  end

  def test_provisioning_execution_model_and_migration_exist
    assert File.exist?(
      File.expand_path("../app/models/recording_studio_onboarding/provisioning_execution.rb", __dir__)
    )
    migrations = Dir[File.expand_path("../db/migrate/*provisioning_executions*.rb", __dir__)]
    assert_equal 1, migrations.size
    assert_includes File.read(migrations.first), "recording_studio_onboarding_provisioning_executions"
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)

    assert_includes controller_source, "recording_studio_layout"
    assert_includes controller_source, "devise_controller?"
    assert_includes controller_source, "RecordingStudioOnboarding.configuration.layout"
    refute_includes controller_source, "UsesDefaultLayout"
    refute_includes controller_source, '"recording_studio/default_layout"'
    refute_includes controller_source, "def application_layout"
    refute_includes controller_source, "flat_pack_sidebar"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/engines/flat_pack/app/components"
    assert_includes tailwind_source, "../../../vendor/engines/recording_studio/app/views"
    refute_includes tailwind_source, "vendor/bundle/**/flatpack/app/components"
    refute_includes tailwind_source, "recordingstudio-*"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"

    head_partial = File.read(
      File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    )
    assert_includes head_partial, 'stylesheet_link_tag "flat_pack/application"'

    rake_task = File.read(File.expand_path("dummy/lib/tasks/tailwindcss.rake", __dir__))
    assert_includes rake_task, "FlatPack::Engine.root"
    assert_includes rake_task, "RecordingStudio::Engine.root"
    assert_includes rake_task, "tailwindcss:link_engine_sources"
  end

  def test_recording_studio_keeps_strict_recordable_declarations_enabled
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source, "config.authorize_write"
    assert_includes initializer_source, "AccessCreationContext"
    assert_includes initializer_source, "authorized?"
    assert_includes initializer_source, ":edit"
    assert_includes initializer_source, "root_recording.nil?"
    assert_includes initializer_source, "recordable.user_id == actor.id"
    assert_includes initializer_source, 'root_recording&.recordable_type == "RecordingStudioUser::People"'
    refute_includes initializer_source, "actor.present?"
    refute File.exist?(File.expand_path("dummy/config/initializers/recording_studio_user_directory_actor.rb", __dir__))
    assert_includes initializer_source, '"Workspace"'
    assert_includes initializer_source, '"AdminRoot"'
    assert_includes initializer_source, '"RecordingStudioUser::People"'
    assert_includes initializer_source, '"RecordingStudioUser::Profile"'
    assert_includes initializer_source, '"RecordingStudioAttachable::Attachment"'
    assert_includes initializer_source, "RecordingStudioTermsAndConditions::Terms"
    assert_includes initializer_source, "RecordingStudioPublishable::Publishable"
    assert_includes initializer_source, "if defined?(RecordingStudioTermsAndConditions)"
    assert_includes initializer_source, "if defined?(RecordingStudioPublishable)"
    admin_initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_admin.rb", __dir__))
    accessible_initializer = File.read(
      File.expand_path("dummy/config/initializers/recording_studio_accessible.rb", __dir__)
    )
    assert_includes admin_initializer, "access_recording_resolver"
    assert_includes admin_initializer, "RecordingStudioAccessible.admin_root"
    refute_includes admin_initializer, "site_admin_recording_resolver"
    assert_includes accessible_initializer, "admin_root_resolver"
    assert_includes accessible_initializer, "Studio Workspace"
    assert_includes accessible_initializer, "Recording.kept"
    user_initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_user.rb", __dir__))
    refute_match(/config\.password_registration_confirmation\s*=/, user_initializer)
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to validate the Recording Studio addon template"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "redirects to `/`"
    refute_includes readme_source, "flat_pack_sidebar"
  end

  def test_product_readme_covers_provisioning_and_pins
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "RecordingStudioOnboarding"
    assert_includes readme, "Provisioning"
    assert_includes readme, "Terms & Conditions"
    assert_includes readme, "before_onboarding"
    assert_includes readme, "store_location_for"
    assert_includes readme, "visible_steps"
    assert_includes readme, "complete_when"
    dummy_tags = github_tags_from(File.expand_path("dummy/Gemfile", __dir__))
    root_tags = github_tags_from(File.expand_path("../Gemfile", __dir__))
    update_summary = File.read(File.expand_path("../UPDATE_SUMMARY.md", __dir__))
    dummy_tags.each_value do |tag|
      assert_includes readme, tag
      assert_includes update_summary, tag
    end
    root_tags.each_value do |tag|
      assert_includes readme, tag
      assert_includes update_summary, tag
    end
    gemspec = File.read(File.expand_path("../recording_studio_onboarding.gemspec", __dir__))
    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_user", ">= 0.30.0", "< 1.0"'
    assert_includes readme, ">= 7.0"
    assert_includes readme, ">= 0.30.0"
    assert_includes update_summary, ">= 7.0"
    assert_includes update_summary, ">= 0.30.0"
    assert_includes readme, "Admin integration"
    assert_includes readme, "registration.completed.recording_studio_user"
    refute_includes readme, "ExampleService"
    refute_includes readme, "recording_studio/v3.0.0"
  end

  def test_dummy_home_page_describes_provisioning_demo
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    view_source = File.read(view_path)

    assert_includes view_source, 'title: "Recording Studio Onboarding"'
    assert_includes view_source, "registration.completed.recording_studio_user"
    assert_includes view_source, "provision"
    assert_includes view_source, "Admin screens"
    assert_includes view_source, "dummy_page_nav"
    refute_includes view_source, "PR 4"
    refute_includes view_source, "FlatPack::Card::Component"
    refute_includes view_source, "FlatPack::Breadcrumb::Component"
  end

  def test_dummy_docs_pages_use_minimal_flatpack_documentation_components
    docs_view_paths = Dir[File.expand_path("dummy/app/views/docs/*.html.erb", __dir__)].reject do |view_path|
      File.basename(view_path).start_with?("_")
    end
    refute_empty docs_view_paths

    docs_view_paths.each do |view_path|
      view_source = File.read(view_path)

      assert_includes view_source, "dummy_page_nav"
      assert_includes view_source, "FlatPack::PageTitle::Component"
      refute_includes view_source, "FlatPack::Card::Component"
      refute_includes view_source, "FlatPack::Breadcrumb::Component"
    end

    methods_view = File.read(File.expand_path("dummy/app/views/docs/methods.html.erb", __dir__))
    assert_includes methods_view, "FlatPack::SectionTitle::Component"
    assert_includes methods_view, "FlatPack::CodeBlock::Component"

    gem_views_view = File.read(File.expand_path("dummy/app/views/docs/gem_views.html.erb", __dir__))
    assert_includes gem_views_view, "FlatPack::Table::Component"
    refute_includes gem_views_view, "FlatPack::List::Component"

    recordable_types_view = File.read(File.expand_path("dummy/app/views/docs/recordable_types.html.erb", __dir__))
    assert_includes recordable_types_view, "FlatPack::List::Component"
    refute_includes recordable_types_view, "v3 parent/root"

    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_dummy_recordings_tree_view_omits_structure_section_copy
    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))

    assert_includes recordings_tree_view, 'title: "Recordings tree"'
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    recording_tree_partial = File.read(File.expand_path("dummy/app/views/docs/_recording_tree_node.html.erb", __dir__))
    assert_includes recording_tree_partial, "parent_builder.node"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_dummy_database_yml_uses_onboarding_database_names
    database_yml = File.read(File.expand_path("dummy/config/database.yml", __dir__))

    assert_includes database_yml, 'ENV.fetch("DB_NAME") { "recording_studio_onboarding_development" }'
    assert_includes database_yml, 'ENV.fetch("DB_NAME") { "recording_studio_onboarding_test" }'
    refute_includes database_yml, "app_development"
    refute_includes database_yml, "app_test"
  end

  def test_engine_does_not_ship_a_home_view
    view_path = File.expand_path("../app/views/recording_studio_onboarding/home/index.html.erb", __dir__)

    refute File.exist?(view_path)
  end

  def test_dummy_page_nav_swaps_removed_flatpack_apis_only
    helper = File.read(File.expand_path("dummy/app/helpers/application_helper.rb", __dir__))

    assert_includes helper, "content_for(:title, title)"
    assert_includes helper, "flat_pack_page_nav"
    assert_includes helper, "back_href: back_url"
    assert_includes helper, "back_tooltip: back_label"
    assert_includes helper, "recording_studio_page_nav_right"
    assert_includes helper, "size: :md"
    assert_includes helper, "href: main_app.destroy_user_session_path"
    refute_includes helper, "recording_studio_page_nav("
    refute_includes helper, "page_nav_back_url"
    refute_includes helper, "url: main_app.destroy_user_session_path"
    refute_includes helper, "subtitle:"
    refute_includes helper, "round: true"
    refute_includes helper, "register_page_nav"
    refute_includes helper, "size: :sm"
  end

  def test_setup_default_layout_page_nav_button_group_uses_md
    layout = File.read(
      File.expand_path("../app/setup_layout/recording_studio/shared/_default_layout.html.erb", __dir__)
    )
    button_group = layout[/page_nav_button_group\([\s\S]*?collapse: :menu\n  \)/]
    assert button_group

    %w[primary secondary destructive].each do |role|
      assert_includes button_group, "#{role}: {style: :ghost, size: :md}"
    end
    assert_includes button_group, "variant: :outlined"
    assert_includes button_group, "collapse: :menu"
    refute_includes button_group, "size: :sm"
  end

  def test_terms_dependent_examples_skip_with_a_bundle_message
    gate = File.read(File.expand_path("gates/terms_and_conditions_gate_test.rb", __dir__))
    integration = File.read(
      File.expand_path("dummy/test/integration/before_onboarding_terms_gate_test.rb", __dir__)
    )

    [gate, integration].each do |source|
      assert_includes source, "TERMS_BUNDLE_SKIP"
      assert_includes source, "Agree-gate tests need recording_studio_terms_and_conditions"
      assert_includes source, "in this bundle"
    end
    assert_includes gate, "skip TERMS_BUNDLE_SKIP unless defined?(::RecordingStudioTermsAndConditions)"
    assert_equal 3, gate.scan("skip TERMS_BUNDLE_SKIP unless defined?").size
    assert_includes integration,
                    "skip TERMS_BUNDLE_SKIP unless defined?(RecordingStudioTermsAndConditions)"
  end

  def test_gem_application_controller_uses_recording_studio_layout
    source = File.read(
      File.expand_path("../app/controllers/recording_studio_onboarding/application_controller.rb", __dir__)
    )

    assert_includes source, "include RecordingStudio::ControllerLayout"
    assert_includes source, "recording_studio_layout { RecordingStudioOnboarding.configuration.layout }"
    refute_includes source, "UsesDefaultLayout"
    refute_includes source, 'layout "recording_studio/default_layout"'
  end

  private

  def github_tags_from(path)
    File.read(path).scan(/github:\s+"([^"]+)",\s+tag:\s+"([^"]+)"/).to_h
  end

  def assert_github_pin(source, name, requirement, location, extra = nil)
    repo, tag = location
    declaration = %(gem "#{name}", "#{requirement}", github: "#{repo}", tag: "#{tag}")
    declaration = "#{declaration}, #{extra}" if extra
    assert_includes source, declaration
  end
end
