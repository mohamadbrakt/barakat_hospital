import 'package:flutter/material.dart';

const deep = Color(0xFF0A4D68), teal = Color(0xFF088395);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: deep, secondary: teal),
  scaffoldBackgroundColor: Colors.white,
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);

String money(num v) => '${v.round()} ل.س جديدة';
