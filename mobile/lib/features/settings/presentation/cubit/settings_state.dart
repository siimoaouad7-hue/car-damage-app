import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

class SettingsState extends Equatable {
  const SettingsState({this.locale = const Locale('fr')});

  final Locale locale;

  @override
  List<Object> get props => [locale.languageCode];
}
