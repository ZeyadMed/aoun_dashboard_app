import 'package:flutter/widgets.dart';

import '../service_locator/init/init.dart';
import 'session_manager.dart';

/// بيبني [child] من جديد (بالـ blocs والـ state) لما **المستخدم نفسه**
/// يتغيّر: الدخول بحساب مندوب أو الرجوع منه.
///
/// محتاجينه في الشاشات اللي بتفضل مفتوحة تحت غيرها (الرئيسية)، عشان الـ
/// providers والبيانات متفضلش بتاعة المستخدم القديم.
///
/// تجديد التوكن مش بيعيد البناء. وعند الخروج (مفيش جلسة) الشاشة بتفضل زي
/// ما هي لحد ما الـ listener يودّي للدخول — الـ `LogoutBloc` نفسه جواها.
class SessionUserScope extends StatefulWidget {
  const SessionUserScope({super.key, required this.child});

  final Widget child;

  @override
  State<SessionUserScope> createState() => _SessionUserScopeState();
}

class _SessionUserScopeState extends State<SessionUserScope> {
  final SessionManager _sessions = getIt<SessionManager>();
  late String? _userId = _sessions.current?.userId;

  @override
  void initState() {
    super.initState();
    _sessions.session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    _sessions.session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    final userId = _sessions.current?.userId;
    if (userId == null || userId == _userId) return;
    setState(() => _userId = userId);
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: ValueKey(_userId), child: widget.child);
}
