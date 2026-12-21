import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreConfig {
  final String name;
  final String? logoUrl;
  final Color primaryColor;
  final String currency;
  final bool onboardingEnabled;
  final String supportEmail;
  final String supportPhone;

  const StoreConfig({
    this.name = 'متجري',
    this.logoUrl,
    this.primaryColor = const Color(0xFF7B61FF),
    this.currency = 'SAR',
    this.onboardingEnabled = true,
    this.supportEmail = '',
    this.supportPhone = '',
  });

  factory StoreConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const StoreConfig();

    Color parseColor(String? value) {
      if (value == null || value.isEmpty) return const Color(0xFF7B61FF);
      final normalized = value.replaceFirst('#', '').replaceFirst('0x', '');
      if (normalized.length == 6) {
        return Color(int.parse('FF$normalized', radix: 16));
      }
      if (normalized.length == 8) {
        return Color(int.parse(normalized, radix: 16));
      }
      return const Color(0xFF7B61FF);
    }

    return StoreConfig(
      name: (map['store_name'] as String?)?.trim().isNotEmpty == true
          ? map['store_name'] as String
          : 'متجري',
      logoUrl: map['logo_url'] as String?,
      primaryColor: parseColor(map['primary_color'] as String?),
      currency: (map['currency'] as String?) ?? 'SAR',
      onboardingEnabled: (map['onboarding_enabled'] as bool?) ?? true,
      supportEmail: (map['support_email'] as String?) ?? '',
      supportPhone: (map['support_phone'] as String?) ?? '',
    );
  }
}

class StoreConfigService {
  static StoreConfig current = const StoreConfig();

  static Future<StoreConfig> load() async {
    try {
      final row = await Supabase.instance.client
          .from('app_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();
      current = StoreConfig.fromMap(row);
    } catch (_) {
      current = const StoreConfig();
    }
    return current;
  }
}
