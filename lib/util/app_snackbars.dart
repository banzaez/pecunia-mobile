import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

/// Standard floating snackbar with the app's typography and margins.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  double bottomMargin = 16,
  Color? backgroundColor,
  Color? textColor,
  Duration duration = const Duration(seconds: 4),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: AppTextStyle.bodyMd(color: textColor)),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      duration: duration,
      persist: false,
      backgroundColor: backgroundColor,
      action: action,
    ),
  );
}

const undoDuration = Duration(seconds: 6);

/// Keep independent deadlines for consecutive actions, including those performed
/// in a sheet that closes immediately after a successful deletion.
final _undoHosts = Expando<_UndoHost>();

void showAppUndoSnackBar(
  BuildContext context, {
  required String message,
  required FutureOr<void> Function() onUndo,
  double bottomMargin = 16,
}) {
  prepareUndoNotice(context, message, bottomMargin: bottomMargin)(onUndo);
}

/// Capture the host before an async mutation removes the originating row.
void Function(FutureOr<void> Function()) prepareUndoNotice(
  BuildContext context,
  String message, {
  double bottomMargin = 16,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l = AppLocalizations.of(context);
  return (onUndo) {
    final action = _UndoAction(message, l.undoAction, bottomMargin, () async {
      try {
        await onUndo();
      } catch (_) {
        if (messenger?.mounted == true) {
          messenger!.showSnackBar(SnackBar(content: Text(l.error)));
        }
      }
    });
    scheduleMicrotask(() {
      if (!overlay.mounted) return;
      final host = _undoHosts[overlay] ??= _UndoHost(overlay);
      host.add(action);
    });
  };
}

class _UndoAction {
  _UndoAction(this.message, this.label, this.margin, this.restore);
  final String message, label;
  final double margin;
  final Future<void> Function() restore;
  final deadline = DateTime.now().add(undoDuration);
}

class _UndoHost {
  _UndoHost(this.overlay);
  final OverlayState overlay;
  final actions = <_UndoAction>[];
  late final entry = OverlayEntry(maintainState: true, builder: build);

  void add(_UndoAction action) {
    actions.add(action);
    if (actions.length == 1) {
      overlay.insert(entry);
    } else {
      entry.markNeedsBuild();
    }
  }

  void remove(_UndoAction action) {
    if (!actions.remove(action)) return;
    if (actions.isEmpty) {
      _undoHosts[overlay] = null;
      entry.remove();
      entry.dispose();
    } else {
      entry.markNeedsBuild();
    }
  }

  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height =
        media.size.height - media.viewInsets.bottom - media.padding.vertical;
    final margin = actions.fold<double>(16, (m, a) => math.max(m, a.margin));
    return PositionedDirectional(
      start: 12,
      end: 12,
      bottom:
          media.viewInsets.bottom +
          math.min(
            math.max(margin, media.padding.bottom + 8),
            math.max(0, height * .25),
          ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 540,
            maxHeight: math.max(0, height * .45),
          ),
          child: SingleChildScrollView(
            reverse: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final action in actions)
                  _UndoNotice(
                    key: ObjectKey(action),
                    action: action,
                    dismiss: () => remove(action),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UndoNotice extends StatefulWidget {
  const _UndoNotice({super.key, required this.action, required this.dismiss});
  final _UndoAction action;
  final VoidCallback dismiss;
  @override
  State<_UndoNotice> createState() => _UndoNoticeState();
}

class _UndoNoticeState extends State<_UndoNotice> {
  late final Timer timer;
  int seconds = undoDuration.inSeconds;
  bool closed = false;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = math.min(
        undoDuration.inSeconds - timer.tick,
        (widget.action.deadline.difference(DateTime.now()).inMilliseconds /
                1000)
            .ceil(),
      );
      if (left <= 0) {
        close(false);
      } else {
        setState(() => seconds = left);
      }
    });
  }

  void close(bool undo) {
    if (closed) return;
    closed = true;
    timer.cancel();
    widget.dismiss();
    if (undo && DateTime.now().isBefore(widget.action.deadline)) {
      unawaited(widget.action.restore());
    }
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        elevation: 5,
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 28,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CircularProgressIndicator(
                        value: seconds / undoDuration.inSeconds,
                        strokeWidth: 2.4,
                        color: colors.inversePrimary,
                        backgroundColor: colors.onInverseSurface.withValues(
                          alpha: .18,
                        ),
                      ),
                    ),
                    Text(
                      '$seconds',
                      style: TextStyle(
                        color: colors.onInverseSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.action.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodyMd(color: colors.onInverseSurface),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .36,
                ),
                child: TextButton(
                  onPressed: () => close(true),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.inversePrimary,
                  ),
                  child: Text(widget.action.label, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showAppErrorSnackBar(
  BuildContext context,
  String message, {
  double bottomMargin = 16,
}) {
  showAppSnackBar(
    context,
    message,
    bottomMargin: bottomMargin,
    backgroundColor: AppColors.errorContainer(context),
    textColor: AppColors.onErrorContainer(context),
  );
}

void showAppSuccessSnackBar(
  BuildContext context,
  String message, {
  double bottomMargin = 16,
}) {
  showAppSnackBar(
    context,
    message,
    bottomMargin: bottomMargin,
    backgroundColor: AppColors.incomeContainerColor(context),
    textColor: AppColors.onIncomeContainerColor(context),
  );
}
