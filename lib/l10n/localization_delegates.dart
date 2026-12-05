import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'app_localizations.dart';

/// Written by hand because the generated `AppLocalizations.localizationsDelegates`
/// still points at the deprecated Material delegate from flutter_localizations.
/// With the material_ui package, widgets such as AppBar look up the delegate
/// that ships with material_ui, and Arabic crashes without it.
final appLocalizationsDelegates = [
  AppLocalizations.delegate,
  // Plural `delegates` = Material + Widgets + Cupertino.
  ...GlobalMaterialLocalizations.delegates,
];
