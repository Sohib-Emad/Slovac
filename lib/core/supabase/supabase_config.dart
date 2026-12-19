// إعدادات الاتصال بـ Supabase (الباكاند الحقيقي لـ Slovac).
//
// المفتاح هنا هو المفتاح العام (publishable) المصمم أصلًا ليكون في
// كود العميل؛ الحماية الفعلية من سياسات RLS في قاعدة البيانات،
// وليست من إخفاء هذا المفتاح. لا تضع هنا أبدًا أي مفتاح سري أو
// توكن إدارة.

import 'package:supabase_flutter/supabase_flutter.dart';

/// نقطة الوصول الوحيدة لعميل Supabase في التطبيق كله.
abstract final class SupabaseConfig {
  /// رابط مشروع Supabase الخاص بـ Slovac.
  static const url = 'https://bnnkvayhemwezweoyklp.supabase.co';

  /// المفتاح العام للعميل (publishable)، آمن لوجوده في التطبيق.
  static const publishableKey =
      'sb_publishable_tj-b-Cfbbg8SlI7KxRZKtQ_IzF_4tKN';

  /// هل تمت التهيئة بنجاح؟ في التيستات لا تُستدعى التهيئة،
  /// فترمي المستودعات خطأً تعرضه الشاشات مع إعادة محاولة.
  static bool _ready = false;

  /// تهيئة Supabase مرة واحدة عند بدء التطبيق (من main).
  /// أي فشل هنا لا يوقف التطبيق، لكن الشاشات الداخلية تعرض
  /// حالة خطأ بدل أي بيانات تجريبية.
  static Future<void> init() async {
    try {
      await Supabase.initialize(url: url, anonKey: publishableKey);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// هل العميل جاهز للاستخدام؟
  static bool get isReady => _ready;

  /// عميل Supabase الحالي؛ لا يُستدعى إلا بعد نجاح [init].
  static SupabaseClient get client => Supabase.instance.client;

  /// المستخدم المسجّل حاليًا، أو null عند عدم تسجيل الدخول.
  static User? get currentUser => _ready ? client.auth.currentUser : null;

  /// هل توجد جلسة دخول فعّالة الآن؟
  static bool get isSignedIn => currentUser != null;
}
