import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

part 'legacy_routes.g.dart';

// The original `routes: [...]` tree, untouched by the extension.
@TypedGoRoute<LegacyRoute>(
  path: '/legacy',
  routes: [TypedGoRoute<LegacyItemRoute>(path: 'item/:id')],
)
class LegacyRoute extends GoRouteData with $LegacyRoute {
  const LegacyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('legacy');
}

class LegacyItemRoute extends GoRouteData with $LegacyItemRoute {
  const LegacyItemRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('legacy item $id');
}
