// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $RootTabRoute {}

mixin $ChildTabRoute {}

@TypedTabShell<ChildShellRoute>(tabs: [RootTabRoute])
class ChildShellRoute extends StatefulShellRouteData {
  const ChildShellRoute();
}

@TypedGoRoute<RootTabRoute>(path: '/root')
@InShell(ChildShellRoute)
class RootTabRoute extends GoRouteData with $RootTabRoute {
  const RootTabRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('root');
}

@ChildRoute('child')
@InShell(ChildShellRoute)
class ChildTabRoute extends RootTabRoute with $ChildTabRoute {
  const ChildTabRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('child');
}
