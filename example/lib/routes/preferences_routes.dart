import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

part 'preferences_routes.g.dart';

@TypedGoRoute<PreferencesRoute>(path: '/preferences')
@ForwardTo(PreferencesFormatsRoute)
class PreferencesRoute extends GoRouteData with $PreferencesRoute {
  const PreferencesRoute();
}

@ChildRoute('formats')
class PreferencesFormatsRoute extends PreferencesRoute with $PreferencesFormatsRoute {
  const PreferencesFormatsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('formats');
}

@ChildRoute('genres')
class PreferencesGenresRoute extends PreferencesRoute with $PreferencesGenresRoute {
  const PreferencesGenresRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('genres');
}
