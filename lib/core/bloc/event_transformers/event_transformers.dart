part of '../paginated_bloc/exports.dart';

/// ─────────────────────────────────────────────────────────────
/// Event transformers مبنية على rxdart (المشروع مفيهوش bloc_concurrency).
///
/// الأسماء نفس أسماء `bloc_concurrency` عشان لو الـ package اتضافت بعدين،
/// التغيير يبقى في الـ import بس.
/// ─────────────────────────────────────────────────────────────

/// بتأخّر الحدث [duration] وبتلغي اللي قبله لو جه حدث جديد — للبحث.
EventTransformer<E> debounce<E>(Duration duration) =>
    (events, mapper) => events.debounceTime(duration).switchMap(mapper);

/// بتلغي معالجة الحدث القديم لو جه حدث جديد — للتحميل والفلترة.
EventTransformer<E> restartable<E>() =>
    (events, mapper) => events.switchMap(mapper);

/// بتتجاهل أي حدث جديد طالما فيه واحد شغّال — للـ load more.
EventTransformer<E> droppable<E>() =>
    (events, mapper) => events.exhaustMap(mapper);

/// بتنفّذ الأحداث بالترتيب واحد ورا التاني — للأكشنز اللي بتعدّل بيانات.
EventTransformer<E> sequential<E>() =>
    (events, mapper) => events.asyncExpand(mapper);
