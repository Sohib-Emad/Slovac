// حقل إدخال Slovac الموحّد: عنوان فوق حقل على شكل كبسولة.
// شكل الحقل نفسه (الاستدارة والحدود) يأتي من inputDecorationTheme في الثيم،
// فلا حاجة لتكرار التنسيق في كل شاشة.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pill text field with label above; password fields get a visibility toggle.
/// حقل نصي على شكل كبسولة مع عنوان فوقه.
/// حقول كلمة المرور (obscure) تحصل تلقائيًّا على زر إظهار/إخفاء.
class SlovacTextField extends StatefulWidget {
  const SlovacTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.icon,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  // obscure=true لحقول كلمة المرور: يخفي النص المكتوب ويضيف زر العين.
  final bool obscure;
  final TextInputType? keyboardType;
  // دالة التحقق: ترجع نص الخطأ لعرضه، أو null إذا كان الإدخال سليمًا (مع Form).
  final String? Function(String?)? validator;
  final IconData? icon;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;

  @override
  State<SlovacTextField> createState() => _SlovacTextFieldState();
}

// الحالة الداخلية الوحيدة هنا: هل كلمة المرور مخفية الآن أم ظاهرة؟
// لهذا السبب الودجت Stateful رغم بساطته.
class _SlovacTextFieldState extends State<SlovacTextField> {
  // تبدأ مخفية إذا كان الحقل حقل كلمة مرور أصلًا، وظاهرة في غير ذلك.
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        // الحقل نفسه؛ تنسيقه البصري يأتي من الثيم العام كما ذكرنا أعلى الملف.
        TextFormField(
          controller: widget.controller,
          // الإخفاء الفعلي للنص يتبع حالة _hidden الحالية.
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.icon == null ? null : Icon(widget.icon),
            // زر العين يظهر فقط في حقول كلمة المرور، والضغط عليه يقلب _hidden
            // عبر setState فتتحدّث الأيقونة والتلميح وإخفاء النص معًا في إعادة بناء واحدة.
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? 'إظهار الباسورد' : 'إخفاء الباسورد',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: context.subText,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
