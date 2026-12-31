// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $ShowListRoute {}

mixin $ShowRoute {}

mixin $ShowSeasonsRoute {}

extension type const ShowId(int value) {}

@TypedGoRoute<ShowListRoute>(path: '/shows')
class ShowListRoute extends GoRouteData with $ShowListRoute {
  const ShowListRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute()
class ShowRoute extends ShowListRoute with $ShowRoute {
  const ShowRoute({required this.showId});

  @PathId()
  final ShowId showId;
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute('seasons')
class ShowSeasonsRoute extends ShowRoute with $ShowSeasonsRoute {
  const ShowSeasonsRoute({required super.showId});
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}
