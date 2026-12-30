# Helix 2.0

An independent, rootless-first Lock Screen customization project inspired by the feature set of the historical Helix tweak.

**Initial target:** iOS 15.6, Dopamine, ElleKit  
**Build system:** Theos + GitHub Actions  
**Editor direction:** Native-style Lock Screen long-press entry point  
**Widgets:** Historical Helix-inspired widgets plus original custom widgets

> This repository is a Phase 1 development skeleton. It does not yet alter the Lock Screen, install widgets, or implement Liquid Glass. The initial tweak only loads into SpringBoard and writes a diagnostic log. This lets us validate the build/package pipeline before adding private-API integrations.

## Phase 1 scope

- Rootless Theos package configuration.
- SpringBoard tweak target.
- Modular source layout for Core, Clock, Widgets, Wallpaper, Glass, Editor and Storage.
- GitHub Actions workflow to build a `.deb`.
- No changes to the device's Lock Screen yet.

## Requirements

- Theos
- iOS SDK (provided by the GitHub Actions workflow)
- `make`, `clang`, and `ldid`
- A jailbroken test device for later runtime testing

## Build locally

Install Theos and an iOS SDK, then run:

```sh
make package
```

The rootless package is written under `.theos/`.

## Build with GitHub Actions

1. Create a new GitHub repository named `Helix-2.0`.
2. Upload/push the contents of this folder to the repository root.
3. Open **Actions** and enable workflows if GitHub asks.
4. Run **Build Helix 2.0 (rootless)** from the Actions tab, or push a commit.
5. Download the `Helix-2.0-rootless-deb` artifact from the completed workflow.

Do not install a package on your daily-use device until we have reviewed the build output and added the actual feature implementation.

## Planned modules

| Module | Responsibility |
|---|---|
| `Core` | Lifecycle, feature flags and shared interfaces |
| `Clock` | Clock layout, typography, sizing and colors |
| `Widgets` | Widget registry, layout and rendering |
| `Wallpaper` | Profiles and wallpaper metadata |
| `Glass` | Blur, translucency, tint and highlights |
| `Editor` | Native-style editor presentation |
| `Storage` | Versioned preferences and profile persistence |

## Compatibility notes

- `iphoneos-arm` packages from older rootful jailbreaks are not interchangeable with rootless packages.
- ElleKit provides tweak injection, but it does not automatically satisfy every Debian package dependency named `mobilesubstrate`.
- A successful compile does not prove that a tweak is compatible with iOS 15.6. Runtime integration must be developed and tested separately.
- The historical Hyperixa `.deb` archive is treated as a feature reference only. This project does not include its binaries, assets, source, or proprietary implementation.

## Development rules

1. Keep each feature isolated behind a module interface.
2. Prefer public APIs where possible; isolate unavoidable private-API work.
3. Add a feature only after the baseline package builds and can be safely disabled.
4. Keep a recovery/disable mechanism for any future SpringBoard integration.
