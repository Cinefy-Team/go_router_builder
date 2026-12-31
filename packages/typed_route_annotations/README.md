# typed_route_annotations

Annotations for the extended `go_router_builder` in this repository:

* `@ChildRoute` nests a route class under the class it extends.
* `@PathId` marks the field that becomes the `:field` path segment.
* `@ForwardTo` marks a parent without a screen that opens its first child.

`ForwardWhenRevealed` is the page a `@ForwardTo` parent shows under its children, and
`ForwardTarget` gives its first screen the back rule. Generated code uses both.
See the `go_router_builder` README for usage.
