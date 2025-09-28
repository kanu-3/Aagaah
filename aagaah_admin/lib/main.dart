import 'package:aagaah_admin/mainscreens/auth/login.dart';
import 'package:aagaah_admin/mainscreens/navigationscreens/home.dart';
import 'package:aagaah_admin/mainnavigation.dart';
import 'package:aagaah_admin/splashscreens/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Aagaah',
          theme: ThemeData(fontFamily: 'Poppins'),
          debugShowCheckedModeBanner: false,
          home: Splashscreen(),
        );
      },
    );
  }
}

