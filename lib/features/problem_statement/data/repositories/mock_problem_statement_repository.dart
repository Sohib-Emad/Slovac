// نسخة تجريبية للمسألة مع أمثلة وحدود وخطوات شرح قابلة للعرض.
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

class MockProblemStatementRepository implements ProblemStatementRepository {
  const MockProblemStatementRepository();

  static const _statement = ProblemStatement(
    title: 'أقصر طريق للروبوت', topic: 'Graphs · BFS', difficulty: 'متوسط', timeLimit: '1 ثانية', memoryLimit: '256 MB',
    statement: 'يتحرك روبوت داخل شبكة من الصفوف والأعمدة. الخلية الفارغة يمكن المرور بها، بينما الخلية التي تحتوي على # مغلقة. ابدأ من S ووصل إلى T بأقل عدد ممكن من الحركات. في كل حركة يستطيع الروبوت الانتقال إلى خلية مجاورة أفقيًا أو رأسيًا.',
    input: 'السطر الأول يحتوي على N و M. بعده N أسطر تصف الشبكة، حيث S نقطة البداية وT الهدف و# حاجز.',
    output: 'اطبع أقل عدد من الحركات للوصول إلى الهدف، أو -1 إذا تعذّر الوصول.',
    sampleInput: '5 7\nS..#...\n.#...#.\n...#...\n.##..T.\n.......',
    sampleOutput: '8',
    steps: [
      ExplanationStep(title: 'افهم الحكاية', description: 'كل نقطة في الشبكة مكان ممكن للروبوت. الحواجز تمنع المرور، والحركة مسموحة في أربعة اتجاهات فقط.', caption: 'ابدأ من S، وتجنّب الخلايا المغلقة حتى تصل إلى T.'),
      ExplanationStep(title: 'حوّلها لنموذج', description: 'اعتبر كل خلية رأسًا في Graph، واربطها بالخلايا الفارغة المجاورة. كل الحواف وزنها واحد.', caption: 'المشكلة أصبحت إيجاد أقصر مسار في رسم بياني غير موزون.'),
      ExplanationStep(title: 'اختار الطريقة', description: 'BFS تزور الخلايا طبقة بطبقة. لذلك أول مرة نصل فيها إلى T تكون بأقل عدد من الحركات.', caption: 'طابور + مصفوفة visited ومسافة لكل خلية.'),
      ExplanationStep(title: 'نفّذها', description: 'أضف S للطابور بمسافة صفر. لكل خلية اسحبها، جرّب جيرانها الأربعة، وتجاوز الحدود والحواجز والخلايا المزارة.', caption: 'أول وصول إلى T يعيد المسافة. لو انتهى الطابور فالجواب -1.'),
    ],
  );

  @override
  Future<ProblemStatement> getStatement(String problemId) async => _statement;
}
