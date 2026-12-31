import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

part 'movies_routes.g.dart';

@TypedGoRoute<MovieListRoute>(path: '/movies')
class MovieListRoute extends GoRouteData with $MovieListRoute {
  const MovieListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('movie list');
}

@ChildRoute()
class MovieDetailsRoute extends MovieListRoute with $MovieDetailsRoute {
  const MovieDetailsRoute({required this.movieId, this.sort});

  @PathId()
  final int movieId;

  final String? sort;

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('details $movieId');
}

@ChildRoute('actors')
class MovieActorsRoute extends MovieDetailsRoute with $MovieActorsRoute {
  const MovieActorsRoute({required super.movieId});

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('actors $movieId');
}

@ChildRoute()
class MovieActorRoute extends MovieActorsRoute with $MovieActorRoute {
  const MovieActorRoute({required super.movieId, required this.actorId});

  @PathId()
  final int actorId;

  @override
  Widget build(BuildContext context, GoRouterState state) => Text('actor $movieId/$actorId');
}

@ChildRoute('details')
class MovieActorDetailsRoute extends MovieActorRoute with $MovieActorDetailsRoute {
  const MovieActorDetailsRoute({required super.movieId, required super.actorId});

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      Text('actor details $movieId/$actorId');
}

@ChildRoute('reviews')
class MovieReviewsRoute extends MovieDetailsRoute with $MovieReviewsRoute {
  const MovieReviewsRoute({required super.movieId, this.page = 1, super.sort});

  final int page;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      Text('reviews $movieId p$page sort=$sort');
}

// A static segment next to a parameter sibling, declared after it.
@ChildRoute('top')
class TopMoviesRoute extends MovieListRoute with $TopMoviesRoute {
  const TopMoviesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('top movies');
}
