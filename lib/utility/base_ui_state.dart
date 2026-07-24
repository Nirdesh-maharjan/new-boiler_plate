import 'package:flutter/material.dart';

abstract class BaseUIState {
  abstract List<ChangeNotifier> uiStateDisposables;
}
