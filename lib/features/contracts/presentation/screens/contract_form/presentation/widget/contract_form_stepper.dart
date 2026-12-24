import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/extensions/extensions.dart';
import 'contract_client_step.dart';
import 'contract_form_controller.dart';
import 'contract_form_nav_bar.dart';
import 'contract_form_step.dart';
import 'contract_form_steps_header.dart';
import 'contract_items_step.dart';
import 'contract_payment_step.dart';
import 'contract_review_step.dart';
import 'contract_supplier_step.dart';

/// الخطوات نفسها: الدواير فوق، والخطوة الحالية، والتنقّل تحت.
///
/// كل خطوة في `Form` لوحدها، فـ"التالي" بيتأكد من الخطوة الحالية بس،
/// و"حفظ" بيتأكد من الكل ويرجع لأول خطوة فيها غلط. الخطوات كلها متركّبة
/// في `IndexedStack`، فالقيم والأخطاء ومكان الـ scroll بيفضلوا لما
/// المستخدم يرجع.
class ContractFormStepper extends StatefulWidget {
  const ContractFormStepper({
    super.key,
    required this.controller,
    required this.onSubmit,
  });

  final ContractFormController controller;

  /// بينادى بعد ما كل الخطوات تعدّي.
  final VoidCallback onSubmit;

  @override
  State<ContractFormStepper> createState() => _ContractFormStepperState();
}

class _ContractFormStepperState extends State<ContractFormStepper>
    with WidgetsBindingObserver {
  late final List<ContractFormStep> _steps =
      ContractFormStep.stepsFor(isDirect: widget.controller.isDirect);
  late final Map<ContractFormStep, GlobalKey<FormState>> _formKeys = {
    for (final step in _steps) step: GlobalKey<FormState>(),
  };

  /// الخطوات اللي اتعمل لها تحقق — بعدها الأخطاء بتتحدّث مع الكتابة.
  final Set<ContractFormStep> _validated = {};
  int _index = 0;

  /// الـ `Scaffold` بيشيل الكيبورد من `MediaQuery` بتاعة الـ body (لأنه
  /// بيصغّرها)، فـ`context.isKeyboardVisible` هنا دايماً `false` — بنقرا
  /// من الـ View نفسه.
  bool _keyboardOpen = false;

  bool get _isLast => _index == _steps.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final open = View.of(context).viewInsets.bottom > 0;
    if (open != _keyboardOpen) setState(() => _keyboardOpen = open);
  }

  bool _validate(int index) {
    final step = _steps[index];
    if (_validated.add(step)) setState(() {});
    return _formKeys[step]!.currentState?.validate() ?? true;
  }

  /// للأمام لازم كل اللي قبل [target] يعدّي، وإلا بيقف عند أول غلط.
  void _goTo(int target) {
    FocusScope.of(context).unfocus();
    for (var i = _index; i < target; i++) {
      if (!_validate(i)) {
        setState(() => _index = i);
        return;
      }
    }
    setState(() => _index = target);
  }

  void _next() {
    if (!_isLast) {
      _goTo(_index + 1);
      return;
    }

    FocusScope.of(context).unfocus();
    for (var i = 0; i < _steps.length; i++) {
      if (!_validate(i)) {
        setState(() => _index = i);
        return;
      }
    }
    widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // الكيبورد بياخد نص الشاشة الصغيرة — الدواير بتستخبى وقتها.
        if (!_keyboardOpen)
          ContractFormStepsHeader(
            steps: _steps,
            current: _index,
            onTap: _goTo,
          ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => IndexedStack(
              index: _index,
              sizing: StackFit.expand,
              children: [
                for (final step in _steps)
                  Form(
                    key: _formKeys[step],
                    autovalidateMode: _validated.contains(step)
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                    child: _StepPage(child: _buildStep(step)),
                  ),
              ],
            ),
          ),
        ),
        ContractFormNavBar(
          isFirst: _index == 0,
          isLast: _isLast,
          isEdit: widget.controller.isEdit,
          onBack: () => _goTo(_index - 1),
          onNext: _next,
        ),
      ],
    );
  }

  Widget _buildStep(ContractFormStep step) {
    final controller = widget.controller;
    return switch (step) {
      ContractFormStep.client => ContractClientStep(controller: controller),
      ContractFormStep.items => ContractItemsStep(controller: controller),
      ContractFormStep.payment => ContractPaymentStep(controller: controller),
      ContractFormStep.supplier => ContractSupplierStep(controller: controller),
      ContractFormStep.review => ContractReviewStep(controller: controller),
    };
  }
}

/// scroll لكل خطوة، وعلى التابلت المحتوى في النص بعرض محدود.
class _StepPage extends StatelessWidget {
  const _StepPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet
                ? AppBreakpoints.maxContentWidth
                : double.infinity,
          ),
          child: child,
        ),
      ),
    );
  }
}
