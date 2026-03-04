import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> rootNavKey = GlobalKey<NavigatorState>();

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();
String? currentRouteName;