# KeyRef

A macOS overlay for quickly referencing keybindings. Activate it with a global hotkey to see a cheatsheet grid of essential shortcuts, browse by category, or fuzzy-search across all bindings.

## Requirements

- macOS 14+
- Swift 5.9+

## Install

```bash
make install
```

This builds a release binary, bundles it as `KeyRef.app`, and copies it to `~/Applications/`.

## Run (development)

```bash
swift run
```

## Rebuild after changes

```bash
killall KeyRef
make install
```

Then relaunch from `~/Applications/KeyRef.app`.

## Other commands

```bash
make build    # release build only
make bundle   # build + create .app bundle
make clean    # remove build artifacts
```

## Custom profiles

Drop a `.json` profile into `~/.config/keyref/profiles/` and it will be picked up automatically. See `Sources/KeyRef/Data/profiles/zed-vim.json` for the schema.
