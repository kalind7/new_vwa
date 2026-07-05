import 'package:flutter/material.dart';

/// Global navigator key for push-notification deep links.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

NavigatorState? get appNavigator => appNavigatorKey.currentState;
