import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/clubs_provider.dart';
import 'providers/manager_bookings_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/player_bookings_provider.dart';
import 'repositories/admin_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/booking_repository.dart';
import 'repositories/club_repository.dart';
import 'repositories/notification_repository.dart';

import 'package:intl/date_symbol_data_local.dart'; // importação do intl

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa a formatação de datas em português
  await initializeDateFormatting('pt_PT', null);
  
  // publishableKey = a chave pública (anon) do Supabase; o nome "anonKey" ficou obsoleto.
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);

  // Firebase: usado SÓ para as notificações push (RC6).
  // Lê a configuração do android/app/google-services.json.
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthRepository())),
        ChangeNotifierProvider(create: (_) => ClubsProvider(ClubRepository())),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(AdminRepository(), ClubRepository()),
        ),
        ChangeNotifierProvider(create: (_) => PlayerBookingsProvider(BookingRepository())),
        ChangeNotifierProvider(create: (_) => ManagerBookingsProvider(BookingRepository())),
        ChangeNotifierProvider(create: (_) => NotificationsProvider(NotificationRepository())),
      ],
      child: const MarcaJogoApp(),
    ),
  );
}
