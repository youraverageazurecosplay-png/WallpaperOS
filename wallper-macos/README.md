# wallper-macos

A native macOS animated wallpaper app scaffold that is much closer to a real desktop wallpaper product now.

## What it includes

- Five built-in animated wallpapers drawn in code
- Desktop-level windows across all displays
- Local video wallpaper import
- Download wallpapers from remote video URLs into a local library
- Menu bar controls
- Launch-at-login support via a LaunchAgent
- Premium gating and StoreKit-ready subscription plumbing

## Built-in animated wallpapers

- `Aurora Drift`
- `Solar Coast`
- `Eclipse Bloom`
- `Velvet Nebula`
- `Monsoon Glass`

## Main files

- [Package.swift](/workspaces/codespaces-blank/wallper-macos/Package.swift)
- [AppDelegate.swift](/workspaces/codespaces-blank/wallper-macos/Sources/AppDelegate.swift)
- [WallpaperView.swift](/workspaces/codespaces-blank/wallper-macos/Sources/WallpaperView.swift)
- [WallpaperStore.swift](/workspaces/codespaces-blank/wallper-macos/Sources/WallpaperStore.swift)
- [PremiumManager.swift](/workspaces/codespaces-blank/wallper-macos/Sources/PremiumManager.swift)
- [LaunchAtLoginManager.swift](/workspaces/codespaces-blank/wallper-macos/Sources/LaunchAtLoginManager.swift)

## Build on a Mac

```bash
cd wallper-macos
swift run
```

Or open the package folder in Xcode and run the `WallperMacOS` target.

## Notes

- Imported and downloaded wallpapers are stored in `~/Library/Application Support/WallperMacOS/Wallpapers/`.
- The premium purchase flow falls back to a local unlock in non-App-Store development runs so the UX can still be tested.
- This container does not have `swift` or `xcodebuild`, so I could not compile the macOS app here.
