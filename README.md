<p align="center"><img src="docs/images/todelora-symbol-512.png" alt="Todelora logo" width="128"></p>

# Todelora for Mac (DEV)

[![ci](https://github.com/todelora/macos/actions/workflows/ci.yml/badge.svg)](https://github.com/todelora/macos/actions/workflows/ci.yml)

Native macOS client of Todelora with the layout of the Windows app: To-do, Calendar, Contacts, Search, Tags,
Settings and Plan for me, local first with optional Cloud Sync. Notes (the shared rich editor) and Mail are optional
modules: off on a new install, chosen on the welcome screen or in Settings → Features. **Development and test version
only**: no production deployment, no App Store.

![My Day](docs/screenshots/macos/dark/my-day.png)

| | |
| --- | --- |
| ![Notes](docs/screenshots/macos/light/notes-editor-table-picture.png) | ![Calendar](docs/screenshots/macos/dark/calendar-month.png) |

## Status

Implemented and tested: see [docs/FEATURE-MAP.md](docs/FEATURE-MAP.md) (parity with Windows and Android) and
[docs/DELIVERY-NOTES.md](docs/DELIVERY-NOTES.md) (evidence, gaps and blockers). Mail, mail rules and provider accounts
are not available on Apple yet (owner decision required).

Production build (D-041, `todelora.com`): see [docs/DEV-SETUP.md](docs/DEV-SETUP.md#production-build-d-041); the
bundle identifier, signing and publishing are the owner's.

## Quick start

```sh
swift build && swift run HeyGendaMac               # or: scripts/build-app.sh && open "build/Todelora Dev.app"
HEYGENDA_FIXTURES=1 swift run HeyGendaMac          # try it on synthetic data
cd HeyGendaKit && swift test                       # unit tests
```

Requirements: macOS 14+, Swift 6 toolchain (Command Line Tools are enough). Details: [docs/DEV-SETUP.md](docs/DEV-SETUP.md).

## Documentation

[Architecture](docs/ARCHITECTURE.md) · [Feature map](docs/FEATURE-MAP.md) · [UI design](docs/UI-DESIGN.md) ·
[Development setup](docs/DEV-SETUP.md) · [Testing](docs/TESTING.md) · [Delivery notes](docs/DELIVERY-NOTES.md) ·
[Screenshots](docs/SCREENSHOTS.md) · [Client requirements](docs/CLIENT-REQUIREMENTS.md) ·
[App Store listing draft](docs/store/LISTING.md)

## Shared code

`HeyGendaKit/` (core and shared SwiftUI) is the canonical copy and is mirrored unchanged into
[todelora/ios](https://github.com/todelora/ios) (`scripts/sync-kit.sh`).

## Related repositories

[todelora/ios](https://github.com/todelora/ios) · [heygenda-windows](https://github.com/todelora/windows) (reference client) ·
[heygenda-android](https://github.com/todelora/android) · [heygenda-backend](https://github.com/todelora/backend) (API and contract) ·
[heygenda-www](https://github.com/todelora/www)

## Contributing and security

Build, test and commit rules: [CONTRIBUTING.md](CONTRIBUTING.md) (bug reports and suggestions are welcome as issues;
outside pull requests are not accepted at the moment). Report vulnerabilities privately: [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
