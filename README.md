# go_router_builder

A copy of [`go_router_builder`](https://github.com/flutter/packages/tree/main/packages/go_router_builder) 4.5.5 from `flutter/packages`, with a few additive changes. Code written for 4.5.5 generates the same output.

## What changed

* A route can take the parameters of the route it extends with `super`, so a child does not redeclare `movieId`.
* New annotations `@ChildRoute`, `@PathId` and `@ForwardTo`, in the small `typed_route_annotations` package, nest a route under the class it extends instead of listing it in `routes: [...]`.
* Clear build errors for a child route without a parent, a segment, or its own `build`.

The first commit is the original 4.5.5 package, the second one holds our changes, so `git diff` shows exactly what differs. See `packages/go_router_builder/README.md` ("Extensions in this fork") for usage.

## Layout

* `packages/go_router_builder`: the builder.
* `packages/typed_route_annotations`: the annotations and one small widget used at runtime.

## License

BSD-style, as the original: see `LICENSE` and `AUTHORS`.
