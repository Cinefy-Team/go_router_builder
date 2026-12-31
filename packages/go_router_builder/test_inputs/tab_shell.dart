// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $FeedRoute {}

mixin $SearchRoute {}

mixin $SearchDetailsRoute {}

@TypedTabShell<HomeRoute>(tabs: [FeedRoute, SearchRoute])
class HomeRoute extends StatefulShellRouteData {
  const HomeRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) =>
      navigationShell;
}

@TypedGoRoute<FeedRoute>(path: '/feed')
@InShell(HomeRoute)
class FeedRoute extends GoRouteData with $FeedRoute {
  const FeedRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('feed');
}

@TypedGoRoute<SearchRoute>(path: '/search')
@InShell(HomeRoute)
class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('search');
}

@ChildRoute('details')
class SearchDetailsRoute extends SearchRoute with $SearchDetailsRoute {
  const SearchDetailsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('details');
}
