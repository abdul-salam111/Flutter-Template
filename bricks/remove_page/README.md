# remove_page

The inverse of `add_page` — permanently deletes a page (view,
viewmodel, binding) from an existing feature: its
`presentation/<screen>/` folder, and all the wiring `add_page` added —
the `route_names.dart` entry, the `routes.dart` route + imports, and the
feature's barrel-export lines.

Does **not** touch the feature's `data/`/`domain/` layer. To delete an
entire feature module, use `remove_feature` instead.

## Safety

- Requires `--confirm` (or answering "yes" to the interactive prompt) —
  without it, nothing is deleted; it only prints what *would* be deleted.
- Before deleting, scans the rest of `lib/` for any file outside the
  page's own folder that still references it, and warns about each one
  — those will need manual fixing afterward.

## Usage

```sh
mason make remove_page --feature_name auth --screen_name forgot_password --confirm
```

Or interactively:

```sh
mason make remove_page
```
