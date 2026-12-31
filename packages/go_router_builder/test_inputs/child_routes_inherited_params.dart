// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $MovieListRoute {}

mixin $MovieDetailsRoute {}

mixin $MovieActorsRoute {}

mixin $MovieActorRoute {}

mixin $MovieReviewsRoute {}

mixin $TopMoviesRoute {}

@TypedGoRoute<MovieListRoute>(path: '/movies')
class MovieListRoute extends GoRouteData with $MovieListRoute {
  const MovieListRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute()
class MovieDetailsRoute extends MovieListRoute with $MovieDetailsRoute {
  const MovieDetailsRoute({required this.movieId, this.sort});

  @PathId()
  final int movieId;

  final String? sort;
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute('actors')
class MovieActorsRoute extends MovieDetailsRoute with $MovieActorsRoute {
  const MovieActorsRoute({required super.movieId, super.sort});
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute()
class MovieActorRoute extends MovieActorsRoute with $MovieActorRoute {
  const MovieActorRoute({required super.movieId, required this.actorId});

  @PathId()
  final int actorId;
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute('reviews')
class MovieReviewsRoute extends MovieDetailsRoute with $MovieReviewsRoute {
  const MovieReviewsRoute({required super.movieId, this.page = 1});

  final int page;
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute('top')
class TopMoviesRoute extends MovieListRoute with $TopMoviesRoute {
  const TopMoviesRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}
