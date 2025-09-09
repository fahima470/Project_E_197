import 'package:flutter/material.dart';

import 'package:memorymap_project/pages/splash.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    url: "https://oaobwrkebqubqmiaytep.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9hb2J3cmtlYnF1YnFtaWF5dGVwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY0MzY0MTYsImV4cCI6MjA3MjAxMjQxNn0.jtVCVG7-DGVB3o78Py0J7v6CBbYRlHk-EbicI8_LCwU",
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Journal App',

      debugShowCheckedModeBanner: false,
      home: Splash(),
    );
  }
}
