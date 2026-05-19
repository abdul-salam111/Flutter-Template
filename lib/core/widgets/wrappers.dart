import 'package:flutter/material.dart';

// ── UnfocusWrapper ───────────────────────────────────────────────────────────

class UnfocusWrapper extends StatelessWidget {
  final Widget child;
  const UnfocusWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

// ── KeyboardDismisser ────────────────────────────────────────────────────────

class KeyboardDismisser extends StatelessWidget {
  final Widget child;
  final bool dismissOnTap;
  final bool dismissOnVerticalDrag;

  const KeyboardDismisser({
    super.key,
    required this.child,
    this.dismissOnTap = true,
    this.dismissOnVerticalDrag = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: dismissOnTap ? () => FocusScope.of(context).unfocus() : null,
      onVerticalDragStart: dismissOnVerticalDrag
          ? (_) => FocusScope.of(context).unfocus()
          : null,
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

// ── ConditionalWrapper ───────────────────────────────────────────────────────

class ConditionalWrapper extends StatelessWidget {
  final bool condition;
  final Widget Function(Widget child) wrapper;
  final Widget child;

  const ConditionalWrapper({
    super.key,
    required this.condition,
    required this.wrapper,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => condition ? wrapper(child) : child;
}

// ── SafeAreaWrapper ──────────────────────────────────────────────────────────

class SafeAreaWrapper extends StatelessWidget {
  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;
  final EdgeInsets minimum;

  const SafeAreaWrapper({
    super.key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.minimum = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      minimum: minimum,
      child: child,
    );
  }
}

// ── PaddingWrapper ───────────────────────────────────────────────────────────

class PaddingWrapper extends StatelessWidget {
  final Widget child;
  final double? all;
  final double? horizontal;
  final double? vertical;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  const PaddingWrapper({
    super.key,
    required this.child,
    this.all,
    this.horizontal,
    this.vertical,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: left ?? horizontal ?? all ?? 0,
        right: right ?? horizontal ?? all ?? 0,
        top: top ?? vertical ?? all ?? 0,
        bottom: bottom ?? vertical ?? all ?? 0,
      ),
      child: child,
    );
  }
}
