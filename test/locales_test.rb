# frozen_string_literal: true

require "test_helper"
require "yaml"

class LocalesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  LOCALE = File.join(ROOT, "config/locales/en.yml")
  KEY_PATTERN = /"(recording_studio\.onboarding(?:\.[a-z0-9_]+)+)"/

  def test_referenced_onboarding_keys_match_en_yml
    referenced = referenced_keys
    shipped = shipped_leaves

    missing = referenced - shipped.keys
    unused = shipped.keys - referenced

    assert_empty missing, "en.yml is missing #{missing.sort.join(', ')}"
    assert_empty unused, "en.yml has unused keys #{unused.sort.join(', ')}"
    assert_operator referenced.size, :>, 0

    referenced.each do |key|
      english = shipped.fetch(key)
      assert_kind_of String, english, key
      refute_empty english, key
      assert_equal english, I18n.t(key), key
    end
  end

  def test_gem_ships_english_only_and_does_not_depend_on_the_i18n_gem
    locale_files = Dir.glob(File.join(ROOT, "config/locales/*"))
    assert_equal [LOCALE], locale_files

    gemspec = File.read(File.join(ROOT, "recording_studio_onboarding.gemspec"))
    refute_includes gemspec, "recording_studio_internationalization"
  end

  def test_checklist_defaults_follow_the_request_locale
    previous_locales = I18n.available_locales
    I18n.available_locales = Array(previous_locales) | [:fr]
    I18n.backend.store_translations(
      :fr,
      recording_studio: {
        onboarding: {
          checklists: {
            default_title: "Votre configuration",
            subtitles: { remaining: "La suite." }
          }
        }
      }
    )

    assert_equal "Your setup", RecordingStudioOnboarding::ChecklistDefinition.default_title
    I18n.with_locale(:fr) do
      assert_equal "Votre configuration", RecordingStudioOnboarding::ChecklistDefinition.default_title
      assert_equal "La suite.",
                   RecordingStudioOnboarding::ChecklistDefinition.default_subtitle(open_status)
    end
    assert_equal "Your setup", RecordingStudioOnboarding::ChecklistDefinition.default_title
    assert_equal "What to do next.",
                 RecordingStudioOnboarding::ChecklistDefinition.default_subtitle(open_status)
  ensure
    I18n.available_locales = previous_locales if previous_locales
  end

  def test_admin_column_titles_stay_literal_strings
    Dir.glob(File.join(ROOT, "lib/recording_studio_onboarding/admin/*_screen.rb")).each do |path|
      File.read(path).scan(/column\s+:[a-z0-9_]+,\s*title:\s*([^,\n]+)/) do |match|
        title = Array(match).first.to_s.strip
        assert_match(/\A"/, title, "#{path} column title is rendered as text")
        refute_includes title, "I18n.t", path
      end
    end
  end

  def test_dashboard_catalog_copy_is_an_absolute_translation_key
    registration = File.read(File.join(ROOT, "lib/recording_studio_onboarding/setup_widget_registration.rb"))
    title = "recording_studio.onboarding.dashboard.setup_widget.title"
    description = "recording_studio.onboarding.dashboard.setup_widget.description"

    assert_includes registration, %(title: "#{title}")
    assert_includes registration, %(description: "#{description}")
    refute_includes registration, 'title: "Setup checklist"'
    refute_includes registration, 'description: "Remaining setup items"'
    assert_equal "Setup checklist", I18n.t(title)
    assert_equal "Remaining setup items", I18n.t(description)
  end

  private

  def referenced_keys
    Dir.glob(File.join(ROOT, "{app,lib}/**/*.{rb,erb}")).flat_map do |path|
      File.read(path).scan(KEY_PATTERN).flatten
    end.uniq
  end

  def shipped_leaves
    tree = YAML.safe_load_file(LOCALE, aliases: true)
    root = tree.fetch("en").fetch("recording_studio").fetch("onboarding")
    flatten_leaves(root, "recording_studio.onboarding")
  end

  def flatten_leaves(node, prefix)
    case node
    when Hash
      node.each_with_object({}) do |(key, value), leaves|
        leaves.merge!(flatten_leaves(value, "#{prefix}.#{key}"))
      end
    else
      { prefix => node }
    end
  end

  def open_status
    status = Object.new
    status.define_singleton_method(:applicable?) { true }
    status.define_singleton_method(:complete?) { false }
    status
  end
end
