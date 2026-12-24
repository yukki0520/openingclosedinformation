# Lottery live display

This Flutter app provides a number editor and a large-format result display. On
wide screens it opens in display mode; use the top-right button to switch
between editing and display.

The editor supports ranks 1等 through 6等 and 特別賞, 1–10 numbers, trailing
digits of 1, 2, 3, 4, or 6 (5 is intentionally unavailable), and groups 01–200.

## Device synchronization

The repository is newly initialized and contains no existing backend or
service configuration. The app currently runs in a clearly labeled local
preview: changes appear in the display on that same app instance only. It does
not synchronize between an iPhone and iPad. To enable cross-device live
updates, configure a shared backend and provide a production implementation of
`LotteryResultRepository` that streams changes from the server and persists
edits there.

## Run

With Flutter installed, run `flutter pub get`, then `flutter run`. Run the
focused tests with `flutter test`.

The GitHub Pages workflow builds the web app and deploys it to
`https://yukki0520.github.io/openingclosedinformation/` after a push to `main`
or this feature branch.
