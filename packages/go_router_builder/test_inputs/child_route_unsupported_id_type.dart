// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $RootRoute {}

mixin $WhenRoute {}

@TypedGoRoute<RootRoute>(path: '/r')
class RootRoute extends GoRouteData with $RootRoute {
  const RootRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}

@ChildRoute()
class WhenRoute extends RootRoute with $WhenRoute {
  const WhenRoute({required this.at});

  @PathId()
  final Object at;
  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('x');
}
