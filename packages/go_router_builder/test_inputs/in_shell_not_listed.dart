// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

mixin $ForgottenTabRoute {}

@TypedTabShell<ForgetfulShellRoute>(tabs: [ListedTabRoute])
class ForgetfulShellRoute extends StatefulShellRouteData {
  const ForgetfulShellRoute();
}

mixin $ListedTabRoute {}

@TypedGoRoute<ListedTabRoute>(path: '/listed')
@InShell(ForgetfulShellRoute)
class ListedTabRoute extends GoRouteData with $ListedTabRoute {
  const ListedTabRoute();
}

@TypedGoRoute<ForgottenTabRoute>(path: '/forgotten')
@InShell(ForgetfulShellRoute)
class ForgottenTabRoute extends GoRouteData with $ForgottenTabRoute {
  const ForgottenTabRoute();
}
