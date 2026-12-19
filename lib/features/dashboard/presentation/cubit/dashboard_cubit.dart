// إدارة حالة شاشة لوحة التدريب (Dashboard) بنمط Cubit.
//
// الـ Cubit يطلب لقطة الملخّص من المستودع مرة واحدة عند إنشائه،
// ويحوّل النتيجة إلى حالات بسيطة ترسمها الشاشة: تحميل، أو بيانات
// جاهزة، أو رسالة خطأ مع إمكانية إعادة المحاولة.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_dashboard_repository.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// حالة شاشة لوحة التدريب في لحظة معينة.
///
/// الحالات الممكنة عمليًّا ثلاث: [loading] أثناء الجلب، أو [snapshot]
/// غير فارغة عند النجاح، أو [error] فيها رسالة عند الفشل.
class DashboardState extends Equatable {
  const DashboardState({this.loading = false, this.snapshot, this.error});

  /// هل جارٍ تحميل البيانات الآن؟ تعرض الشاشة مؤشر تحميل عندها.
  final bool loading;

  /// لقطة الملخّص الجاهزة للعرض، أو null قبل وصول البيانات.
  final DashboardSnapshot? snapshot;

  /// رسالة الخطأ عند فشل التحميل، أو null إن لم يحدث خطأ.
  final String? error;

  @override
  List<Object?> get props => [loading, snapshot, error];
}

/// يحمّل بيانات لوحة التدريب عبر عقد المستودع ويدير حالاتها.
///
/// يبدأ التحميل فور إنشائه، والشاشة تكتفي بالاستماع للحالات؛
/// وزر «إعادة المحاولة» عند الخطأ يستدعي [load] من جديد.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    DashboardRepository repository = const SupabaseDashboardRepository(),
  })  : _repository = repository,
        super(const DashboardState(loading: true)) {
    // بدء الجلب مباشرة حتى لا تنتظر الشاشة أي إجراء من المستخدم.
    load();
  }

  /// مصدر البيانات (تجريبي حاليًّا، وخادم حقيقي لاحقًا بنفس العقد).
  final DashboardRepository _repository;

  /// يجلب لقطة الملخّص ويصدر حالة النجاح أو الخطأ بحسب النتيجة.
  Future<void> load() async {
    emit(const DashboardState(loading: true));
    try {
      emit(DashboardState(snapshot: await _repository.loadSnapshot()));
    } catch (_) {
      // أي فشل في الجلب يتحول إلى رسالة عربية واضحة مع زر إعادة محاولة،
      // بدل أن تظهر الشاشة فارغة أو تنهار.
      emit(
        const DashboardState(
          error: 'تعذّر تحميل البيانات. حاول مرة أخرى.',
        ),
      );
    }
  }
}
