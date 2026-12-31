// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $ListedRoute {}

@TypedTabShell<LonelyShellRoute>(tabs: [ListedRoute])
class LonelyShellRoute extends StatefulShellRouteData {
  const LonelyShellRoute();
}

@TypedGoRoute<ListedRoute>(path: '/listed')
@InShell(LonelyShellRoute)
class ListedRoute extends GoRouteData with $ListedRoute {
  const ListedRoute();
}

@InShell(LonelyShellRoute)
class NoRouteTab extends GoRouteData {
  const NoRouteTab();
}
