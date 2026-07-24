import 'package:flutter/material.dart';
import 'package:newboiler_plate/utility/base_ui_state.dart';

abstract class BaseState<T extends StatefulWidget, Y extends BaseUIState?>
    extends State<T> {}
