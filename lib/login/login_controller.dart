import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart' show DioException;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:newboiler_plate/login/login_screen.dart';
import 'package:newboiler_plate/utility/base_state.dart';
import 'package:newboiler_plate/utility/base_ui_state.dart';

abstract class LoginController
    extends BaseState<LoginScreen, LoginScreenUIState> {
  @override
  LoginScreenUIState uiState = LoginScreenUIState();

  @override
  HashMap<String, String> _getEmailValidationErrors(String email) {
    HashMap<String, String> errors = HashMap();
    if (email.isEmpty) {
      errors[LoginScreenUIState.userNameKey] = "Email address is required.";
    } else if (!RegExp(
      "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+.[a-zA-Z]{2,}\$",
    ).hasMatch(email)) {
      errors[LoginScreenUIState.userNameKey] = "Invalid email address.";
    }
    return errors;
  }

  HashMap<String, String> _getPasswordValidationErrors(String password) {
    HashMap<String, String> errors = HashMap();
    if (password.isEmpty) {
      errors[LoginScreenUIState.passwordKey] = "Password is required.";
    } else if (password.length < 6) {
      errors[LoginScreenUIState.passwordKey] =
          "Password must be at-least six characters long.";
    } else if (password.endsWith('a')) {
      errors[LoginScreenUIState.passwordKey] = "Password cant end in a.";
    }
    return errors;
  }
}

class LoginScreenUIState extends BaseUIState {
  static const passwordKey = "password";
  static const userNameKey = "mobile";

  final TextEditingController userNameController = TextEditingController()
    ..text = kDebugMode ? "" : "";
  final TextEditingController passwordController = TextEditingController()
    ..text = kDebugMode ? "" : "";

  final FocusNode usernameFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  bool isPasswordVisible = false;

  Map<String, String> formErrors = {};

  @override
  late List<ChangeNotifier> uiStateDisposables = [
    userNameController,
    passwordController,
    usernameFocusNode,
    passwordFocusNode,
  ];
}
