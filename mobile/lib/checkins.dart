import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const reminderChannel = MethodChannel('dev.spendex/journal');

Future<void> reminderSettings(BuildContext context) async {
  final existing = await reminderChannel.invokeListMethod<int>('times') ?? [];
  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
  bool enabled = existing.length == 2;
  final times = enabled ? [...existing] : [480, 1320];
  final result = await showDialog<List<int>>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        title: const Text('Daily reminders'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'A private prompt to open Spendex. Amounts and merchants stay inside your journal. Android may delay reminders. Times are in IST.',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remind me'),
                value: enabled,
                onChanged: (v) => update(() => enabled = v),
              ),
              if (enabled)
                for (int i = 0; i < 2; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(i == 0 ? 'Morning' : 'Evening'),
                    trailing: Text(
                      TimeOfDay(
                        hour: times[i] ~/ 60,
                        minute: times[i] % 60,
                      ).format(ctx),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay(
                          hour: times[i] ~/ 60,
                          minute: times[i] % 60,
                        ),
                      );
                      if (picked != null && ctx.mounted)
                        update(
                          () => times[i] = picked.hour * 60 + picked.minute,
                        );
                    },
                  ),
              if (enabled && times.first >= times.last)
                const Text('Morning must come before evening.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: enabled && times.first >= times.last
                ? null
                : () => Navigator.pop(dialog, enabled ? times : <int>[]),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  if (result == null || !context.mounted) return;
  final ok =
      await reminderChannel.invokeMethod<bool>('schedule', {'times': result}) ??
      false;
  if (context.mounted)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !ok
              ? 'Notification permission needed.'
              : result.isEmpty
              ? 'Reminders off'
              : 'Reminders saved. Check Android notification settings if silenced.',
        ),
      ),
    );
}
