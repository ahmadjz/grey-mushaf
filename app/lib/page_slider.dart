import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mushaf_index.dart';
import 'quran_index.dart';

class PageSlider extends StatefulWidget {
  const PageSlider({
    super.key,
    required this.page,
    required this.index,
    required this.foreground,
    required this.surface,
    required this.enabled,
    required this.onPointerHeld,
    required this.onPointerReleased,
    required this.onUse,
    required this.onJump,
  });

  static const height = 48.0;
  static const _lastPage = 604;

  final int page;
  final QuranIndex? index;
  final Color foreground;
  final Color surface;
  final bool enabled;
  final ValueChanged<int> onPointerHeld;
  final ValueChanged<int> onPointerReleased;
  final VoidCallback onUse;
  final ValueChanged<int> onJump;

  @override
  State<PageSlider> createState() => PageSliderState();
}

class PageSliderState extends State<PageSlider> {
  final _focus = FocusNode(debugLabel: 'Page slider');
  int? _pointer;
  int? _preview;
  double _startX = 0;

  String _label(int page) {
    final surah = widget.index?.place(page).surah;
    return 'صفحة $page${surah == null ? '' : ' - سورة ${surahNames[surah - 1]}'}';
  }

  int _pageAt(double x, double width) =>
      1 + ((1 - x / width).clamp(0, 1) * (PageSlider._lastPage - 1)).round();

  void _down(PointerDownEvent event) {
    if (!widget.enabled ||
        _pointer != null ||
        event.buttons != kPrimaryButton) {
      return;
    }
    _pointer = event.pointer;
    _startX = event.localPosition.dx;
    widget.onPointerHeld(event.pointer);
  }

  void _move(PointerMoveEvent event, double width) {
    if (_pointer != event.pointer) return;
    final x = event.localPosition.dx;
    if (_preview == null) {
      if ((x - _startX).abs() <= kTouchSlop) return;
      _focus.requestFocus();
      widget.onUse();
    }
    final page = _pageAt(x, width);
    if (_preview != page) setState(() => _preview = page);
  }

  void _finish({int? destination}) {
    final pointer = _pointer;
    if (pointer == null) return;
    final wasDragging = _preview != null;
    _pointer = null;
    if (wasDragging) {
      setState(() => _preview = null);
      widget.onUse();
    }
    widget.onPointerReleased(pointer);
    if (wasDragging && widget.enabled && destination != null) {
      widget.onJump(destination);
    }
  }

  void cancelDrag() => _finish();

  void _adjust(int delta) {
    final page = widget.page + delta;
    if (!widget.enabled ||
        _pointer != null ||
        page < 1 ||
        page > PageSlider._lastPage) {
      return;
    }
    widget.onUse();
    widget.onJump(page);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => 1,
      LogicalKeyboardKey.arrowRight => -1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    _adjust(delta);
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    if (_pointer case final pointer?) widget.onPointerReleased(pointer);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _preview ?? widget.page;
    final canDecrease = widget.enabled && _preview == null && page > 1;
    final canIncrease =
        widget.enabled && _preview == null && page < PageSlider._lastPage;
    final position = 1 - (page - 1) / (PageSlider._lastPage - 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 0) return const SizedBox.shrink();
        final thumbSize = math.min(width, 14.0);
        final thumbLeft = (width * position - thumbSize / 2).clamp(
          0.0,
          width - thumbSize,
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                excluding: !widget.enabled,
                child: Semantics(
                  container: true,
                  slider: true,
                  label: 'الانتقال إلى صفحة',
                  textDirection: TextDirection.rtl,
                  value: _label(page),
                  decreasedValue: canDecrease ? _label(page - 1) : null,
                  increasedValue: canIncrease ? _label(page + 1) : null,
                  onDecrease: canDecrease ? () => _adjust(-1) : null,
                  onIncrease: canIncrease ? () => _adjust(1) : null,
                  child: Focus(
                    focusNode: _focus,
                    canRequestFocus: widget.enabled,
                    onKeyEvent: _key,
                    onFocusChange: (_) => setState(() {}),
                    child: Listener(
                      key: const ValueKey('page-slider-band'),
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: _down,
                      onPointerMove: (event) => _move(event, width),
                      onPointerUp: (event) {
                        if (_pointer == event.pointer) {
                          _finish(
                            destination: _pageAt(event.localPosition.dx, width),
                          );
                        }
                      },
                      onPointerCancel: (event) {
                        if (_pointer == event.pointer) cancelDrag();
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 2,
                            color: widget.foreground.withValues(alpha: .38),
                          ),
                          Positioned(
                            left: thumbLeft,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                color: widget.foreground,
                                shape: BoxShape.circle,
                                border: _focus.hasFocus
                                    ? Border.all(
                                        color: widget.surface,
                                        width: 2,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_preview != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: PageSlider.height,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Align(
                      alignment: Alignment(position * 2 - 1, 0),
                      child: Material(
                        color: widget.surface,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            _label(page),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(color: widget.foreground),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
