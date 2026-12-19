// إدارة حالة شاشة تحليل الأداء (Analysis) بنمط Cubit.
//
// الـ Cubit يحمّل تقرير الفترة الافتراضية (شهر) عند إنشائه، وعند
// تغيير الفترة من محدد الفترة في الشاشة يعيد التحميل بالتقرير
// الجديد مع إبقاء التقرير السابق ظاهرًا حتى يصل الجديد، فلا تومض
// الشاشة ولا تفرغ أثناء التبديل.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_analysis_repository.dart';
import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// حالة شاشة التحليل في لحظة معينة: الفترة المختارة، وهل جارٍ
/// التحميل، والتقرير الجاهز للعرض، ورسالة الخطأ إن حدث.
class AnalysisState extends Equatable {
  const AnalysisState({
    this.loading = false,
    this.period = AnalysisPeriod.month,
    this.report,
    this.error,
  });

  /// هل جارٍ تحميل تقرير الآن؟ عند أول تحميل تعرض الشاشة مؤشرًا،
  /// وعند تبديل الفترة يبقى التقرير السابق ظاهرًا حتى يصل الجديد.
  final bool loading;

  /// الفترة الزمنية المختارة حاليًّا في محدد الفترة.
  final AnalysisPeriod period;

  /// التقرير الجاهز للعرض، أو null قبل وصول أول تقرير.
  final AnalysisReport? report;

  /// رسالة الخطأ عند فشل التحميل، أو null إن لم يحدث خطأ.
  final String? error;

  @override
  List<Object?> get props => [loading, period, report, error];
}

/// ينسّق تحميل تقرير التحليل وتغيير الفترة من خلال عقد المستودع.
class AnalysisCubit extends Cubit<AnalysisState> {
  AnalysisCubit({
    AnalysisRepository repository = const SupabaseAnalysisRepository(),
  })  : _repository = repository,
        super(const AnalysisState(loading: true)) {
    // بدء تحميل تقرير الفترة الافتراضية (شهر) فور فتح الشاشة.
    load();
  }

  /// مصدر بيانات التقرير (تجريبي حاليًّا، وحقيقي لاحقًا بنفس العقد).
  final AnalysisRepository _repository;

  /// يحمّل تقرير [period]، أو تقرير الفترة الحالية إن لم تُمرَّر.
  ///
  /// أثناء التحميل يبقى التقرير السابق في الحالة حتى لا تفرغ
  /// الشاشة، وعند الفشل يبقى ظاهرًا مع رسالة خطأ.
  Future<void> load([AnalysisPeriod? period]) async {
    final selected = period ?? state.period;
    emit(AnalysisState(loading: true, period: selected, report: state.report));
    try {
      emit(
        AnalysisState(
          period: selected,
          report: await _repository.loadReport(selected),
        ),
      );
    } catch (_) {
      // فشل التحميل لا يمحو التقرير الظاهر؛ تُعرض رسالة خطأ فقط.
      emit(
        AnalysisState(
          period: selected,
          report: state.report,
          error: 'تعذّر تحميل التحليل. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// يبدّل فترة التقرير ويعيد تحميله، وهو ما يستدعيه محدد الفترة.
  void setPeriod(AnalysisPeriod period) => load(period);
}
