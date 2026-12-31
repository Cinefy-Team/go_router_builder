// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $UnmarkedTabRoute {}

@TypedTabShell<UnmarkedShellRoute>(tabs: [UnmarkedTabRoute])
class UnmarkedShellRoute extends StatefulShellRouteData {
  const UnmarkedShellRoute();
}

@TypedGoRoute<UnmarkedTabRoute>(path: '/unmarked')
class UnmarkedTabRoute extends GoRouteData with $UnmarkedTabRoute {
  const UnmarkedTabRoute();
}
