import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class LocaleProvider extends ChangeNotifier {
  final StorageService _storageService;
  late String _languageCode; // 'fr', 'en', 'system'

  LocaleProvider(this._storageService) {
    _languageCode = _storageService.loadLanguageCode();
  }

  String get languageCode => _languageCode;

  Locale getLocale(BuildContext context) {
    if (_languageCode == 'fr') return const Locale('fr');
    if (_languageCode == 'en') return const Locale('en');

    final systemLocale = View.of(context).platformDispatcher.locale;
    if (systemLocale.languageCode.toLowerCase().startsWith('fr')) {
      return const Locale('fr');
    }
    return const Locale('en');
  }

  String get activeLanguageCode {
    if (_languageCode == 'fr' || _languageCode == 'en') return _languageCode;
    final systemLang = WidgetsBinding.instance.platformDispatcher.locale.languageCode.toLowerCase();
    return systemLang.startsWith('fr') ? 'fr' : 'en';
  }

  Future<void> setLanguageCode(String code) async {
    _languageCode = code;
    await _storageService.saveLanguageCode(code);
    notifyListeners();
  }
}
