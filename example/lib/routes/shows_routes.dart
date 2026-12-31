import 'package:example_app/ids.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

part 'shows_routes.g.dart';

@TypedGoRoute<ShowListRoute>(path: '/shows')
class ShowListRoute extends GoRouteData with $ShowListRoute {
  const ShowListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('show list');
}

@ChildRoute()
class ShowRoute extends ShowListRoute with $ShowRoute {
  const ShowRoute({required this.showId});

  @PathId()
  final ShowId showId;

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('show ${showId.value}');
}

@ChildRoute('seasons')
class ShowSeasonsRoute extends ShowRoute with $ShowSeasonsRoute {
  const ShowSeasonsRoute({required super.showId});

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('seasons ${showId.value}');
}
