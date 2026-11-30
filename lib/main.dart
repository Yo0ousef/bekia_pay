import 'package:bekia_pay/app/bekia_pay.dart';
import 'package:bekia_pay/core/config/app_config.dart';
import 'package:bekia_pay/core/services/shared_preferences/prefs.dart';
import 'package:bekia_pay/core/shared/logic/cubits/theme_cubit.dart';
import 'package:bekia_pay/core/utils/translations/codegen_loader.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/dependency_injection/dependency_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  await Prefs.init();
  DependencyInjection.setUp();
  AppConfig.assertConfigured();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );
  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar')],
      assetLoader: CodegenLoader(),
      path: 'assets/translations',
      fallbackLocale: Locale('en'),
      child: BlocProvider(
        create: (_) => DependencyInjection.getIt<ThemeCubit>(),
        child: BekiaPay(),
      ),
    ),
  );
}
