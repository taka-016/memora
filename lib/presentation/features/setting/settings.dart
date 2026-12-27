import 'package:memora/presentation/features/setting/calendar_default_group_setting.dart';
import 'package:memora/presentation/features/setting/calendar_display_setting.dart';
import 'package:memora/presentation/features/setting/calendar_notification_setting.dart';
import 'package:memora/presentation/features/setting/theme_mode_setting.dart';
import 'package:memora/presentation/features/setting/calendar_default_duration_setting.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import 'package:memora/application/usecases/android_widget/update_android_widget_interval_usecase.dart';

final androidWidgetUpdateIntervalProvider =
    AsyncNotifierProvider.autoDispose<
      AndroidWidgetUpdateIntervalNotifier,
      AndroidWidgetUpdateIntervalState
    >(AndroidWidgetUpdateIntervalNotifier.new, retry: (_, _) => null);

class AndroidWidgetUpdateIntervalState extends Equatable {
  const AndroidWidgetUpdateIntervalState({
    required this.interval,
    this.isSaving = false,
    this.operationRevision = 0,
  });

  final AndroidWidgetUpdateInterval interval;
  final bool isSaving;
  final int operationRevision;

  @override
  List<Object?> get props => [interval, isSaving, operationRevision];
}

class AndroidWidgetUpdateIntervalNotifier
    extends AsyncNotifier<AndroidWidgetUpdateIntervalState> {
  @override
  Future<AndroidWidgetUpdateIntervalState> build() async {
    final interval = await ref
        .read(androidWidgetUpdateIntervalStorageProvider)
        .load();
    return AndroidWidgetUpdateIntervalState(interval: interval);
  }

  Future<bool> save(AndroidWidgetUpdateInterval interval) async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.isSaving ||
        currentState.interval == interval) {
      return false;
    }

    final keepAliveLink = ref.keepAlive();
    final operationRevision = currentState.operationRevision + 1;
    state = AsyncData(
      AndroidWidgetUpdateIntervalState(
        interval: currentState.interval,
        isSaving: true,
        operationRevision: operationRevision,
      ),
    );
    try {
      await ref
          .read(updateAndroidWidgetIntervalUsecaseProvider)
          .execute(interval);
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData(
        AndroidWidgetUpdateIntervalState(
          interval: interval,
          operationRevision: operationRevision,
        ),
      );
      return true;
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(
          AndroidWidgetUpdateIntervalState(
            interval: currentState.interval,
            operationRevision: operationRevision,
          ),
        );
      }
      rethrow;
    } finally {
      keepAliveLink.close();
    }
  }
}

class Settings extends ConsumerWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      key: const Key('settings'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('設定', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _buildCategory(
            title: 'カレンダー',
            children: const [
              CalendarDisplaySetting(),
              CalendarDefaultGroupSetting(),
              CalendarDefaultDurationSetting(),
              CalendarNotificationSetting(),
              CalendarNotificationStatusView(),
            ],
          ),
          _buildCategory(
            title: 'Androidウィジェット',
            children: [_buildAndroidWidgetUpdateIntervalSetting(context, ref)],
          ),
          _buildCategory(title: '表示', children: const [ThemeModeSetting()]),
        ],
      ),
    );
  }

  Widget _buildCategory({
    required String title,
    required List<Widget> children,
  }) =>
      _SettingsCategory(key: ValueKey(title), title: title, children: children);

  Widget _buildAndroidWidgetUpdateIntervalSetting(
    BuildContext context,
    WidgetRef ref,
  ) {
    final intervalState = ref.watch(androidWidgetUpdateIntervalProvider);
    final setting = intervalState.value;
    if (setting == null) {
      return _buildLoadingOrRetry(
        hasError: intervalState.hasError,
        errorMessage: 'ウィジェット更新間隔を取得できませんでした',
        onRetry: () => ref.invalidate(androidWidgetUpdateIntervalProvider),
      );
    }

    return DropdownMenuFormField<AndroidWidgetUpdateInterval>(
      selectOnly: true,
      menuStyle: const MenuStyle(alignment: AlignmentDirectional.bottomStart),
      requestFocusOnTap: false,
      expandedInsets: EdgeInsets.zero,
      key: ValueKey((setting.interval, setting.operationRevision)),
      initialSelection: setting.interval,
      label: const Text('更新間隔'),
      decorationBuilder: (context, controller) =>
          const InputDecoration(border: OutlineInputBorder()),
      dropdownMenuEntries: AndroidWidgetUpdateInterval.values
          .map(
            (interval) => DropdownMenuEntry<AndroidWidgetUpdateInterval>(
              value: interval,
              label: interval.label,
            ),
          )
          .toList(),
      enabled: !setting.isSaving,
      onSelected: (interval) async {
        if (interval == null) {
          return;
        }
        try {
          final saved = await ref
              .read(androidWidgetUpdateIntervalProvider.notifier)
              .save(interval);
          if (!saved || !context.mounted) {
            return;
          }
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('ウィジェット更新間隔を保存しました')));
        } catch (_) {
          if (!context.mounted) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ウィジェット更新間隔を保存できませんでした')),
          );
        }
      },
    );
  }

  Widget _buildLoadingOrRetry({
    required bool hasError,
    required String errorMessage,
    required VoidCallback onRetry,
  }) {
    if (hasError) {
      return Row(
        children: [
          Expanded(child: Text(errorMessage)),
          TextButton(onPressed: onRetry, child: const Text('再試行')),
        ],
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

class _SettingsCategory extends StatefulWidget {
  const _SettingsCategory({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  State<_SettingsCategory> createState() => _SettingsCategoryState();
}

class _SettingsCategoryState extends State<_SettingsCategory> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: InputDecorator(
            decoration: InputDecoration(
              label: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(widget.title)),
                      const SizedBox(width: 8),
                      Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    ],
                  ),
                ),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              floatingLabelStyle: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
              contentPadding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Visibility(
                visible: _isExpanded,
                maintainState: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.children,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 8,
          right: 8,
          height: 48,
          child: Semantics(
            label: widget.title,
            button: true,
            expanded: _isExpanded,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _isExpanded = !_isExpanded),
            ),
          ),
        ),
      ],
    );
  }
}
