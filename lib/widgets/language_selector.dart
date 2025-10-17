import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../models/language_option.dart';
import '../services/language_service.dart';
import '../providers/settings_provider.dart';

/// 🌍 Language Selector Widget
class LanguageSelector extends StatefulWidget {
  const LanguageSelector({super.key});
  
  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  List<LanguageOption> _languages = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }
  
  Future<void> _loadLanguages() async {
    try {
      final languages = await LanguageService().getSupportedLanguages();
      if (mounted) {
        setState(() {
          _languages = languages;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading languages: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  Future<void> _changeLanguage(String code) async {
    try {
      // 1. Change in-app language immediately
      await context.setLocale(Locale(code));
      
      // 2. Save to settings & backend
      if (mounted) {
        final provider = Provider.of<SettingsProvider>(context, listen: false);
        await provider.updateLanguage(code);
      }
      
      // 3. Show success message
      if (mounted) {
        final language = _languages.firstWhere((l) => l.code == code);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Language changed to ${language.nativeName}'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error changing language: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to change language: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    if (_languages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('No languages available'),
        ),
      );
    }
    
    final currentLang = context.locale.languageCode;
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _languages.length,
      itemBuilder: (context, index) {
        final lang = _languages[index];
        final isSelected = currentLang == lang.code;
        
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
          color: isSelected 
              ? Theme.of(context).primaryColor.withOpacity(0.2)
              : Theme.of(context).cardColor,
          child: ListTile(
            leading: Text(
              lang.flag,
              style: const TextStyle(fontSize: 32),
            ),
            title: Text(
              lang.nativeName,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Theme.of(context).primaryColor : null,
              ),
            ),
            subtitle: Text(
              lang.name,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: Theme.of(context).primaryColor)
                : const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: isSelected ? null : () => _changeLanguage(lang.code),
          ),
        );
      },
    );
  }
}






