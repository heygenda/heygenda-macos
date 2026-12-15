# Development setup (Mac app)

Requirements: macOS 14 or later with the Xcode Command Line Tools (Swift 6.0+). Xcode is optional for the Mac app.

```sh
git clone git@github.com:todelora/macos.git && cd macos
swift build                          # debug build of the app and HeyGendaKit (fetches GRDB 7.5.0)
swift run HeyGendaMac                # run without bundling (resources load from the build folder)
scripts/build-app.sh                 # build/Todelora Dev.app (release, sandboxed, ad-hoc signed) and a zip
open "build/Todelora Dev.app"
```

Fixtures instead of your data: `HEYGENDA_FIXTURES=1 swift run HeyGendaMac` (synthetic data in a temporary folder,
fixed clock, in-memory secrets). Other launch variables: `HEYGENDA_THEME=light|dark`, `HEYGENDA_MODULE=todo|notes|…`,
`HEYGENDA_SELECT=<task or note title>`.

## Cloud (DEV)

The app is fully usable without an account. Sign-in uses the signed DEV discovery (`config.todelora.dev`, key
`dev-2026-1`) and is offered under Settings → Account & Cloud. To use a local backend instead:

```sh
HEYGENDA_API_BASE_URL=http://127.0.0.1:18080 swift run HeyGendaMac
```

Only loopback addresses and `*.todelora.dev` API hosts (and the former `*.heygenda.dev` and `*.alondra1.dev`) are accepted. Codes from the devserver are in `<dir>/codes.json`.
Never put credentials in `.env` or the repository; tokens are stored in the login Keychain
(service `com.alondra1.mac.dev`). Local data: `~/Library/Containers/com.alondra1.mac.dev/Data/Library/Application
Support/Alondra1 Dev` (sandboxed build) or `~/Library/Application Support/Alondra1 Dev` (`swift run`).

## Production build (D-041)

The same app can be built for production on `todelora.com` (AL1-SPEC-0022 "Native", D-041). Nothing here publishes,
signs with a Developer ID, notarises or uploads: publishing is the owner's alone (D-024), and there is no store
submission.

```sh
TODELORA_ENVIRONMENT=prod PROD_BUNDLE_ID=<owner's bundle identifier> scripts/build-app.sh release
scripts/check-environment.sh build/Todelora.app prod
```

- Output `build/Todelora.app` and `build/Todelora-macOS.zip`: name "Todelora", no Dev badge and no "Development build"
  note, `HeyGendaEnvironment=prod`, ad-hoc signature only.
- The environment comes from the bundle's `HeyGendaEnvironment` key (`dev` or `prod`; anything else is treated as dev,
  never prod). The binary is compiled with `-DTODELORA_PROD` (in `.build-prod/`, separate from the DEV build) and
  carries only the prod discovery signer `prod-2026-1` and `config.todelora.com` / `config2.todelora.com`; the DEV
  binary carries only the Dev ones. A binary asked for the environment it was not built for has no keys and no cloud.
- Prod never accepts a fixed API address (`HEYGENDA_API_BASE_URL`, `HeyGendaAPIBaseURL`) or a Dev API host; the
  App Store sandbox switch (`HEYGENDA_STORE_BILLING`) stays DEV-only; legal links go to `https://todelora.com`
  (privacy/terms/legal); the Web join links opened by the app are `https://app.todelora.com/shared/join#…`; there is
  no feedback link yet (as Android's prod flavor).
- Keychain service and data: the production bundle identifier, folder `Application Support/Todelora` inside its own
  sandbox container. The DEV app keeps `com.alondra1.mac.dev` and `Alondra1 Dev`.
- `scripts/check-environment.sh … prod` fails the bundle if it contains a Dev config/API host or the Dev signer key,
  lacks the prod sources or key, or has a DEV bundle identifier (mirrors Android's check).

Owner inputs, required before a production build is distributed:

| Input | Status |
| --- | --- |
| Production bundle identifier (`PROD_BUNDLE_ID`) | Owner's decision (AL1-SPEC-0028 R06: choose the final name before creating listings). No default: the build refuses to run without it |
| Developer ID / App Store signing team and certificates | Owner's; not in this repository |
| Notarisation, App Store Connect listing, release | Owner's (D-024); not done by any script here |

## Shared package

`HeyGendaKit/` is the canonical copy. After changing it, mirror it into a sibling todelora/ios clone and commit
there too:

```sh
scripts/sync-kit.sh ../ios && scripts/kit-hash.sh
```

The notes editor bundle in `HeyGendaKit/Sources/HeyGendaUI/Resources/notes-editor` comes from heygenda-backend
`contract/notes-editor` (same bytes as Android's copy; see its `manifest.json`). Contract fixtures in
`HeyGendaKit/Tests/HeyGendaKitTests/Fixtures` are copies of heygenda-backend `contract/fixtures/todo-v1` and
heygenda-infra `discovery/tests/fixtures`.
