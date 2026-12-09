# Mic Switcher

**Your Mac always uses the microphone you'd pick.**

Mic Switcher is a small menu bar app that keeps macOS's input device set to the best microphone
that's plugged in. You rank your mics once; whenever one connects or disconnects, Mic Switcher
switches to the highest-ranked one that's available. No more joining a call on your AirPods' mic
when your USB mic is right there.

## What it does

- **A priority list.** Drag your microphones into order. The highest one that's connected becomes
  the input. Devices it hasn't seen before go to the bottom; ones that aren't connected can be
  forgotten.
- **Undoes macOS's own switching.** When you connect AirPods or another headset, macOS often makes
  it the input on its own. If that happens within a few seconds of a device connecting, Mic
  Switcher switches back to your top choice.
- **Respects manual picks.** Choose a mic from the menu (or in System Settings) and Mic Switcher
  leaves it alone until the next time a device connects or disconnects.
- **Lives in the menu bar.** No Dock icon. It turns on Open at Login the first time it runs; turn
  that off from its menu.

## Install

Requires macOS 13 or newer on Apple silicon.

```sh
brew install --cask ryanmiville/tap/mic-switcher
```

Update with `brew upgrade --cask ryanmiville/tap/mic-switcher`.

## Use

Click the microphone icon in the menu bar:

- **Input:** the current input device.
- **Device list:** every connected input, highest priority first. Click one to use it now.
- **Auto-Switch:** turn automatic switching on or off.
- **Priority Order…:** drag devices to reorder them. A green dot means connected.
- **Open at Login:** start Mic Switcher when you log in.

## Build from source

Needs Xcode (Swift 5.9 or newer).

```sh
scripts/install
```

builds the app, copies it to `~/Applications` and opens it. `scripts/bundle` only builds it, into
`.build/bundle/`. Use either the cask or `scripts/install`, not both: the two copies share a bundle
identifier.

## Releases

Every push to `main` that passes the Verify workflow is built and published as a GitHub release by
`.github/workflows/release.yml` (`scripts/package`: `MicSwitcher.zip` and `release.json`, tag
`v<VERSION>-<run>`). The cask in
[ryanmiville/homebrew-tap](https://github.com/ryanmiville/homebrew-tap) follows the newest release.
Bump `VERSION` for a change worth a new version number.
