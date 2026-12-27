# CLAUDE.md — مشروع الإيمان للتقسيط (aleman)

تعليمات لازم Claude يمشي عليها في المشروع ده. المشروع Flutter + Bloc، عربي RTL بالكامل.

---

## 0. عن المشروع

- **الاسم**: **الإيمان للتقسيط** — شركة بيع بالتقسيط. `aleman` ده اسم الكود والـ package بس.
- **النظام**: فيه **داشبورد (ويب) معمول بالفعل** وشغّال، والتطبيق ده هو **الموبايل أبلكيشن** اللي بيتعمل دلوقتي على **نفس الباك إند**.
- **الـ prompts**: كل موديول بييجي في prompt من **فريق الباك إند**، ومكتوب على أساس الداشبورد الموجود (نفس الـ endpoints والحقول والحالات والقواعد). الـ prompt هو المرجع؛ لو فيه حاجة ناقصة، الـ Swagger بتاع السيرفر هو المرجع التاني.
- **التصميم لازم يشبه الداشبورد**: نفس أسماء الحقول والأقسام، نفس ترتيب البيانات، نفس ألوان الحالات والـ badges، ونفس المصطلحات — بس متظبط للموبايل (قواعد الـ responsive في القسم 3). لو الـ prompt فيه وصف أو صورة من الداشبورد، امشي عليه بالظبط؛ لو حاجة في الشكل مش واضحة، اسأل بدل ما تخترع.
- **الألوان**: لو ألوان الداشبورد مختلفة عن `AppColors`، عدّل `AppColors` نفسه (أو ضيف لون جديد فيه) — مش لون inline في الشاشة.
- **الهوية**:
  - اللوجو: `assets/svg/logo_app.png` (مستخدم في الـ splash وأيقونة التطبيق). `AppColors.brandGreen` هو أخضر اللوجو و `AppColors.brandGold` هو الدهبي.
  - الخط: **Alexandria** من `assets/fonts/` لكل التطبيق (متعرّف في `AppTheme` و `AppTextTheme`) ولملفات الـ PDF (`AppPdf`). **ممنوع** أي خط تاني.
  - اسم التطبيق في الترجمة: `'app.name'.tr()`.
- **الـ splash والأيقونة**:
  - الـ splash الأصلية (قبل Flutter) متظبطة في قسم `flutter_native_splash` في `pubspec.yaml`؛ بعد أي تعديل: `dart run flutter_native_splash:create`. صورة Android 12 في `assets/splash/`.
  - شاشة الـ splash في Flutter ([splash_screen.dart](lib/features/splash/splash_screen.dart)) خلفيتها بيضا زي الأصلية عشان الانتقال يبقى من غير وميض.
  - أيقونات Android (`mipmap-*/ic_launcher.png`) و iOS (`AppIcon.appiconset`) معمولة من اللوجو على خلفية بيضا. لو اللوجو اتغيّر، لازم تتعمل تاني بكل المقاسات (iOS: من غير alpha).

---

## 1. القاعدة الأساسية: اتبع الموجود، متخترعش جديد

قبل ما تكتب أي حاجة جديدة:

1. دوّر في `lib/core/` الأول — غالباً الحاجة موجودة بالفعل.
2. لو موجودة → استخدمها. **ممنوع** تعمل نسخة تانية منها.
3. لو مش موجودة وهتتكرر في أكتر من feature → حطها في `core/`.
4. لو مخصوصة لـ feature واحدة بس → سيبها جوه الـ feature.

**الـ packages**: مسموح تضيف أي package محتاجها فعلاً (`flutter pub add <name>`) من غير ما تسأل — بس اتأكد الأول إن مفيش حاجة موجودة بتعمل نفس الشغل، واذكر اللي ضفته في ملخص الشغل.

Packages مهمة متضافة:
- **`fl_chart`** — المعيار لأي رسم بياني (`BarChart` / `LineChart`). **الاتجاه**: لفّ الرسم في `Directionality(ltr)` واعكس الليستة عشان **الشهر الحالي يبقى على الشمال** والأقدم على اليمين (زي [home_profits_chart.dart](lib/features/home/presentation/screens/home/presentation/widget/home_profits_chart.dart)). القيمة الكاملة في الـ tooltip بـ `AppFormat.money`.
- **`device_info_plus`** — عن طريق `DeviceInfoHelper` في `core/helpers/` بس.
- **`flutter_secure_storage`** — للتوكنات (عن طريق `SessionStorage` بس).

---

## 2. نظام الـ Barrel Files (`part` / `part of`)

ده أهم اتفاق في المشروع. كل فولدر في `core/` له ملف barrel بنفس اسم الفولدر، وهو الوحيد اللي فيه `import`:

| Barrel | الملفات اللي جواه |
|---|---|
| `core/http/http.dart` | `api_consumer.dart`, `base_api_consumer.dart`, `endpoints.dart`, `auth_interceptor.dart` |
| `core/helpers/helpers.dart` | `pagination_handler`, `logger`, `image_picker_helper`, `sync_manager`, `connectivity_service`, `generic_data_source`, `location_service_monitor`, `timer_helper`, `formatters`, `launcher_helper`, `device_info_helper`, `date_picker_helper` (`AppDatePicker` لأي اختيار تاريخ أو فترة) |
| `core/widgets/widgets.dart` | `gaps`, `custom_shimmer_widget`, `label`, `divider_with_text`, `custom_text_form_field`, `permission_guard` |
| `core/extensions/extensions.dart` | `context_extension`, `color_extension`, `string_extensions` |
| `core/local_storage/local_storage.dart` | كل ملفات الكاش والـ Hive + `session_storage` (secure storage للتوكنات) |
| `core/params/params.dart` | `no_params`, `pagination_params` |
| `core/bloc/paginated_bloc/exports.dart` | `base_state`, `paginated_bloc`, `enum_bloc`, `paginated_event` |

### القواعد

- أي ملف جديد جوه الفولدرات دي **لازم** يبدأ بـ `part of 'الـ barrel.dart';` ويتسجّل بـ `part 'file.dart';` في الـ barrel.
- **ممنوع** تحط `import` جوه ملف `part` — كل الـ imports في الـ barrel بس.
- لو محتاج package جديدة لملف `part` → ضيف الـ `import` في الـ barrel.
- **استثناء**: `core/theme/theme.dart` بيستخدم `export` مش `part`. سيبه زي ما هو.

```dart
// ✅ صح — ملف جوه core/helpers/
part of "helpers.dart";

class MyHelper { ... }
```

```dart
// ❌ غلط
import 'package:dio/dio.dart';   // الـ import ده مكانه الـ barrel
class MyHelper { ... }
```

---

## 3. الـ Responsive — الجزء الأهم

التطبيق لازم يشتغل صح على: **موبايل صغير (< 360px)**، **موبايل عادي**، **تابلت (shortestSide ≥ 600)**.

### 3.1 ScreenUtil أساس كل حاجة

`ScreenUtilInit` متظبط في [main.dart](lib/main.dart) بـ `designSize: Size(390, 844)` و `minTextAdapt: true` و `splitScreenMode: true`.

| اللاحقة | الاستخدام |
|---|---|
| `.w` | عرض، padding أفقي، margin أفقي |
| `.h` | ارتفاع، padding رأسي، المسافات الرأسية |
| `.sp` | أحجام الخطوط والأيقونات |
| `.r` | `BorderRadius` و `circular()` |

```dart
// ✅ صح
padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 16.h),
borderRadius: BorderRadius.circular(14.r),
SizedBox(height: 20.h),
Icon(Icons.home, size: 28.sp),
```

```dart
// ❌ غلط — أرقام ثابتة
padding: const EdgeInsets.all(22),
SizedBox(height: 20),
```

**ملاحظة مهمة**: `textScaler: TextScaler.noScaling` متحطوط في `MaterialApp.builder`، يعني تكبير الخط من إعدادات الموبايل متقفل والـ `.sp` هو المتحكم الوحيد. متشيلهوش.

**ملاحظة التابلت**: على التابلت `1.sp ≈ 1.w` (حوالي ×2) بينما `1.r` أصغر بكتير (حوالي ×1.2). يعني أي ارتفاع فيه نص **ممنوع** يتحسب بـ `.r` ثابت — احسبه من مقاس الخط (زي `HomeKpiCard.extent()`) أو سيبه يتحدد من المحتوى.

### 3.2 الـ Extensions الجاهزة في `context_extension.dart`

موجودة بالفعل — **استخدمها، متكتبش MediaQuery يدوي**:

```dart
context.isTablet          // shortestSide >= AppBreakpoints.tablet (600)
context.isSmallMobile     // screenWidth < AppBreakpoints.smallMobile (360)
context.isNormalMobile
context.screenWidth
context.screenHeight
context.shortestSide
context.isKeyboardVisible

// لما القيمة بتفرق فعلياً بين الأحجام:
context.responsiveValue<int>(
  smallMobile: 1,
  mobile: 2,
  tablet: 3,
)
```

### 3.3 امتى تستخدم إيه

- **`.w` / `.h` / `.sp` / `.r`** → الافتراضي لكل المقاسات. 90% من الحالات.
- **`responsiveValue`** → لما الـ **layout** نفسه بيتغير: عدد أعمدة الـ Grid، عدد الأسطر، إظهار/إخفاء عنصر، `crossAxisCount`.
- **`LayoutBuilder`** → لما العنصر محتاج يتصرف حسب مساحة الأب مش الشاشة كلها.

```dart
// ✅ Grid responsive
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: context.responsiveValue(smallMobile: 1, mobile: 2, tablet: 3),
    crossAxisSpacing: 12.w,
    mainAxisSpacing: 12.h,
  ),
  ...
)
```

### 3.4 قواعد إجبارية لكل شاشة جديدة

1. **أي محتوى طوله ممكن يزيد → لازم يبقى داخل `SingleChildScrollView`** أو `CustomScrollView`/`ListView`. ده بيمنع الـ overflow على الموبايل الصغير ولما الكيبورد يفتح.
2. **ممنوع `Column` بأطفال مقاساتهم ثابتة جوه `Scaffold.body` من غير scroll** — ده بيعمل `RenderFlex overflowed` على الشاشات القصيرة.
3. **فيه `TextField` في الشاشة؟** لازم scroll + `resizeToAvoidBottomInset: true` (الافتراضي). امتحن الشاشة والكيبورد مفتوح.
4. **استخدم `Expanded` / `Flexible`** بدل عروض وارتفاعات ثابتة جوه `Row`/`Column`.
5. **النصوص**: حدد `maxLines` و `overflow: TextOverflow.ellipsis` لأي نص جاي من الـ API. العربي بياخد مساحة أعرض من الإنجليزي.
6. **التابلت**: متسيبش المحتوى يتمدد على عرض الشاشة كله. استخدم `ConstrainedBox(maxWidth: 600)` + `Center` للفورم والمحتوى الطولي.
7. **المسافات العلوية**: `MediaQuery.of(context).padding.top` للـ notch (زي ما عامل في [login_header.dart](lib/features/auth/presentation/screens/login/presentation/widget/login_header.dart))، أو `SafeArea`.
8. **الصور والأيقونات**: مقاسات بـ `.w`/`.h`، و `BoxFit` مناسب. متحطش مقاس ثابت لصورة من الـ API.

```dart
// ✅ الشكل القياسي للشاشة
Scaffold(
  body: Column(
    children: [
      const ScreenHeader(),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(22.w),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.isTablet ? 600 : double.infinity),
              child: Column(children: [ ... ]),
            ),
          ),
        ),
      ),
    ],
  ),
)
```

### 3.5 المسافات

استخدم `Gaps` من `core/widgets/` للمسافات الثابتة الصغيرة، و `SizedBox(height: X.h)` لما المسافة محتاجة تتحجّم:

```dart
Gaps.v12()                 // مسافة ثابتة
SizedBox(height: 20.h)     // مسافة متحجّمة ✅ الأفضل في الشاشات
```

---

## 4. تقسيم الملفات

### 4.1 الـ core

```
lib/core/
├── animation/        ├── bloc/           ├── cache_manager/
├── constant/         ├── enum/           ├── extensions/
├── helpers/          ├── http/           ├── internet_connection/
├── local_storage/    ├── notification/   ├── params/
├── permissions/      ├── router/         ├── service_locator/
├── style/            ├── theme/          └── widgets/
                                            ├── common_widget/  (widgets مركّبة)
                                            ├── stateful/       (فيها state)
                                            └── stateless/      (من غير state)
```

### 4.2 الـ features — ده الـ pattern اللي تمشي عليه

نفس تقسيم `features/auth/presentation/screens/login/` بالظبط:

```
lib/features/<feature>/presentation/screens/<screen>/
├── data/
│   ├── <screen>_data_source.dart      # abstract interface + Impl
│   └── <screen>_model_request.dart    # الـ models (request + response)
└── presentation/
    ├── logic/
    │   ├── <screen>_bloc.dart         # Bloc + export للـ event
    │   └── <screen>_event.dart
    ├── screen/
    │   └── <screen>_screen.dart       # الشاشة نفسها
    └── widget/
        ├── <screen>_header.dart       # أجزاء الشاشة مقسّمة
        ├── <screen>_listener.dart     # BlocListener لوحده
        └── <screen>_submit_button.dart
```

### 4.3 قاعدة تقسيم الشاشة

**الشاشة ممنوع تبقى ملف واحد طويل.** قسّمها زي [login_screen.dart](lib/features/auth/presentation/screens/login/presentation/screen/login_screen.dart):

- `<screen>_screen.dart` → `BlocProvider` + `_View` بس، أقل من ~100 سطر.
- كل جزء بصري (header / footer / banner / form / button) → ملف منفصل في `widget/`.
- الـ `BlocListener` → ملف `<screen>_listener.dart` لوحده.
- الـ widgets الجزئية تبقى `const` كل ما أمكن.

```dart
// ✅ الشكل القياسي
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => getIt<LoginBloc>(),
      child: const _LoginView(),
    );
  }
}
```

---

## 5. طبقة الـ Network

### 5.1 السلسلة

```
Screen → Bloc → DataSource → GenericDataSource → ApiConsumer → Dio
```

**ممنوع** الـ Bloc يكلّم `ApiConsumer` أو `Dio` مباشرة. لازم يعدّي على الـ DataSource.

### 5.2 Either / Failure

النتايج كلها `Either<Failure, T>` — مفيش exceptions بتطلع لبرّه:

```dart
result.fold(
  (failure) => emit(state.copyWith(status: Status.failure, failure: failure, errorMessage: failure.message)),
  (data)    => emit(state.copyWith(status: Status.success, data: data)),
);
```

أنواع الـ `Failure` موجودة في [failure.dart](lib/core/http/failure.dart): `ServerFailure`, `NetworkFailure`, `ValidationFailure`, `AuthFailure`, `NotFoundFailure`, `PaymentFailure`, `VerifyOTPFailure`, `SyncAppFailure`, `ParsingFailure`, `UnknownFailure`, `CacheFailure`, `BanFailure`... **استخدم الموجود، متعملش نوع جديد من غير داعي.**

### 5.3 الـ DataSource

دايماً `abstract interface class` + `Impl`، والـ `Impl` بياخد `GenericDataSource` في الـ constructor:

```dart
abstract interface class XDataSource {
  Future<Either<Failure, XResponse>> doSomething({required String id});
}

class XDataSourceImpl implements XDataSource {
  final GenericDataSource genericDataSource;
  XDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, XResponse>> doSomething({required String id}) async {
    final result = await genericDataSource.postData<XResponse>(
      endpoint: Endpoints.x,
      data: {'id': id},
      fromJson: (json) => XResponse.fromJson(json),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
```

### 5.4 Endpoints

كل الـ URLs في [endpoints.dart](lib/core/http/endpoints.dart) بس. **ممنوع** URL مكتوب inline في أي مكان تاني.

### 5.5 معالجة الأخطاء

`_handleDioError` في [base_api_consumer.dart](lib/core/http/base_api_consumer.dart) بيعمل `switch` على `DioExceptionType` **من غير `default`** عن قصد — عشان لو Dio ضافت نوع جديد الـ analyzer يقولنا. لو ضفت حالة، ضيف `case` صريح مش `default`.

---

## 5.6 الـ Auth (auth الداشبورد — مش الموردين)

```
LoginBloc ──► AuthDataSource ──► POST /api/dashboard/auth/login
    └──► SessionManager.start(session, remember)
              └──► SessionStorage (flutter_secure_storage، مفتاح auth_session)
```

- **`SessionStorage`** (`core/local_storage/session_storage.dart`): الجلسة كاملة JSON في secure storage. `rememberMe = false` → الجلسة في الذاكرة بس ومش بتتكتب.
- **`SessionManager`** (`core/session/session_manager.dart`): المصدر الوحيد للجلسة — `session` (ValueNotifier) و `current` و `isLoggedIn`. بيحدّث `PermissionsService` تلقائي. `clear()` بيمسح من غير تنقّل، و `expire()` بيمسح ويودّي على اللوجين برسالة "انتهت الجلسة".
- **`AuthInterceptor`** (`core/http/auth_interceptor.dart`): `QueuedInterceptor` — بيحط الـ Bearer، ولو جه 401 بيعمل refresh **مرة واحدة** (الـ queue هي الـ lock، فطلبات كتير بـ 401 = refresh واحد) وبيعيد الطلب بـ Dio منفصل. الـ refresh اترفض → `expire()`. السيرفر مش بيرد (نت) → الخطأ بيعدّي والجلسة بتفضل.
  - طلب مش عايزه يعمل refresh (login / logout) → `skipAuthRefresh: true`.
  - **ممنوع** أي منطق توكن في `base_api_consumer.dart` أو الـ Blocs.
- **الـ Splash**: بتنادي `GET /api/dashboard/auth/me/permissions` لو فيه جلسة، وبتحدّث الصلاحيات.
- **الـ Impersonation**: مفيش refresh token → الـ session بتخلص عند `expiresAtUtc` (Timer في `SessionManager`)، والبانر `ImpersonationBanner` متركّب في `MaterialApp.builder`.
- **الـ Logout**: `LogoutBloc` بيبعت `POST /api/auth/logout` بالـ refreshToken، وبيمسح محلي حتى لو الـ API فشل.
- الـ `deviceId` بيتولّد مرة واحدة في Hive (`HiveServiceImpl.getDeviceId`) ومش بيتمسح مع الـ logout.

## 8.1 الـ Drawer

التنقّل بين الموديولات عن طريق `AppDrawerShell` في `features/home/presentation/shared/drawer/` (مش `Scaffold.drawer`): المحتوى بيصغر ويتزحلق بـ animation والقائمة وراه، والعناصر بتظهر staggered.
- فتح/قفل: `AppDrawerShell.of(context).toggle()` أو سحب من الحافة.
- عنصر جديد → ضيفه في `app_drawer_items.dart` بشرط الصلاحية (`visibleFor`) ومفتاح ترجمة `drawer.*`.

---

## 6. الـ State Management (Bloc)

### 6.1 BaseState

كل الـ Blocs بتستخدم `BaseState<T>` من [base_state.dart](lib/core/bloc/base_state/base_state.dart) — **متعملش state class مخصوص**:

```dart
class XBloc extends Bloc<XEvent, BaseState<XResponse>> {
  final XDataSource _dataSource;
  XBloc(this._dataSource) : super(const BaseState()) {
    on<XEvent>(_onX);
  }
}
```

`BaseState` فيه: `status`, `errorMessage`, `data`, `items`, `metadata`, `failure`.

### 6.2 Status

`Status` enum من [status.dart](lib/core/enum/status.dart): `initial`, `loading`, `success`, `failure`, `isLoadingMore`, `isLoadingMoreFauilare`, `custom`.

### 6.3 القواعد

- `emit(state.copyWith(status: Status.loading))` الأول، وبعدين `fold`.
- البيانات الإضافية في `metadata` (زي `{'phone': event.phoneNumber}`).
- الـ Bloc **ممنوع** يعرف حاجة عن الـ UI — مفيش `BuildContext` ولا `Navigator` جواه.
- التنقّل والرسايل في `BlocListener` (ملف `<screen>_listener.dart`).
- للقوايم المقسّمة صفحات → استخدم `PaginatedBloc` / `PaginationHandler` الموجودين.

---

## 7. الـ Dependency Injection

`get_it` عن طريق [init.dart](lib/core/service_locator/init/init.dart). كل feature لها service locator:

```dart
class XServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    getIt.registerLazySingleton<XDataSource>(() => XDataSourceImpl(getIt()));
    getIt.registerFactory<XBloc>(() => XBloc(getIt()));
  }
}
```

**القاعدة**: `DataSource` → `registerLazySingleton`، `Bloc` → `registerFactory` (عشان كل شاشة تاخد instance جديد).

وبعدين سجّلها في `DI.execute()`.

> ترتيب التسجيل في `init.dart`: Shared → Auth → Theme → Clients → Contracts → Home → Representatives → AppUsers → Treasury → Suppliers → SubAccounts → Inventory → Shareholders. الـ `Shared` لازم الأول (فيه `SessionStorage` و `SessionManager` و `Dio`).

---

## 8. الـ Routing

`go_router` عن طريق [app_router.dart](lib/core/router/app_router.dart).

- المسارات كلها `static const String` في `AppRouter`.
- **ممنوع** string مكتوب inline: `context.go(AppRouter.login)` مش `context.go('/login')`.
- أي شاشة جديدة → ضيف المسار **و** الـ `GoRoute` بتاعه.

---

## 9. الـ Theme والألوان والنصوص

- الألوان: `AppColors` في [app_colors.dart](lib/core/theme/app_colors.dart). **ممنوع** `Color(0xFF...)` inline.
- النصوص: `AppTextTheme` في [app_text_theme.dart](lib/core/theme/app_text_theme.dart) — `h1`...`h4`, `body1`, `body2`, `caption`, `button`. كلها معمولة بـ `.sp` بالفعل.
- **ممنوع** `TextStyle(fontSize: 16)` من الصفر. استخدم `AppTextTheme.body1.copyWith(...)`.
- الخط: `Alexandria`.
- **الـ dark mode** (كحلي مش أسود):
  - الألوان المحايدة في `AppColors` (`mainAppColor`, `mainLight`, `bg*`, `text*`, `border*` والـ aliases بتاعتهم) **getters** بتتقلب حسب الوضع من `AppPalette.light` / `AppPalette.dark` في `app_colors.dart`. لون جديد بيفرق بين الوضعين → ضيفه في `AppPalette` الاتنين.
  - `AppColorsScope` في `MaterialApp.builder` هو اللي بيظبط `AppColors.isDark` وبيعيد بناء الشاشات لما الوضع يتغيّر. **متغيّرش `isDark` يدوي.**
  - الألوان دي مش `const`، فـ **ممنوع** تتحط جوه `const` widget أو كقيمة default لـ parameter — استخدم `Color? color` و `color ?? AppColors.textPrimary`.
  - أي style أو لون متخزّن `static` لازم يبقى **getter** (`static TextStyle get x =>`) مش field (`static TextStyle x =`) — الـ field بيتحسب مرة واحدة ويفضل بلون الوضع الفاتح.
  - الثيمين معمولين من `AppTheme._build(palette)` واحدة؛ أي تعديل في شكل عنصر بيتعمل هناك ويتطبّق على الوضعين.
  - **ممنوع** `Colors.white` / `Colors.black` كخلفية كارت أو لون نص عادي — استخدم `AppColors.bgSecondary` و `AppColors.textPrimary`. الأبيض مسموح بس فوق خلفية ملوّنة (header، زرار) أو ورا اللوجو.

---

## 9.1 تنسيق الأرقام والتواريخ

أي رقم أو تاريخ بيتعرض للمستخدم لازم يعدّي على `AppFormat` من [formatters.dart](lib/core/helpers/formatters.dart):

```dart
AppFormat.money(21000)        // 21,000 ج.م
AppFormat.number(21000)       // 21,000
AppFormat.date(dateTime)      // 2026/10/15
AppFormat.dateTime(dateTime)  // 2026/10/15 - 03:20 PM
AppFormat.parseDate(json['createdAt'])
AppFormat.whatsappNumber('01012345678')  // 201012345678
```

**ممنوع** `toString()` أو `NumberFormat`/`DateFormat` مباشرة في الشاشات.

---

## 10. اللغة والـ RTL

- التطبيق **عربي RTL** — `Directionality(textDirection: rtl)` متحطوط في `MaterialApp.builder`.
- `easy_localization` + `assets/translations/`.
- **ممنوع** نص عربي مكتوب inline في الـ UI. استخدم `'auth.title'.tr()`.
- استخدم `EdgeInsetsDirectional` و `start`/`end` بدل `left`/`right` في أي padding/alignment جديد.
- **استثناء**: رسايل الأخطاء الداخلية في `base_api_consumer.dart` عربية inline حالياً — ده الوضع القايم، متغيرهوش من غير ما تسأل.

---

## 11. قبل ما تخلّص أي شغل

1. `flutter analyze` — **لازم يبقى نضيف من الـ errors والـ warnings**.
2. تأكد إن الشاشة الجديدة متجرّبة ذهنياً على 3 مقاسات: 320px، 390px، تابلت 768px.
3. تأكد إن الكيبورد لما يفتح مفيش overflow.
4. متعملش `commit` ولا `push` إلا لما أطلب منك.

---

## 12. تحسينات متنفّذة

كل الاقتراحات اتنفّذت بتاريخ 2026-12-22. `flutter analyze` دلوقتي **نضيف تماماً** (من 69 مشكلة لـ صفر).

| # | كان إيه | اتعمل إيه |
|---|---|---|
| 1 | `uuid` و `hive` مستخدمين في الكود بس مش مكتوبين في `pubspec.yaml` (جايين transitive) | اتضافوا صراحةً في `dependencies` — `uuid: ^4.5.1` و `hive: ^2.2.3` |
| 2 | `core/datasource/generic_data_source.dart` ملف shim مكوّن من سطرين ومحدش بيستوردُه | اتمسح هو والفولدر |
| 3 | `core/constant/app_colors.dart` shim بيعمل re-export لـ `theme/app_colors.dart` | اتمسح — `AppColors` في `core/theme/` بس |
| 4 | `core/services/service_locator/services_imports.dart` shim مكرر | اتمسح هو والفولدر |
| 5 | `internet_connenction` (غلطة إملائية) و `isLoadingMoreFauilare` | بقوا `internet_connection` و `isLoadingMoreFailure`، والملف `internet_connection_cubit.dart` |
| 6 | `ApiConsumerImpl` فيه `maxRetries = maxRetries` (self-assignment) | بقى `this.maxRetries` و `this.retryDelay` |
| 7 | `isEnglish` و `isRussion` مش مستخدمين والتطبيق عربي بس | اتشالوا |
| 8 | أرقام الـ breakpoints (360 / 600) مكتوبة inline | [app_breakpoints.dart](lib/core/constant/app_breakpoints.dart) و `context_extension` بيستخدمه |
| 9 | `analysis_options.yaml` فيه الـ defaults بس | اتضاف 22 rule (const، final، avoid_print، unawaited_futures، trailing commas…) |
| 10 | `PaginationHandler` بينادي `bloc.emit()` من بره الـ Bloc (14 warning) | اتعمله refactor لـ callbacks: `currentState` + `onState`، والـ Bloc هو اللي بيعمل emit |
| 11 | `test/widget_test.dart` بيدوّر على `MyApp` — تست الـ counter الافتراضي | اتمسح |
| 12 | `TaqseetSupplierApp` في مشروع اسمه aleman | بقى `AlemanApp` |
| 13 | `core/constant/end_points.dart` shim بيعمل export لاسم `EndPoints` مش موجود | اتمسح |
| 14 | `saveAccessToken` متنادية من غير `await` — **race حقيقي**: الـ refresh كان بيرجع `true` قبل ما التوكن يتكتب | بقت `await` |
| 15 | `HiveServiceImpl` مش بيـ`implements IUserCache` رغم إن `shared_service_locator` بينادي `getCachedUserModel()` | الأربع methods اتكتبوا واتفتح `_userBox` |
| 16 | `_titleFade` / `_titleSlide` في الـ splash متعرّفين ومش مستخدمين | اتشالوا هما والـ animations بتاعتهم |
| 17 | dead code في `generic_data_source.dart` (شرط مستحيل يتحقق) | اتبسّط من غير تغيير في السلوك |
| 18 | `logger(message)` من غير نوع (`dynamic` ضمنياً) | بقت `Object? message` في الست دوال |

### حاجات لسه محتاجة قرارك

| الموضوع | التفاصيل |
|---|---|
| **التوجيه** | `main.dart` مقفول على `portraitUp`. لو عايز التابلت يشتغل landscape، ده لازم يتشال والشاشات تتظبط. سيبته زي ما هو. |
| **الـ Tests** | فولدر `test/` فاضي دلوقتي. ينفع نضيف unit tests للـ Blocs والـ DataSources. |
| **`PaginatedBloc.onState`** | الـ bloc ده بيعمل emit بنفسه فـ `onState` فيه `(_) {}`. لو عايزه يستخدم الـ handler بالكامل، مرّر `(next) => emit(next)` جوه event handler. |

## 13. ملخص سريع — الممنوعات

- ❌ أرقام مقاسات ثابتة من غير `.w`/`.h`/`.sp`/`.r`
- ❌ `Column` بمحتوى طويل من غير `SingleChildScrollView`
- ❌ `import` جوه ملف `part`
- ❌ state class مخصوص بدل `BaseState`
- ❌ `Dio` أو `ApiConsumer` مباشرة في الـ Bloc
- ❌ URL أو route أو لون أو نص عربي مكتوب inline
- ❌ package بتكرر حاجة موجودة بالفعل
- ❌ `BuildContext` جوه الـ Bloc
- ❌ `commit` / `push` من غير طلب
