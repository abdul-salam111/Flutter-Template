# remove_screen

The inverse of `add_screen` — permanently deletes a screen (view,
viewmodel, binding) from an existing feature: its
`presentation/<screen>/` folder, and all the wiring `add_screen` added —
the `route_names.dart` entry, the `routes.dart` route + imports, and the
feature's barrel-export lines.

Does **not** touch the feature's `data/`/`domain/` layer. To delete an
entire feature module, use `remove_feature` instead.

## Safety

- Requires `--confirm` (or answering "yes" to the interactive prompt) —
  without it, nothing is deleted; it only prints what *would* be deleted.
- Before deleting, scans the rest of `lib/` for any file outside the
  screen's own folder that still references it, and warns about each one
  — those will need manual fixing afterward.

## Usage

```sh
mason make remove_screen --feature_name auth --screen_name forgot_password --confirm
```

Or interactively:

```sh
mason make remove_screen
```
