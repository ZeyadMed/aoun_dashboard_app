import 'package:equatable/equatable.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../treasury/models/voucher_model.dart';
import '../../../data/capital_classifications_data_source.dart';
import '../../../models/shareholder_change.dart';
import '../../../models/statement_models.dart';
import 'module_actions_bloc.dart';

enum ClassificationAction { save, delete }

sealed class ClassificationActionsEvent extends Equatable {
  const ClassificationActionsEvent();
}

/// إضافة تصنيف، أو تعديله لو [id] موجود.
class SaveClassificationEvent extends ClassificationActionsEvent {
  final int? id;
  final ClassificationRequest request;

  const SaveClassificationEvent(this.request, {this.id});

  @override
  List<Object?> get props => [id, request];
}

class DeleteClassificationEvent extends ClassificationActionsEvent {
  final int id;

  const DeleteClassificationEvent(this.id);

  @override
  List<Object?> get props => [id];
}

typedef ClassificationActionsState = BaseState<ClassificationAction>;

/// إضافة/تعديل/حذف تصنيف رأس مال. `metadata['result']` بعد الحفظ =
/// [CapitalClassification].
class ClassificationActionsBloc
    extends
        ModuleActionsBloc<ClassificationActionsEvent, ClassificationAction> {
  final CapitalClassificationsDataSource _dataSource;

  ClassificationActionsBloc(
    this._dataSource,
    ShareholderChangeNotifier changes,
  ) {
    onAction<SaveClassificationEvent>(
      action: (_) => ClassificationAction.save,
      request: (e) {
        final id = e.id;
        return id == null
            ? _dataSource.createClassification(e.request)
            : _dataSource.updateClassification(id, e.request);
      },
      onSuccess: (_, _) => changes.notify(ShareholderChange.classification),
    );
    onAction<DeleteClassificationEvent>(
      action: (_) => ClassificationAction.delete,
      request: (e) => _dataSource.deleteClassification(e.id),
      onSuccess: (_, _) => changes.notify(ShareholderChange.classification),
    );
  }

  CapitalClassification? get saved {
    final value = result;
    return value is CapitalClassification ? value : null;
  }
}
