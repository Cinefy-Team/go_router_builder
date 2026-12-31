# Example

A small app that uses the fork the way a project would: child routes by `extends`, `@PathId` with `int` and with an extension type, inherited query parameters, `@ForwardTo`, an inherited `onExit`, `go_router_aggregator`, and an old `routes: [...]` tree next to them. Its widget tests run in the upstream sync workflow.

```
flutter pub get
dart run build_runner build -d
flutter test
```
