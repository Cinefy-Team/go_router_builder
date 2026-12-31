import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

part 'guard_routes.g.dart';

int exits = 0;

@TypedGoRoute<GuardRoute>(path: '/guard')
class GuardRoute extends GoRouteData with $GuardRoute {
  const GuardRoute();

  @override
  Future<bool> onExit(BuildContext context, GoRouterState state) async {
    exits++;
    return true;
  }

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('guard');
}

// Declares no onExit of its own: it inherits the parent's.
@ChildRoute('child')
class GuardChildRoute extends GuardRoute with $GuardChildRoute {
  const GuardChildRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('guard child');
}
