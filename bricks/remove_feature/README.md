# remove_feature

The inverse of `create_feature` — permanently deletes an entire feature
module: `lib/features/<name>/` and everything under it, plus the
`route_names.dart`/`routes.dart` wiring for **every screen it contains**,
not just the one screen `create_feature` originally generated.

It works this out by listing `lib/features/<name>/presentation/*/` —
each subfolder is one screen, whether it's the feature's original screen
or one added later via `add_screen` — and removing each one's routing
wiring before deleting the feature directory itself.

To delete just one screen from a feature that should otherwise stay, use
`remove_screen` instead.

## Safety

- Requires `--confirm` (or answering "yes" to the interactive prompt) —
  without it, nothing is deleted; it only prints what *would* be deleted.
- Before deleting, scans the rest of `lib/` for any file outside the
  feature's own folder that still references it, and warns about each
  one.

## Usage

```sh
mason make remove_feature --feature_name auth --confirm
```

Or interactively:

```sh
mason make remove_feature
```
