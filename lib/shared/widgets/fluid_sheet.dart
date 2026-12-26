import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// A single sheet entry mounted inside [FluidSheetHost].
class _FluidSheetEntry {
  _FluidSheetEntry({
    required this.builder,
    required this.dismissible,
    required this.completer,
  });

  final WidgetBuilder builder;
  final bool dismissible;
  final Completer<Object?> completer;
}

/// Drives the continuous sheet gesture: `progress` is 1 when fully open and
/// moves toward 0 as the user drags down, simultaneously receding the
/// background and fading the backdrop blur.
class FluidSheetController extends ChangeNotifier {
  FluidSheetController({required TickerProvider vsync})
      : _animation = AnimationController(
          vsync: vsync,
          duration: AppMotion.sheetOpen,
          reverseDuration: AppMotion.sheetClose,
        ) {
    _animation.addListener(notifyListeners);
    _animation.addStatusListener(_onStatus);
  }

  final AnimationController _animation;
  _FluidSheetEntry? _entry;
  Object? _pendingResult;

  double get progress => _animation.value;
  bool get hasEntry => _entry != null;
  bool get isDismissible => _entry?.dismissible ?? true;

  Future<T?> show<T>(
    WidgetBuilder builder, {
    required bool dismissible,
  }) {
    if (_entry != null) {
      _finish();
    }
    final completer = Completer<Object?>();
    _entry = _FluidSheetEntry(
      builder: builder,
      dismissible: dismissible,
      completer: completer,
    );
    _animation.value = 0;
    _animation.animateTo(1.0, curve: AppMotion.expoOut);
    notifyListeners();
    return completer.future.then((value) => value as T?);
  }

  void beginDrag() => _animation.stop();

  void updateDrag(double progress) {
    _animation.value = progress.clamp(0.0, 1.0);
    notifyListeners();
  }

  void endDrag(bool shouldClose) {
    if (shouldClose) {
      close();
    } else {
      _animation.animateTo(1.0, curve: AppMotion.expoOut);
    }
  }

  void close([Object? result]) {
    if (_entry == null) return;
    _pendingResult = result;
    if (_animation.value <= 0.001) {
      _finish();
      return;
    }
    _animation.animateBack(
      0.0,
      duration: AppMotion.sheetClose,
      curve: AppMotion.quartIn,
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _entry != null) {
      _finish();
    }
  }

  void _finish() {
    final entry = _entry;
    if (entry == null) return;
    _entry = null;
    if (!entry.completer.isCompleted) {
      entry.completer.complete(_pendingResult);
    }
    _pendingResult = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _animation.removeListener(notifyListeners);
    _animation.removeStatusListener(_onStatus);
    _animation.dispose();
    super.dispose();
  }
}

class _FluidSheetScope extends InheritedNotifier<FluidSheetController> {
  const _FluidSheetScope({
    required super.notifier,
    required super.child,
  });

  static FluidSheetController? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<_FluidSheetScope>()
      ?.notifier;
}

/// Wraps the entire app navigator so every [showFluidSheet] call recedes the
/// live page behind it instead of pushing a separate route.
class FluidSheetHost extends StatefulWidget {
  const FluidSheetHost({super.key, required this.child});

  final Widget child;

  static FluidSheetController of(BuildContext context) {
    final controller = _FluidSheetScope.maybeOf(context);
    if (controller == null) {
      throw FlutterError(
        'showFluidSheet() requires a FluidSheetHost above the caller.',
      );
    }
    return controller;
  }

  @override
  State<FluidSheetHost> createState() => _FluidSheetHostState();
}

class _FluidSheetHostState extends State<FluidSheetHost>
    with TickerProviderStateMixin {
  late final FluidSheetController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FluidSheetController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FluidSheetScope(
      notifier: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final p = _controller.progress;
          final entry = _controller._entry;
          return PopScope<Object?>(
            canPop: entry == null || entry.dismissible,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              if (entry != null && entry.dismissible) _controller.close();
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform(
                  transform: Matrix4.identity()
                    ..translateByDouble(0.0, 12 * p, 0.0, 1.0)
                    ..scaleByDouble(1.0 - 0.055 * p, 1.0 - 0.055 * p, 1.0, 1.0),
                  alignment: Alignment.topCenter,
                  child: ClipRRect(
                    borderRadius: BorderRadius.lerp(
                      BorderRadius.zero,
                      BorderRadius.circular(26),
                      p,
                    )!,
                    child: child,
                  ),
                ),
                if (p > 0.001)
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14 * p, sigmaY: 14 * p),
                      child: GestureDetector(
                        key: const ValueKey<String>('fluid_sheet_scrim'),
                        onTap: _controller.isDismissible
                            ? () {
                                unawaited(AppHaptics.selection());
                                _controller.close();
                              }
                            : null,
                        behavior: HitTestBehavior.opaque,
                        child: ColoredBox(
                          color: AppColors.scrim.withValues(alpha: 0.58 * p),
                        ),
                      ),
                    ),
                  ),
                if (entry != null)
                  _SheetLayer(
                    controller: _controller,
                    entry: entry,
                  ),
              ],
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _SheetLayer extends StatefulWidget {
  const _SheetLayer({
    required this.controller,
    required this.entry,
  });

  final FluidSheetController controller;
  final _FluidSheetEntry entry;

  @override
  State<_SheetLayer> createState() => _SheetLayerState();
}

class _SheetLayerState extends State<_SheetLayer> {
  double _dragExtent = 0;
  bool _armed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final entry = widget.entry;
    final p = controller.progress;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight =
        MediaQuery.sizeOf(context).height * 0.90 - keyboardInset;
    final maxDrag = MediaQuery.sizeOf(context).height * 0.34;

    return Positioned.fill(
      child: AnimatedPadding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        duration: AppMotion.tap,
        curve: AppMotion.quartOut,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(0, (1 - p) * 96),
            child: RepaintBoundary(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxSheetHeight),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border(
                      top: BorderSide(color: theme.dividerColor, width: 1),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24 * p),
                        blurRadius: 40,
                        offset: const Offset(0, -12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHandle(controller, entry, maxDrag),
                      Flexible(
                        child: entry.builder(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHandle(
    FluidSheetController controller,
    _FluidSheetEntry entry,
    double maxDrag,
  ) {
    return GestureDetector(
      key: const ValueKey<String>('fluid_sheet_handle'),
      behavior: HitTestBehavior.opaque,
      onLongPressStart: entry.dismissible
          ? (_) async {
              setState(() => _armed = true);
              await AppHaptics.medium();
            }
          : null,
      onLongPressEnd: entry.dismissible
          ? (_) {
              if (_dragExtent == 0) {
                setState(() => _armed = false);
              }
            }
          : null,
      onVerticalDragStart: entry.dismissible
          ? (_) {
              controller.beginDrag();
              setState(() => _dragExtent = 0);
            }
          : null,
      onVerticalDragUpdate: entry.dismissible
          ? (details) {
              _dragExtent = (_dragExtent + details.delta.dy).clamp(0.0, maxDrag);
              controller.updateDrag(1 - _dragExtent / maxDrag);
            }
          : null,
      onVerticalDragEnd: entry.dismissible
          ? (details) {
              final velocity = details.primaryVelocity ?? 0;
              final threshold = _armed ? 0.84 : 0.72;
              final shouldClose = velocity > 700 || controller.progress < threshold;
              _dragExtent = 0;
              setState(() => _armed = false);
              controller.endDrag(shouldClose);
            }
          : null,
      onVerticalDragCancel: () {
        _dragExtent = 0;
        setState(() => _armed = false);
        controller.endDrag(false);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.tap,
            curve: AppMotion.quartOut,
            width: _armed ? 54 : 40,
            height: 4.5,
            decoration: BoxDecoration(
              color: _armed
                  ? AppColors.brassBright
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents a bottom-anchored fluid sheet above the current page.
/// All dialogs in the app must go through this function.
Future<T?> showFluidSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool dismissible = true,
}) {
  return FluidSheetHost.of(context).show<T>(
    builder,
    dismissible: dismissible,
  );
}
