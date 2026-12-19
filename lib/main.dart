// نقطة انطلاق تطبيق Slovac — منصة تدريب عربية (RTL) لمسابقات ICPC.
// الملف مقصود أن يكون صغيرًا جدًّا: كل الإعدادات الحقيقية (الثيم، اللغة،
// التنقّل) موجودة في app.dart، وهنا فقط نشغّل التطبيق.

import 'package:flutter/material.dart';

import 'app.dart';
import 'core/supabase/supabase_config.dart';

/// الدالة التي يبدأ منها تنفيذ التطبيق.
Future<void> main() async {
  // التأكد من تهيئة محرّك فلاتر قبل أي تهيئة مبكّرة.
  WidgetsFlutterBinding.ensureInitialized();
  // تهيئة باكاند Supabase (مصادقة وبيانات) قبل أول شاشة؛
  // فشلها لا يوقف التطبيق، إذ تقع الشاشات على البيانات التجريبية.
  await SupabaseConfig.init();
  // تشغيل الودجت الجذر الذي يحتوي التطبيق كله.
  runApp(const SlovacApp());
}
