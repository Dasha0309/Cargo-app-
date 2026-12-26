import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/cargo_status.dart';
import '../models/status_history.dart';

/// 5 төлөвийг дарааллаар нь, орсон огноотой нь харуулна.
class StatusHistoryList extends StatelessWidget {
  const StatusHistoryList({super.key, required this.history});

  final List<StatusHistory> history;

  /// Орсон төлөвт тэмдэг, огноо тавина. Ороогүй бол саарал зураас.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dates = {for (final item in history) item.status: item.changedAt};
    return Column(
      children: [
        for (final status in CargoStatus.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              dates.containsKey(status)
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: dates.containsKey(status)
                  ? colors.primary
                  : colors.outline,
            ),
            title: Text(status.label),
            trailing: Text(
              dates.containsKey(status) ? formatDate(dates[status]!) : '—',
            ),
          ),
      ],
    );
  }
}
