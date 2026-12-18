// كيان عضو الفريق كما يظهر في جدول شاشة «الفريق والكوتش» في Figma:
// الاسم ونسبة إنجاز الخطة والموضوع المتأخر فيه وآخر نشاط، مع لوني
// الأفاتار وشريط التقدم حتى يطابق الصف الفريم دون منطق ألوان في الواجهة.

import 'package:equatable/equatable.dart';
import 'dart:ui' show Color;

/// لون شريط تقدم العضو في الجدول، ويعكس حالته بالنسبة للخطة.
enum TeamProgressTone {
  /// تقدم طبيعي باللون الليموني.
  lime,

  /// تقدم يحتاج متابعة باللون اللافندر.
  lavender,

  /// تأخر واضح باللون الكهرماني.
  amber,
}

/// عضو واحد في فريق التدريب وبيانات تقدمه الظاهرة للكوتش.
class TeamStudent extends Equatable {
  const TeamStudent({
    required this.name,
    required this.progress,
    required this.lateTopic,
    required this.lastActivity,
    required this.avatarColor,
    required this.progressTone,
  });

  /// اسم العضو كما يظهر في عمود «الطالب».
  final String name;

  /// نسبة إنجاز خطة الأسبوع بين 0 و1، وتُعرض رقمًا وشريطًا.
  final double progress;

  /// الموضوع المتأخر فيه العضو، أو null إن لم يكن متأخرًا في شيء
  /// فتظهر شرطة «—» كما في الفريم.
  final String? lateTopic;

  /// آخر نشاط بصيغة عربية قصيرة، مثل «اليوم» أو «من يومين».
  final String lastActivity;

  /// لون خلفية الأفاتار الدائري (ليموني أو لافندر كما في الفريم).
  final Color avatarColor;

  /// لون شريط التقدم بحسب حالة العضو.
  final TeamProgressTone progressTone;

  /// هل العضو متأخر في موضوع ما؟
  bool get isLate => lateTopic != null;

  @override
  List<Object?> get props => [
        name,
        progress,
        lateTopic,
        lastActivity,
        avatarColor,
        progressTone,
      ];
}
