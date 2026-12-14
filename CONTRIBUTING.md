# Contributing to Todelora for Mac

Thank you for your interest. This repository is public so that you can read, build and test the Mac client.
**Pull requests from outside the team are not accepted at the moment.** Bug reports and feature suggestions are
welcome as issues (use the forms under *New issue*); please discuss a proposal in an issue before investing time in a
patch. Security problems go through [SECURITY.md](SECURITY.md), never a public issue.

## Scope

- **To-do is the product.** My Day, Planned, lists, tasks, reminders, tags, Cloud Sync and shared lists come first.
  Calendar, Contacts and the optional Notes module are desktop extras of the Mac app; Mail is not available on Apple
  yet. The iPhone app ([todelora/ios](https://github.com/todelora/ios)) shows no standalone Notes or Mail.
- **Development and test version only.** Builds talk to the DEV services (signed discovery on `todelora.dev`) or a
  loopback backend, never to production; `scripts/check-environment.sh` fails a bundle that contains a production
  endpoint. Nothing here is submitted to the App Store.

## Build and test

Requirements: macOS 14+ and the Xcode Command Line Tools (Swift 6). Xcode is not needed for the app or the unit tests.
Details: [docs/DEV-SETUP.md](docs/DEV-SETUP.md) and [docs/TESTING.md](docs/TESTING.md).

```sh
swift build && swift run HeyGendaMac          # run the app (HEYGENDA_FIXTURES=1 for synthetic data)
cd HeyGendaKit && swift test                  # unit tests (Swift Testing)
scripts/build-app.sh release                  # build/Todelora Dev.app, then:
scripts/check-environment.sh "build/Todelora Dev.app"
```

The XCUITests and the screenshot comparison run in CI only (GitHub-hosted macOS runners).

## UI quality gate

Install the hooks once with `git config core.hooksPath .githooks`. Stage your change and run
`python3 -I tools/quality_gate.py`: it runs the gate's self-tests, the design lint, the brand checks, the Mac build and
the HeyGendaKit tests on exactly the staged tree. The pre-commit and pre-push hooks refuse a UI-affecting commit
without a passing report for that tree. Never bypass them with `--no-verify`.

Also keep these clean before pushing: `python3 -I scripts/legacy_brand_scan.py` (the product name is Todelora) and
the relative links in Markdown (checked by the `docs-links` CI job).

## Screenshots

The committed screenshots in `docs/screenshots/macos` are the reviewed visual baselines. To change them, push to a
`candidates/<name>` branch: CI generates the set on its runner and commits it back to that branch. Look at every
changed image at real size in both themes, then bring the change and the reviewed images to `main` together, naming
in the commit message which images changed and why. See [docs/TESTING.md](docs/TESTING.md#ui-quality-gate-al1-spec-0014).

## Shared code (HeyGendaKit)

`HeyGendaKit/` is canonical in this repository and mirrored byte for byte into todelora/ios. Change it here only,
then mirror it into a sibling clone and commit there too:

```sh
scripts/sync-kit.sh ../ios && scripts/kit-hash.sh
```

The iPhone CI fails when the two copies differ.

## Commits

- One logical change per commit; an imperative subject line (for example "Keep the sidebar width across restarts"),
  a blank line, and a body that says what changed and why, with the tests you ran.
- No credentials, tokens, real personal data or task content in code, fixtures, screenshots or logs; use the
  synthetic fixtures. `gitleaks` runs on every push.
- Update [docs/FEATURE-MAP.md](docs/FEATURE-MAP.md) and [docs/DELIVERY-NOTES.md](docs/DELIVERY-NOTES.md) when a
  feature's status or evidence changes.
