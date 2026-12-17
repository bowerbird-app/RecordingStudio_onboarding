# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.13.3] - 2026-12-17

### Fixed
- Setup layout `page_nav_button_group` uses `size: :md` for `primary`,
  `secondary`, and `destructive`. FlatPack 0.3.8 shrank `:sm` buttons. The
  PageNav back button stayed `:md`.

### Upgrade notes
- No migration and no dependency change.
- A host that copied `app/setup_layout/recording_studio/shared/_default_layout.html.erb`
  should set those three styles to `size: :md`. `style: :ghost`,
  `variant: :outlined`, and `collapse: :menu` stay the same.

## [0.13.2] - 2026-12-17

### Changed
- User-facing onboarding steps use a 32rem page frame. Admin screens stay at 48rem.
- `PageFrameComponent` takes `width` and defaults to `48rem`. Pass
  `PageFrameComponent::STEP_WIDTH` (`32rem`) for a step screen.
- The dummy press kit image step submits with one button, Save and continue.
  The shell does not add a second Continue. `complete_when` still advances
  that step on render when the page title includes "ready".

### Upgrade notes
- No migration and no new dependency.
- A layout that renders `PageFrameComponent` with no `width` stays at 48rem.
- `recording_studio_onboarding/card_shell` passes `32rem`. Copy that `width`
  if a host layout replaced the card shell and should match the step screens.

## [0.13.1] - 2026-12-01

### Changed
- The optional Dashboard widget registers its catalog title and description as
  `recording_studio.onboarding.dashboard.setup_widget.title` and `.description`.
  Dashboard 0.8 stores the key and calls `I18n.t` with no scope when the
  dashboard renders. English stays "Setup checklist" and "Remaining setup items".
- The dummy pins Recording Studio Dashboard `v0.8.0`. The studio row title is
  the host key `dashboards.studio.setup`.

### Upgrade notes
- No migration. This gem still does not depend on Dashboard. The gemspec
  `recording_studio` range is unchanged.
- Hosts on Dashboard 0.8 pass a Symbol or a dotted String for row `title`,
  `description`, action and button labels, empty messages, and
  `Preparation.empty(message:)`. A sentence raises `ArgumentError`. Put the
  English in the host locale file. Lookup is absolute.

## [0.13.0] - 2026-12-01

### Added
- English interface copy under `recording_studio.onboarding` in
  `config/locales/en.yml`. A host adds another language with the same keys.
  Run and provisioning admin times use `l`. The step progress label uses
  `number_with_delimiter`.

### Changed
- Root, dummy, and without-terms lockfiles move `websocket-driver` to `0.9.1`
  and `websocket-extensions` to `0.3.0` (GHSA-pf93-24xc-xgxc).

### Upgrade notes
- No migration and no new gem dependency. English screens stay the same.
- Put translations in the host `config/locales`. This gem does not ship other
  locales and does not translate stored checklist rows, `next_step` text, or
  failure details.
- A checklist `title` or `subtitle` you set is still used as given. Omit them
  and each request looks up the locale defaults.
- `ChecklistDefinition::DEFAULT_TITLE` and `DEFAULT_SUBTITLES` are removed.
- Admin column headings, humanized column names, and the dashboard catalog
  title and description stay English. Recording Studio Admin prints
  `column.title` without calling it. Dashboard stores the catalog strings.
- Admin run and provisioning times use `l`, so they follow the locale's
  default time format instead of `Time#to_s`.

## [0.12.2] - 2026-11-30

### Changed
- The admin completion rate widget sets `metadata[:unit_label]` to `%`, so
  Recording Studio Admin shows the percent unit next to the number.
- Root, dummy, and without-terms bundles pin Puma `8.1.2`. `rack` moves to
  `3.2.9`, `rack-protection` moves to `4.2.2`, `net-ssh` moves to `7.3.10`,
  and the dummy Brakeman lock moves to `8.1.1`.
- `.ruby-version` is `3.3.14`, the Ruby CI already installs for `3.3`.
  Brakeman 8.1.1 flags `3.3.6` for CVE-2026-132825.

### Upgrade notes
- No onboarding migration. Admin `2.20` already renders
  `metadata[:unit_label]`. The completion rate card now reads as a percent.
- Hosts that copied the dummy Puma pin `8.1.1` should move to `8.1.2`.
- Local Ruby should be `3.3.14` to match `.ruby-version`. CI's `3.3` selector
  already resolves to that patch.

## [0.12.1] - 2026-11-20

### Fixed
- Dummy password and provider sign-up can record a Profile and provision a
  workspace. The dummy pins RecordingStudio_users `v0.42.1`. `create_user!`
  with no actor records the Profile as the new user. Dummy `authorize_write`
  allows that person to record their own Profile on the shared People root
  before they have Accessible `:edit` there.
- Dummy password sign-up follows the Users confirmation code. The dummy
  installs Recording Studio Notifications `v0.21.0` and the email channel
  `v0.5.4`, plus the Users one-time-code table. `registration.completed`
  fires when the code is confirmed, and that is when provisioning runs.

### Upgrade notes
- No onboarding migration. Gemspec floors stay `recording_studio` `>= 7.0`,
  `< 8.0` and `recording_studio_user` `>= 0.30.0`, `< 1.0`.
- Hosts that sign people up with Users should move to Users `0.42.1` so a
  sign-up with nobody signed in records the Profile as the new user.
- `authorize_write` must allow that person to record their own Profile on the
  People root. Users writes the row before the person has `:edit` on People.
- Password sign-up confirms with an email code. Install
  `recording_studio_notifications` and `recording_studio_notifications_email`,
  and run the Users one-time-code migration plus the Notifications migrations.
  Provisioning for that sign-up runs when the code is confirmed.
- See `MIGRATION_NOTES.md`.

## [0.12.0] - 2026-11-20

### Added
- Opt-in async provisioning. `config.provision_async` defaults to `false`, and
  a handler that returns still marks the `ProvisioningExecution` completed.
- When `config.provision_async` is `true`, a handler that returns leaves the
  execution `pending`. The handler receives `execution:` (the
  `ProvisioningExecution`). The host job calls
  `RecordingStudioOnboarding.complete_provisioning!(execution_or_id)` or
  `fail_provisioning!(execution_or_id, error:)`.
- Replaying `registration.completed.recording_studio_user`, or calling
  `provision` again, runs the handler when the execution is `pending` or
  `failed`. A `completed` execution stays completed. An execution that is
  `running` (the handler is still inside `call`) is not started a second time.

### Upgrade notes
- No migration. Hosts that leave `provision_async` off keep the same handler
  signature (`actor:`, `subject:`, `root:`, `context:`) and the same completed
  outcome.
- To finish provisioning from a background job, set `config.provision_async = true`
  and accept `execution:` in the provisioner. Pass `execution.id` into the job.
  On success the job calls `complete_provisioning!` with the execution or its
  id. Call `fail_provisioning!(execution_id, error: error)` only when `retry_on`
  attempts are exhausted (`retry_on StandardError, attempts: 5 do |job, error|`),
  passing whatever exception class stopped the retries, then re-raise that
  exception so it propagates. `complete_provisioning!` is idempotent once the
  execution is completed, and it can also complete a pending, running, or
  failed execution. `fail_provisioning!` records status `failed` and a scrubbed
  error, and raises `ArgumentError` if the execution is already completed.
- While the execution is `pending` or `failed`, another
  `registration.completed.recording_studio_user` event (or `provision` with the
  same idempotency key, including admin retry of a failed row) runs the
  handler again and can enqueue another job. `provision_now` must be
  idempotent. A second call does not enter the handler while the first call
  is still running.

## [0.11.0] - 2026-11-19

### Changed
- Dummy and development GitHub pins move to Recording Studio `v7.8.0`,
  Accessible `v0.58.0`, Admin `v2.20.0`, API `v1.21.2`, Attachable `v0.34.0`,
  Cache `v0.8.0`, Icons `v0.5.0`, Logs `v0.9.0`, Metrics `v0.10.0`,
  Moveable `v6.1.0`, Trashable `v1.3.0`, RecordingStudio_users `v0.41.0`,
  and FlatPack `v0.2.0`. The dummy also pins Dashboard `v0.6.0` and Root
  Switchable `v0.17.0`. Each pin is `~> major.minor` plus the GitHub tag.
  Terms and Publishable stay omitted. Gemspec floors stay unchanged.

### Upgrade notes
- Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.
- Hosts that mount Users should run the Users 0.41 sign-in lockout and sign-in link migrations. Users 0.41 removes `after_sign_up_path_for` from `Auth::BaseController`. Drop a host `public :after_sign_in_path_for, :after_sign_up_path_for` workaround.

## [0.10.0] - 2026-11-19

### Added
- Optional Dashboard widget `:onboarding_setup`. It renders one named checklist
  through `RecordingStudioOnboarding.setup_status` (remaining items, and each
  item's link and icon). The card has no heading. The gem registers the widget
  only when Recording Studio Dashboard is loaded. There is no gemspec
  dependency.
- `SetupItemsComponent` draws the remaining rows for Your setup and the widget.

### Upgrade notes
- No migration. Checklists, flows, provisioning, and the setup page stay as
  they are. Hosts that do not install Dashboard see no change.
- To show the widget, install Recording Studio Dashboard and place
  `:onboarding_setup` with a `checklist` name. Set the section title on the
  row (`row :setup, title: "..."`). The widget does not draw a heading.
  It hides when the checklist does not apply or is complete.
  `show_complete: true` keeps the finished state. `link` is a String or a
  Proc of the dashboard context. `subject` is a record or a Proc of that
  context. The widget calls `setup_status` (the saved row, then a recheck
  when the row is stale). The setup page still computes live.

## [0.9.1] - 2026-11-19

### Added
- `RecordingStudioOnboarding.setup_status` returns `title`, `subtitle`, and
  `to_h` / `as_json`. `to_h(only:, except:, url_options:)` keeps the top-level
  record and always includes each item `key`. `only` and `except` choose among
  `next_step`, `icon`, and `link`. `url_options` (or
  `Rails.application.routes.default_url_options` when it has a host) turns a
  stored path into an absolute URL at serialization. The saved row stays a
  path. The setup page and admin lookup read this same object. No migration.
- `config.checklist` accepts an optional `title` and `subtitle`. `title`
  defaults to "Your setup". `subtitle` defaults to "What to do next.",
  "You're all set.", and "Nothing here applies to you." for the remaining,
  complete, and not-applicable states. A subtitle may be one string, per-state
  text (`remaining:`, `complete:`, `not_applicable:`), or a callable that
  receives the status.

### Changed
- Your setup (`/onboarding/setup/:checklist`) places the heading, the remaining
  list, and the all-done line in the first column of a two-column FlatPack
  grid (`cols: 2`). The second column is empty. Below the `md` breakpoint the
  grid is one column. Admin lookup is unchanged.
- The browser tab and `og:title` use the checklist title. The visible heading
  stays in the first column. Admin lookup shows the same title and subtitle.

### Upgrade notes
- Hosts that use the default setup view get the narrower column. Override
  `app/views/recording_studio_onboarding/setup/show` to keep a full-width list.
  No migration.
- Existing checklists keep the same title and subtitle. Set `title` or
  `subtitle` on a checklist to change them. A host that replaces
  `recording_studio/shared/_default_layout` keeps that layout on the setup
  page. Read `content_for :title` for the tab, and skip the automatic heading
  when `content_for :hide_layout_heading` is `"true"`, so the page does not
  draw the heading twice.

## [0.9.0] - 2026-11-18

### Added
- `config.checklist` registers a named setup checklist. Each item has a key, a
  `check` callable, a next-step line, and a `link` (a host path, an absolute
  URL, or a callable such as `-> { main_app.new_press_kit_path }`). Optional
  `icon:` is a FlatPack icon name. Optional `applies_to` callables hide items
  that do not apply. A checklist-level `applies_to` can hide a whole checklist.
- `RecordingStudioOnboarding.setup_status(name, actor:, subject: nil)` returns
  the next incomplete item, done and remaining lists, and a complete flag.
  The first call computes and saves. Later calls return the saved answer and
  enqueue `RecheckSetupJob` when it is older than `setup_recheck_interval`
  (default 5 minutes).
- Table `recording_studio_onboarding_setup_checks`. Run the new migration.
- Your setup page at `/onboarding/setup/:checklist`. It always computes live
  and lists only the items still left. Each row is a FlatPack list item: icon,
  next step, and a link across the row.
- Admin screen `onboarding_checklists` and one-account lookup at
  `/onboarding/admin/setup_lookup`, only when `recording_studio_admin` is present.
- Sign-in recheck via `Warden::Manager.after_authentication` when Warden is
  loaded. Absent Warden leaves sign-in unchanged.
- Events `setup.completed.recording_studio_onboarding` and
  `setup.regressed.recording_studio_onboarding`.
- Checklists are not a gate and are not a `before_onboarding` hook. Provisioning
  is unchanged. This gem does not depend on MCP. Hosts call `setup_status` from
  their own tools. See README.
- A check that raises counts as not done and is logged. It does not raise into
  the page, the caller, or the job.

## [0.8.0] - 2026-11-15

### Changed
- Require Recording Studio `>= 7.0`, `< 8.0`. Require RecordingStudio_users
  `>= 0.30.0`, `< 1.0`. Rails is `>= 8.1.0`, `< 9.0`. `view_component` is
  `>= 4.14.0`, `< 5`.
- Dummy and development GitHub pins move to Recording Studio `v7.0.0`,
  Accessible `v0.44.0`, Admin `v2.16.0`, API `v0.24.0`, Attachable `v0.28.0`,
  Metrics `v0.9.0`, Moveable `v5.0.0`, Trashable `v0.17.0`,
  RecordingStudio_users `v0.30.0`, Root Switchable `v0.15.1`, and FlatPack
  `v0.1.376`, and Logs `v0.8.0` (API 0.24 requires Logs `>= 0.8.0`, `< 1.0`).
  Cache stays `v0.6.3`. Icons stay `v0.2.1`.
  API, Moveable, and Icons stay `require: false`. Dummy omits Terms and
  Publishable.
- Seeds, provisioning, and host setup that created a root by calling
  `root_recording_for` now call `create_root_recording!` with an actor.
  Lookups stay on `root_recording_for`.
- The dummy copies Recording Studio 7's `events.root_recording_id` migration.
- Dummy `authorize_write` still requires Accessible `:edit` and
  `AccessCreationContext` for Access rows. A new root is allowed because
  `create_root_recording!` authorizes before that root exists.
- Admin uses `access_recording_resolver`. The dummy sets Accessible
  `admin_root_resolver` to the kept Admin root so site-wide screens resolve.
  `Recording.kept` replaces trashed filters.
- Dummy and without-terms lockfiles pin Puma `8.1.0` and msgpack `>= 1.8.7`.

### Upgrade notes
- Hosts need Recording Studio 7.0 or newer, below 8, and RecordingStudio_users
  0.30.0 or newer, below 1. Run the core `events.root_recording_id` migration.
- Replace create-on-lookup with `RecordingStudio.create_root_recording!(recordable, actor:)`.
  Keep `root_recording_for` for finds, and handle nil.
- Drop `site_admin_recording_resolver`. Use `access_recording_resolver`, and
  set Accessible `admin_root_resolver` to that same kept root.
  Replace `kept_sql` with `Recording.kept`.
- Users 0.30 rejects passwords shorter than 12 characters.
- See `MIGRATION_NOTES.md`.

## [0.7.4] - 2026-11-15

### Fixed
- Root, dummy, and without-terms lockfiles use omniauth 2.2.0, the lowest
  release that patches CVE-2026-63183 (host-header injection in callback URLs).

### Upgrade notes
- No host change. This gem does not depend on omniauth. Recording Studio stays
  on the existing pin. Hosts that resolve omniauth through
  RecordingStudio_users (`~> 2.1`) can lock 2.2.0.
- See `MIGRATION_NOTES.md`.

## [0.7.3] - 2026-11-15

### Changed
- Allow recording_studio < 8.0 (core 7 phase 1).

### Upgrade notes
- No host change. The floor stays `>= 6.1`. The gemspec now allows `< 8.0`.
  Core 7 is allowed. Core 7 is not required.
- See `MIGRATION_NOTES.md`.

## [0.7.2] - 2026-11-13

### Fixed
- Admin registration loads its screen, widget, resource, and registrar files
  on each `to_prepare`. A Zeitwerk reload no longer leaves
  `RecordingStudioOnboarding::Admin::Registrar` undefined, which aborted
  `bin/rails db:prepare` in development.

### Changed
- Development Gemfile pins: Recording Studio `v6.7.0`, Accessible `v0.32.0`,
  Admin `v2.13.0`, API `v0.23.1`, Attachable `v0.23.0`, Cache `v0.6.3`,
  Icons `v0.2.1`, Logs `v0.7.4`, Metrics `v0.8.0`, Moveable `v4.1.1`,
  Trashable `v0.14.0`, Root Switchable `v0.15.0`, RecordingStudio_users
  `v0.28.1`, FlatPack `v0.1.357`. API, Moveable, and Icons stay
  `require: false`. Dummy adds Trashable's `purge_at` column. Gemspec floors
  stay `recording_studio` `~> 6.1` and `recording_studio_user` `>= 0.26.6`.

### Upgrade notes
- No host migration from this gem. Install Trashable `0.14.0`'s `purge_at`
  migration in the host if that gem is mounted.
- See `MIGRATION_NOTES.md`.

## [0.7.1] - 2026-11-13

### Fixed
- Full-screen run pages top-align the card at every breakpoint. Step content
  height no longer shifts Back, Skip, or the progress bar.

### Changed
- Continue is an auto-width button on the right on every step, with more
  space above it. `button_positions` still accepts `:left`, `:right`, and
  `:full`. `:left` and `:full` no longer move or stretch Continue. Back and
  Skip are unchanged.

### Upgrade notes
- No host change is required for the top-aligned frame. Embedded runs keep
  the same chrome.
- A step that set `continue: :full` or `:left` now shows the same
  right-aligned Continue as `:right`. Leave the existing step config in
  place.
- See `MIGRATION_NOTES.md`.

## [0.7.0] - 2026-11-06

### Changed
- Workspace- and subject-scoped `start` checks Accessible `:view` on the
  resolved scope before creating or resuming a run. Actors without that grant
  get `RecordingStudioOnboarding::Unauthorized`. User-scoped flows still match
  the actor by identity.
- `active_run` returns `nil` when the actor cannot view the resolved scope.
- `provision` checks Accessible `:view` on `subject` and `root`. Matching the
  actor by identity is only for `:user` flow scopes, not provision targets.
- Default `authorize_run` still uses identity for `:user` and Accessible
  `:view` for `:workspace` / `:subject`. A host `authorize_run` callable can
  only further deny; it no longer replaces Accessible.
- Dummy `/flows` launcher looks up workspaces and pages through Accessible and
  404s on a subject the actor cannot view.
- Dummy `authorize_write` allows `RecordingStudio::Access` writes only inside
  `AccessCreationContext`, and requires Accessible `:edit` for every other
  write. Dummy no longer prepends `Directory.create_user!`.
- Dummy and root pins: Recording Studio `v6.5.0`, Accessible `v0.24.2`,
  Attachable `v0.22.1`, Cache `v0.6.3`, Logs `v0.7.4`, Metrics `v0.7.3`,
  Trashable `v0.12.3`, Root Switchable `v0.11.7`, RecordingStudio_users
  `v0.27.1`. Admin stays `v2.8.2` (off the 2.5.1 host policy). FlatPack stays
  `v0.1.341`.

### Upgrade notes
- Rescue `RecordingStudioOnboarding::Unauthorized` around `start` and
  `provision` if the host used to start flows or provision against records the
  actor could not view. Those calls used to succeed.
- If you set `config.authorize_run`, keep it as an extra deny. Accessible (or
  user identity) always runs first.
- Pin Recording Studio to `v6.5.0` and Accessible to `v0.24.2`. Leave Admin at
  `v2.8.2` until Marikit lifts the onboarding Admin pin.
- See `MIGRATION_NOTES.md`.

## [0.6.0] - 2026-11-04

### Changed
- Require Recording Studio `~> 6.1` (dummy and root GitHub tag `v6.3.0`).
- `RecordingStudioOnboarding::Configuration#layout` defaults to `nil` and is
  validated by `RecordingStudio::Layout.accept`.
- Engine `ApplicationController` includes `RecordingStudio::ControllerLayout`
  and calls `recording_studio_layout`. `nil` uses
  `RecordingStudio.configuration.layout`, then
  `RecordingStudio::DEFAULT_LAYOUT`. Run screens still use the card shell.
  Admin run/preview/provision screens still use the engine admin layout.
- Dummy and root pins: Accessible `v0.24.0`, Admin `v2.8.2`, Attachable
  `v0.22.0`, Cache `v0.6.2`, Logs `v0.7.2`, Metrics `v0.7.2`, Trashable
  `v0.12.2`, Root Switchable `v0.11.4`, RecordingStudio_users `v0.26.6`,
  FlatPack `v0.1.341`. Dummy does not pin Terms or Publishable. Gemspec
  `recording_studio_user` `>= 0.26.6`. `view_component` `>= 4.14`, `< 5`.
- Registration provisioning failures log the error class only.

### Upgrade notes
- Pin Recording Studio to tag `v6.3.0` and FlatPack to tag `v0.1.341`.
  Lock `view_component` at `>= 4.14` (GHSA-8qw7-6phv-7q6p).
- Replace `include RecordingStudio::UsesDefaultLayout` with
  `recording_studio_layout { RecordingStudioOnboarding.configuration.layout }`.
- Set `RecordingStudioOnboarding.configuration.layout` only when the host
  must override the core default. `false` skips the layout. A callable must
  accept `controller:`.
- Admin `v2.5.1` cannot resolve this kit. Dummy Admin is `v2.8.2`, which
  needs Logs `v0.7.2` and Trashable `v0.12.2`.
- Terms `v0.14.2` still declares `recording_studio ~> 4.2`, so dummy and CI
  omit Terms and Publishable. Terms-gated behavior is tested once Terms
  ships a 6.x-compatible tag. Do not patch sibling gemspecs to force
  resolution.
- The with_terms CI lane is removed until Terms ships a core 6 tag.
- See `MIGRATION_NOTES.md`.

## [0.5.0] - 2026-11-02

### Added
- `RecordingStudioOnboarding.reset_for_tests!` replaces configuration (and the
  registration subscriber install flag) between tests.
- `Configuration#clear_flows` and `Configuration#delete_flow` for test setup.
- `UsersRegistrationIntegration.installed?` / `reset_for_tests!`.
- `RecordingStudioOnboarding::ProvisionFailed`, raised after a provisioner
  handler fails and the execution row is marked failed. The original error is
  `#cause`.

### Changed
- Optional YAML load rescues only Rails' missing-file `RuntimeError`. Other
  boot errors raise. `config.x` merge errors raise.
- `provision` keyword args and flow `step` keywords reject unknown names.
- `Configuration#to_h` uses `RecordingStudio::Hooks#registered_counts`.
- Dummy integration tests call `accept_live_terms_for_tests!` explicitly.

### Compatibility
- `RecordingStudioOnboarding::Admin` path helpers (`engine_mount_path`,
  `engine_helpers`, `admin_*_path`) stay on `Admin`.
- `FlowDefinition::StepDefinition` still resolves to the top-level
  `StepDefinition`.

### Upgrade notes
- Hosts now see boot/config errors and provision failures instead of swallowed
  `StandardError`. `ProvisionFailed#cause` holds the original handler error.
- Rescue `RecordingStudioOnboarding::ProvisionFailed` around `provision` if you
  previously rescued the handler's original exception. Failure rows are still
  written before the raise.
- Missing `config/recording_studio_onboarding.yml` is still ignored. Broken YAML
  and `config.x` errors now fail boot.

## [0.4.1] - 2026-11-02

### Changed
- Dummy default database names are `recording_studio_onboarding_development`
  and `recording_studio_onboarding_test`.
- Dummy home subtitle no longer says Admin arrives later. Admin is already in
  the dummy.
- README and `UPDATE_SUMMARY.md` recap the GitHub tags from the root and dummy
  Gemfiles (and the gemspec `recording_studio` / `recording_studio_user`
  constraints) instead of a frozen 4.2 kit list.
- Dummy credentials tests no longer require a `gem_template` API key. They
  still require `secret_key_base`, SMTP, and AWS placeholders when the shared
  master key is present.
- Only non-ruby-version-matrix `ruby/setup-ruby` steps request Ruby `3.3`
  (`ci.yml` lint; `security.yml` jobs) so GitHub `ubuntu-latest` (26.04) can
  install a current 3.3 patch. The `ci.yml` test job still uses
  `${{ matrix.ruby-version }}`.

### Upgrade notes
- Local dummy databases that used the old default names `app_development` /
  `app_test` need the new names, or set `DB_NAME`.

## [0.4.0] - 2026-10-13

### BREAKING
- Removed the **Exit** control from onboarding chrome. `dismiss` stays available
  on the public API and engine route for hosts that still need a programmatic
  leave; it is no longer offered in the default UI.
- Removed the **numbered segment progress** header (`progress :segments`).
  Progress is always the line/bar (`progress :bar`), and step 1 already shows
  colored progress (value is the 1-based current step).

### Added
- Permanent chrome: plain-text **Back** (top-left, Heroicons `chevron-left` via
  `FlatPack::Shared::IconComponent`) and **`Skip`** (top-right) via
  `ChromeComponent`. Back hides on the first step; Skip follows `skippable`.
- Default `PageComponent` page fields: `splash_image_url` (fullscreen + tinted
  overlay), `image_url` (top card with full border-radius), `title`, and HTML
  `content`. When both image fields are set, splash wins.
- `button_positions` on each step (`:left`, `:right`, `:full`) for bottom
  Continue placement.
- Dummy layout gallery at `/demos/onboarding` (splash, top-card, no-image,
  buttons left/right/full) with review screenshots under `docs/review/`.
  Splash and top-card demos share `Dummy::Onboarding::DemoImage::URL` (Pexels).

### Changed
- `ControlsComponent` only renders bottom Continue actions; Back/Skip moved to
  chrome. `:exit` in `controls` is ignored.
- Default step `controls` is `%i[continue]` (was `%i[back continue]`).
- Gem version `0.3.0` → `0.4.0`.

### Upgrade notes
- Drop `:exit` from step `controls` and any Exit UI copy.
- Replace `progress :segments` with `progress :bar` (or omit — bar is default).
- Back/Skip are chrome, not bottom buttons. Set `skippable: false` to hide Skip;
  Back hides automatically on the first step.
- Prefer `RecordingStudioOnboarding::PageComponent` (or a subclass) for title /
  content / image layouts. Pass `button_positions: { continue: :full }` (or
  `:left` / `:right`) when the Continue placement matters.

## [0.3.0] - 2026-10-08

### Added
- Soft `config.before_onboarding` gates and
  `RecordingStudioOnboarding.before_onboarding_redirect_to`. When
  `RecordingStudioTermsAndConditions` is loaded, auto-registers a Terms Agree
  gate (public API + Devise `store_location_for` return path). User-facing run
  page, embedded `RunComponent`, and host start redirects wait; provisioning
  does not.
- Dummy pins RS Terms `v0.9.0` + Publishable `v0.4.2` with a seeded published
  document so Agree-before-onboarding is demoable.
- CI matrix runs the suite with Terms (`test/dummy/Gemfile`) and without
  (`gemfiles/without_terms.gemfile`), plus Bundler Audit on both lockfiles.

### Fixed
- Segment progress labels sit above the connector line so the line never cuts
  through step text (`ProgressComponent` owns the trail; Flatpack tokens +
  `IconComponent` for markers).
- Step numbers sit centered in segment markers (`leading-none` + absolute inset
  grid on the digit).
- One shared page width via `PageFrameComponent` for admin, card previews, and
  user-facing full-screen steps (replacing mismatched `max-w-*` on layouts /
  shells / dummy cards).

### Changed
- Requires RecordingStudio_users `>= 0.18.0` (dummy/root GitHub tag `v0.18.0`).
  Pins `recording_studio_metrics` `v0.2.0` for the Users dependency. With OTP
  off (dummy default), Users omits OTP routes so those paths 404 cleanly.

### Added
- Gem identity `recording_studio_onboarding` / `RecordingStudioOnboarding`.
- Provisioning registry (`config.provision`) and public `RecordingStudioOnboarding.provision`.
- `ProvisioningExecution` model with DB uniqueness, concurrent claim, failure retry, and sanitised failure details.
- RecordingStudio_users registration subscriber (`registration.completed.recording_studio_user`).
- Dummy host workspace provisioner.
- Named flow registry (`config.flow`) with user / workspace / subject scopes.
- `FlowRun` and `StepProgress` models, public flow API (`start`, `active_run`,
  `advance`, `back`, `skip`, `dismiss`, `reset`, `mark_viewed`).
- Row-lock concurrency, open-run unique partial index, definition versioning
  reconcile, and `ActiveSupport::Notifications` flow events.
- Dummy `/flows` and `/flow_runs/:id` demo pages for PR 2.
- Card shell, `RunComponent`, Flatpack `ControlsComponent` / `ProgressComponent`.
- Engine routes `/onboarding/runs/:uuid` with advance/back/skip/dismiss.
- Presentation modes (full-screen + embedded Turbo Frame), host form-step
  contract, Accessible-backed `authorize_run` (404 on denial), exit destinations.
- Dummy card layouts (wide welcome, form, centred complete) and host form endpoints.
- Soft RecordingStudioAdmin registration: onboarding section, flows/previews/runs/
  funnel/provisioning screens, widgets, reset/restart/retry resources.
- `preview`, `restart` public API; SQL funnel analytics over FlowRun/StepProgress.
- Dummy AdminRoot mount at `/admin` with Accessible-gated admin screens.

### Changed
- The registration subscriber listens to
  `registration.completed.recording_studio_user` for `:password`, `:oauth`,
  and `:otp`, and no longer subscribes to the OTP-only event.
- Dummy mounts RecordingStudio_users auth at `/users/sign_up` and `/users/sign_in`
  (`recording_studio_user_auth_for` + engine mount). Password and OAuth sign-up
  emit `registration.completed` from RS Users; Onboarding provisions from that
  event. Plain Devise registrations are skipped.
- Dummy Accessible pin `v0.10.1` → `v0.11.1` (role column string migration).
- Dummy and root GitHub tags: Recording Studio `v4.2.1` → `v4.2.2`,
  RecordingStudio_users `v0.15.0` → `v0.18.0` (OTP routes absent when OTP off),
  Metrics `v0.2.0`.
- Removed template residue: example capability, placeholder config, committed coverage output.

### Upgrade notes
- Optional: install RecordingStudio Terms & Conditions (`recording_studio_terms_and_conditions`
  `v0.9.0`) and Publishable (`v0.4.2`) for Agree-before-onboarding. No gemspec
  change — the engine auto-registers `config.before_onboarding` when the Terms
  constant is defined. Host start redirects should call
  `RecordingStudioOnboarding.before_onboarding_redirect_to` (see dummy
  `FlowsController`). Return path is Devise `store_location_for`, not a query param.
- Install RecordingStudio_users `>= 0.18.0` (dummy/root GitHub tag `v0.18.0`)
  and pin `recording_studio_metrics` `v0.2.0` from GitHub.
- Wire host auth with `recording_studio_user_auth_for :users` (skip Devise
  sessions/registrations/passwords) so RS Users emits
  `registration.completed.recording_studio_user`.
- Remove host workarounds that called `RecordingStudioOnboarding.provision` from
  Devise password or OmniAuth registration paths.
- If Accessible is still on `0.10.x`, bump to `0.11.x`, run
  `bin/rails generate recording_studio_accessible:migrations` and
  `bin/rails db:migrate` for the role-to-string change.
- Point host and dummy Gemfiles at Recording Studio `v4.2.2`.
- Run `bin/rails generate recording_studio_onboarding:migrations` and `bin/rails db:migrate`.
- Dummy also needs `bin/rails generate recording_studio_user:migrations`,
  `bin/rails generate recording_studio_attachable:migrations`, and `db:migrate`.
- Do not copy Users template residue such as `gem_template_pages` migrations.

## [0.2.3] - 2026-10-01

### Changed
- Dummy and root GitHub tags: Recording Studio `v4.2.0` → `v4.2.1`, Accessible `v0.9.1` → `v0.10.1`, Root Switchable `v0.5.0` → `v0.5.1`, FlatPack `v0.1.177` → `v0.1.196`.
- Root and dummy lockfiles refreshed to current releases, including Rails `8.1.4`. The gem test suite requires `minitest-mock` because Minitest 6 moved `Object#stub` out of minitest.
- Dummy `image_processing` constraint `~> 1.2` → `~> 2.2`. `ruby-vips` is a direct dependency with `require: false`, because image_processing 2 treats the processor as optional and the app should boot before libvips is installed.
- Dummy schema includes the Accessible 0.10 `recording_studio_access_invitations` table.

### Fixed
- Dummy Tailwind now scans the installed FlatPack components and Recording Studio views. `tailwindcss:build` links those engines under `test/dummy/vendor/engines`, because git gems are checked out as `bundler/gems/<name>-<rev>` and the old `vendor/bundle/**/flatpack/` glob never matched.
- Dummy layouts load `flat_pack/application` (component CSS such as `.fp-button`) on both the Devise layout and the Recording Studio default layout.
- Dummy importmap pins `flat_pack/tiptap` and `flat_pack/local_time`, matching the FlatPack install contract.

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v4.2.1`, Accessible `v0.10.1`, Root Switchable `v0.5.1`, and FlatPack `v0.1.196`.
- Run `bin/rails generate recording_studio_accessible:migrations`, then `bin/rails db:migrate`, to add access invitations.
- Rebuild Tailwind after the FlatPack tag bump: `bin/rails tailwindcss:build`.
- Hosts still on `gem "image_processing", "~> 1.2"` should move to `~> 2.2` and add `gem "ruby-vips"` (or `gem "mini_magick"`).

## [0.2.2] - 2026-09-11

### Changed
- Gemspec `recording_studio` floor `~> 4.1` → `~> 4.2` so copied addons match Accessible 0.7+.
- Dummy Accessible tag `v0.6.0` → `v0.9.1`; FlatPack tag `v0.1.133` → `v0.1.177`. Recording Studio stays `v4.2.0`; Root Switchable stays `v0.5.0`.
- Root `Gemfile.lock` Rails `8.1.1` → `8.1.3.1` (with `json` `2.21.2`, `mail` `2.9.1`, `nokogiri` `1.19.4`) to match the dummy host lock and Active Storage CVE-2026-66066.
- Extra Cloud Agent skills now come from the plugin catalog (`skill-sources.json`) instead of a hardcoded extra URL. A missing or invalid catalog is skipped so Recording Studio skills still fetch. Failures still warn and exit 0.
- Docs and pin tests no longer mention `recording_studio/v3.0.0`, FlatPack `v0.1.133`, or Accessible `v0.6.0`.

### Added
- After skills, the Cloud Agent fetch hook lists plugin `*.mdc` rules from `RecordingStudio_cursor_plugin` into `.cursor/rules/` (gitignored, not packaged). A missing rules directory warns and skips. Failures still exit 0.
- Cloud Agent skill-fetch hook so copied addons load Recording Studio skills at Build time. `.cursor/environment.json` names the environment `recording-studio-gem-template`. `install` is `.cursor/install.sh`, which runs `.cursor/fetch-skills.sh` after provisioning. `snapshot` is omitted on purpose so Builds run install instead of reusing a laptop Personal snapshot. The script lists `recording-studio-*` skill ids from the public GitHub contents API and writes each `SKILL.md` into `.cursor/skills/` (gitignored, not packaged). Failures warn and still exit 0.
- Dummy Accessible migration for `depends_on_recording_id` (Accessible 0.8+).

### Upgrade notes
- Bump addon gemspecs to `spec.add_dependency "recording_studio", "~> 4.2"`.
- Point host/dummy Gemfiles at Accessible `v0.9.1` and FlatPack `v0.1.177` (Recording Studio tag stays `v4.2.0`).
- Run `bin/rails generate recording_studio_accessible:migrations` then `bin/rails db:migrate`. Do not hand-edit Accessible tables.
- Rebuild Tailwind after the FlatPack tag bump: `bin/rails tailwindcss:build`.
- Align root gem-suite `Gemfile.lock` Rails to `8.1.3.1` if it is still on `8.1.1`.

## [0.2.1] - 2026-09-01

### Added
- Full Cloud Agent development environment. `.cursor/install.sh` now provisions the whole stack at Build time on Cursor's default image — Ruby (pinned by `.ruby-version`), PostgreSQL 16, gem dependencies for both the gem and the dummy host app, the seeded dummy database, and compiled Tailwind/FlatPack CSS — then runs the existing `.cursor/fetch-skills.sh`. `snapshot` stays omitted so Builds run `install` as before.
- `.cursor/start.sh` per-boot hook that starts PostgreSQL and waits for readiness.
- `.cursor/environment.json` now declares `start` plus `rails-server` and `tailwind-watch` terminals and exposes port 3000, so a fresh Cloud Agent boots straight into a running, signed-in-ready dummy app.

### Notes
- The install script is idempotent; running it against a warm machine reuses the existing Ruby, packages, and gems.
- No gem runtime code changed. `.cursor/` files are excluded from the packaged gem.

## [0.2.0] - 2026-08-21

New addons copied from this template are born on Recording Studio 4.x.

### Added
- Gemspec dependency `recording_studio`, `~> 4.1`
- Dummy host wiring for Accessible (`enable_capability(:accessible, on: Workspace)`) and an opt-in `RecordingStudio::Capabilities::Example.to` mixin. `.to` wraps core 4.2.0 `include_for` (not a fourth verb, and not a raw `enable_capability` / `set_capability_options` path). Installing the gem does not enable the mixin globally; only dummy Workspace opts in.
- `bin/rename_gem` leftover-identity rewrite/verification for README, homepage, and changelog URLs that still say `RecordingStudioOnboarding` or point at `bowerbird-app/recording_studio_onboarding`

### Changed
- Dummy GitHub tags: Recording Studio `v4.2.0`, Accessible `v0.6.0`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`
- Dummy authenticated layout is Recording Studio's default layout plus FlatPack CSS/JS; Devise keeps its own sign-in layout
- Dummy app security pins: Rails `8.1.3.1`, `json` `2.21.2`, `mail` `2.9.1`, Brakeman `8.0.6`
- Require `RecordingStudio::Hooks` and `RecordingStudio::Services::BaseService` from core instead of shipping copies

### Removed
- Copied `lib/recording_studio_onboarding/hooks.rb` and `lib/recording_studio_onboarding/services/base_service.rb`
- Product-shipped `ExampleService`
- Custom `flat_pack_sidebar` authenticated shell

### Upgrade notes
- Point dummy or host Gemfiles at Recording Studio `v4.2.0` (not `recording_studio/v3.0.0`)
- Add `spec.add_dependency "recording_studio", "~> 4.1"` to addon gemspecs
- Include `RecordingStudio::UsesDefaultLayout` (or set `layout "recording_studio/default_layout"`) for authenticated screens
- Delete any copied Hooks or BaseService files and require the core classes
- Keep recordable declarations; they are required, not a v3-only concern
- If Accessible is bundled, call `RecordingStudio.enable_capability(:accessible, on: Workspace)` (or your root type)

## [0.1.2] - 2026-07-21

### Changed
- Bumped the dummy app FlatPack dependency from `v0.1.33` to `v0.1.129`

## [0.1.1] - 2026-04-28

### Changed
- Bumped the dummy app FlatPack dependency from `0.1.2` to `0.1.33` and pinned it by tag in `test/dummy/Gemfile`

## [0.1.0] - 2025-12-04

### Added
- Initial release
- Rails mountable engine structure
- PostgreSQL with UUID primary keys support
- TailwindCSS v4 integration
- GitHub Codespaces devcontainer configuration
- Docker Compose setup with PostgreSQL and Redis
- Install generator for host applications
- Comprehensive README and documentation
- Basic test suite with Minitest

[Unreleased]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.13.2...HEAD
[0.13.2]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.13.1...v0.13.2
[0.13.1]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.12.2...v0.13.0
[0.12.2]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.12.1...v0.12.2
[0.12.1]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.10.0...v0.11.0
[0.8.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.7.4...v0.8.0
[0.7.4]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.7.3...v0.7.4
[0.7.3]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.7.2...v0.7.3
[0.7.2]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/bowerbird-app/recording_studio_onboarding/compare/v0.4.0...v0.5.0
[0.3.0]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.3.0
[0.2.3]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.2.3
[0.2.2]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.2.2
[0.2.1]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.2.1
[0.2.0]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.2.0
[0.1.2]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.1.2
[0.1.1]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.1.1
[0.1.0]: https://github.com/bowerbird-app/recording_studio_onboarding/releases/tag/v0.1.0
