import 'dart:convert';
import 'dart:io';

import 'package:aoun_dashboard_app/core/enum/app_enums.dart';
import 'package:aoun_dashboard_app/core/widgets/common_widget/custom_app_bar.dart';
import 'package:aoun_dashboard_app/core/widgets/widgets.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/data/client_details_model_request.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/widget/client_contract_card.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/widget/direct_contract_nav_bar.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// الشاشات من غير overflow، والعناوين وأزرار الحفظ بتبان كاملة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final json = jsonDecode(
      File('assets/translations/ar.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Localization.load(const Locale('ar'), translations: Translations(json));

    final loader = FontLoader('Alexandria');
    for (final weight in ['Regular', 'Bold']) {
      final bytes = File(
        'assets/fonts/Alexandria/static/Alexandria-$weight.ttf',
      ).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  Future<void> pump(WidgetTester t, Size size, Widget child) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp(
          home: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      ),
    );
    expect(t.takeException(), isNull);
  }

  /// النص متقصش: مكانه على الشاشة جوه [outer].
  void expectInside(WidgetTester t, String text, Rect outer) {
    final rect = t.getRect(find.text(text));
    expect(rect.top, greaterThanOrEqualTo(outer.top - 0.5), reason: text);
    expect(rect.bottom, lessThanOrEqualTo(outer.bottom + 0.5), reason: text);
    expect(rect.left, greaterThanOrEqualTo(outer.left - 0.5), reason: text);
    expect(rect.right, lessThanOrEqualTo(outer.right + 0.5), reason: text);
  }

  for (final size in const [Size(320, 568), Size(390, 844), Size(768, 1024)]) {
    group('${size.width}', () {
      testWidgets('عنوان الـ AppBar كامل جوه الشريط', (t) async {
        await pump(
          t,
          size,
          Scaffold(
            appBar: CustomAppBar(
              title: 'profits.title',
              actions: List.filled(3, IconButton(
                onPressed: () {},
                icon: const Icon(Icons.share),
              )),
            ),
          ),
        );
        expectInside(
          t,
          t.widget<Text>(
            find.descendant(
              of: find.byType(AppBarTitle),
              matching: find.byType(Text),
            ),
          ).data!,
          t.getRect(find.byType(AppBar)),
        );
      });

      testWidgets('زرار الحفظ', (t) async {
        await pump(
          t,
          size,
          Scaffold(
            body: Center(child: AppSubmitButton(label: 'حفظ', onPressed: () {})),
          ),
        );
        expectInside(t, 'حفظ', t.getRect(find.byType(AppSubmitButton)));
      });

      testWidgets('شريط العقد المباشر في المراجعة', (t) async {
        await pump(
          t,
          size,
          Scaffold(
            bottomNavigationBar: DirectContractNavBar(
              showBack: true,
              isLast: true,
              isEdit: false,
              submitting: false,
              loading: false,
              onCancel: () {},
              onBack: () {},
              onNext: () {},
            ),
          ),
        );
        expect(find.text('إلغاء'), findsNothing);
        expectInside(t, 'حفظ العقد', t.getRect(find.byType(ElevatedButton)));
      });

      testWidgets('كارت العقد بزرارين', (t) async {
        await pump(
          t,
          size,
          Scaffold(
            body: SingleChildScrollView(
              child: ClientContractCard(
                contract: const ClientContract(
                  id: 1,
                  status: ContractStatus.active,
                  remainingAmount: 12345678,
                  totalPaid: 98765432,
                ),
                onTap: () {},
                onCollect: () {},
                onRemind: () {},
              ),
            ),
          ),
        );
      });
    });
  }
}
