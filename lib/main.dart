import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camsu_app/core/theme.dart';
import 'package:camsu_app/core/constants.dart';
import 'package:camsu_app/features/auth/screens/login_screen.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/finance/providers/finance_provider.dart';
import 'package:camsu_app/features/projects/providers/project_provider.dart';
import 'package:camsu_app/features/announcements/providers/announcement_provider.dart';
import 'package:camsu_app/features/meetings/providers/meeting_provider.dart';
import 'package:camsu_app/features/attendance/providers/attendance_provider.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBMKkfvknkzI4h5N4Oc-T2PX1CApO8CcVg",
        authDomain: "camsu-nov28.firebaseapp.com",
        projectId: "camsu-nov28",
        storageBucket: "camsu-nov28.firebasestorage.app",
        messagingSenderId: "422896634514",
        appId: "1:422896634514:web:d3addffffbb160944d344b",
        measurementId: "G-V9S9YHY0JE",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const CamsuApp());
}

class CamsuApp extends StatelessWidget {
  const CamsuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
        ChangeNotifierProvider(create: (_) => MeetingProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );
  }
}
