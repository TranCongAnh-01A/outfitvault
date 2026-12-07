import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// The app is Vietnamese only (UX2-09): Material/Cupertino texts such as the
/// text-selection toolbar (Cắt / Sao chép / Dán), tooltips and accessibility
/// labels follow it, whatever language the phone is set to.
const appLocale = Locale('vi');
const appSupportedLocales = [appLocale];
const appLocalizationsDelegates = <LocalizationsDelegate<Object>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
