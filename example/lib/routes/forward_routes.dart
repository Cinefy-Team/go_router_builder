import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

part 'forward_routes.g.dart';

/// A flow without a parent screen, nested under a real screen.
@TypedGoRoute<HubRoute>(path: '/hub')
class HubRoute extends GoRouteData with $HubRoute {
  const HubRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('hub');
}

@ChildRoute('flow')
@ForwardTo(FlowFirstRoute)
class FlowRoute extends HubRoute with $FlowRoute {
  const FlowRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ForwardWhenRevealed(const FlowFirstRoute().location);
}

@ChildRoute('first')
class FlowFirstRoute extends FlowRoute with $FlowFirstRoute {
  const FlowFirstRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('first');
}

@ChildRoute('detail')
class FlowDetailRoute extends FlowFirstRoute with $FlowDetailRoute {
  const FlowDetailRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('detail');
}

/// Whether the locked screen blocks back by itself.
bool locked = false;

@TypedGoRoute<LockRoute>(path: '/lock')
@ForwardTo(LockScreenRoute)
class LockRoute extends GoRouteData with $LockRoute {
  const LockRoute();
}

@ChildRoute('screen')
class LockScreenRoute extends LockRoute with $LockScreenRoute {
  const LockScreenRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PopScope(canPop: !locked, child: const Text('lock'));
}
