# What this fork changes

Everything here is additive: code written for the upstream version generates the same output. The notes live in this file, and not in the package's `CHANGELOG.md` and `README.md`, so a new upstream release merges without conflicts there.

* A route can take the parameters of the route it extends with `super`, so a child does not redeclare `movieId`. Field lookup includes inherited fields (path, query, `$extra` and parameter codecs).
* New `@ChildRoute`, `@PathId` and `@ForwardTo` annotations, in the `typed_route_annotations` package. A class that extends an annotated route is nested under it, with a static segment (`@ChildRoute('actors')`) or a segment taken from the `@PathId` field (`@ChildRoute()`), so the `routes: [...]` list is optional. Existing `@TypedGoRoute` trees with `routes: [...]` keep working next to this form.
* `@ForwardTo(Child)` on a parent without a screen redirects its own address to `Child`. The children of that parent do not inherit the redirect.
* Back on the `@ForwardTo` target leaves the flow without a `PopScope` in the screen: it goes to the page under the parent, or closes the app when there is none. A target opened by `push` over another screen returns to it, any other child opened by a link goes back to the target, and a `PopScope` of the screen itself still wins. A target that overrides `buildPage` instead of `build` does not get this.
* `@TypedTabShell<Shell>(tabs: [A, B])` on a `StatefulShellRouteData` class and `@InShell(Shell)` on each `@TypedGoRoute` class that is a tab. The shell lists its tabs in the order of the bar, and each tab keeps its own path, its `@ChildRoute` children and its own routes file, in any library (a feature of its own). The generator builds the shell with one branch per tab, referring to the `$aRoute` getter that the tab's library generates, and keeps that getter out of the tab's own `$appRoutes`. No `TypedStatefulShellBranch` classes or `branches: [...]` list are written. Build errors for a shell without tabs, a shell class that is not a `StatefulShellRouteData`, a listed tab not marked `@InShell` for that shell, a `@InShell` tab that its shell does not list, `@InShell` naming something that is not a `@TypedTabShell`, `@InShell` without `@TypedGoRoute`, and `@InShell` on a `@ChildRoute`.
* Clear build errors for a `@ChildRoute` without a parent route, without a segment or `@PathId`, with both, with two `@PathId`, or without its own `build`.

## Usage

```dart
@TypedGoRoute<MovieListRoute>(path: '/movies')
class MovieListRoute extends GoRouteData with $MovieListRoute { /* ... */ }

@ChildRoute()
class MovieDetailsRoute extends MovieListRoute with $MovieDetailsRoute {
  const MovieDetailsRoute({required this.movieId});

  @PathId()
  final int movieId; // becomes /movies/:movieId

  /* build */
}

@ChildRoute('actors')
class MovieActorsRoute extends MovieDetailsRoute with $MovieActorsRoute {
  const MovieActorsRoute({required super.movieId}); // no field, no ':movieId'

  /* build */
}
```

* Every child declares its own `build` or `buildPage`.
* Parent and children live in the same library (`part` files count), because the builder runs per library.

## Keeping up with upstream

A weekly workflow compares the latest `go_router_builder` on pub.dev with `UPSTREAM_VERSION`. The `upstream` branch holds the pure original of each release; the workflow merges it into `update/<version>`, runs the official suite, ours and the example, and opens a pull request, or an issue when something fails. It never merges by itself.
