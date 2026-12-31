// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:typed_route_annotations/typed_route_annotations.dart';

import 'tab_shell_remote.dart';

mixin $RemoteFirstRoute {}

mixin $RemoteSecondRoute {}

@TypedGoRoute<RemoteFirstRoute>(path: '/first')
@InShell(RemoteShellRoute)
class RemoteFirstRoute extends GoRouteData with $RemoteFirstRoute {
  const RemoteFirstRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('first');
}

@TypedGoRoute<RemoteSecondRoute>(path: '/second')
@InShell(RemoteShellRoute)
class RemoteSecondRoute extends GoRouteData with $RemoteSecondRoute {
  const RemoteSecondRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Text('second');
}
