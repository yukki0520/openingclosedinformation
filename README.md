# Lottery live display

This Flutter app provides a number editor and a large-format result display. On
wide screens it opens in display mode; use the top-right button to switch
between editing and display.

The editor supports ranks 1等 through 6等 and 特別賞, 1–10 numbers, trailing
digits of 1, 2, 3, 4, or 6 (5 is intentionally unavailable), and lottery ticket
groups 01–200, only the group's final digit (0–9), or no group.

## Device synchronization

Drafts and saved history are persisted in the current browser. The history
screen lists all saved results and lets you delete one record or clear the
history. This browser-local preview does not synchronize between an iPhone and
iPad; cross-device live updates still require a configured shared backend.

## Run

With Flutter installed, run `flutter pub get`, then `flutter run`. Run the
focused tests with `flutter test`.

The GitHub Pages workflow builds the web app and deploys it to
`https://yukki0520.github.io/openingclosedinformation/` after a push to `main`
or this feature branch.
