import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'loading_indicator.dart';

// ── DebouncedTextField ────────────────────────────────────────────────────────

class DebouncedTextField extends StatefulWidget {
  final Duration debounceDuration;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final InputDecoration? decoration;
  final TextInputType? keyboardType;
  final int? maxLines;
  final String? hintText;

  const DebouncedTextField({
    super.key,
    required this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.controller,
    this.decoration,
    this.keyboardType,
    this.maxLines,
    this.hintText,
  });

  @override
  State<DebouncedTextField> createState() => _DebouncedTextFieldState();
}

class _DebouncedTextFieldState extends State<DebouncedTextField> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(widget.debounceDuration, () => widget.onChanged(query));
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      decoration: widget.decoration ??
          InputDecoration(
            hintText: widget.hintText,
            border: const OutlineInputBorder(),
          ),
      onChanged: _onChanged,
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
    );
  }
}

// ── DividerWithText ───────────────────────────────────────────────────────────

class DividerWithText extends StatelessWidget {
  final String text;
  final double thickness;
  final Color? color;
  final double spacing;

  const DividerWithText({
    super.key,
    required this.text,
    this.thickness = 1.0,
    this.color,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.grey;
    return Row(
      children: [
        Expanded(child: Divider(thickness: thickness, color: c)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Text(text, style: TextStyle(color: c)),
        ),
        Expanded(child: Divider(thickness: thickness, color: c)),
      ],
    );
  }
}

// ── CardWrapper ───────────────────────────────────────────────────────────────

class CardWrapper extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final double? elevation;
  final double borderRadius;
  final VoidCallback? onTap;

  const CardWrapper({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.elevation,
    this.borderRadius = 12.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: color,
      elevation: elevation,
      margin: margin,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius)),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16.0),
        child: child,
      ),
    );
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      );
    }
    return card;
  }
}

// ── ScrollToHide ──────────────────────────────────────────────────────────────

class ScrollToHide extends StatefulWidget {
  final Widget child;
  final ScrollController controller;
  final Duration duration;

  const ScrollToHide({
    super.key,
    required this.child,
    required this.controller,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  State<ScrollToHide> createState() => _ScrollToHideState();
}

class _ScrollToHideState extends State<ScrollToHide> {
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_listen);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_listen);
    super.dispose();
  }

  void _listen() {
    final dir = widget.controller.position.userScrollDirection;
    if (dir == ScrollDirection.forward && !_isVisible) {
      setState(() => _isVisible = true);
    } else if (dir == ScrollDirection.reverse && _isVisible) {
      setState(() => _isVisible = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: widget.duration,
      height: _isVisible ? kToolbarHeight : 0.0,
      child: Wrap(children: [widget.child]),
    );
  }
}

// ── PullToRefreshWrapper ──────────────────────────────────────────────────────

class PullToRefreshWrapper extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;

  const PullToRefreshWrapper({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(onRefresh: onRefresh, color: color, child: child);
  }
}

// ── StatusBarColor ────────────────────────────────────────────────────────────

class StatusBarColor extends StatelessWidget {
  final Widget child;
  final Color color;
  final Brightness brightness;

  const StatusBarColor({
    super.key,
    required this.child,
    required this.color,
    this.brightness = Brightness.dark,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: color,
        statusBarIconBrightness: brightness,
      ),
      child: child,
    );
  }
}

// ── GradientContainer ─────────────────────────────────────────────────────────

class GradientContainer extends StatelessWidget {
  final Widget child;
  final List<Color> colors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final double? borderRadius;
  final EdgeInsets? padding;

  const GradientContainer({
    super.key,
    required this.child,
    required this.colors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: begin, end: end),
        borderRadius:
            borderRadius != null ? BorderRadius.circular(borderRadius!) : null,
      ),
      child: child,
    );
  }
}

// ── PlaceholderBox ────────────────────────────────────────────────────────────

class PlaceholderBox extends StatelessWidget {
  final double? width;
  final double? height;
  final Color? color;
  final String? text;

  const PlaceholderBox({
    super.key,
    this.width,
    this.height,
    this.color,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 200,
      color: color ?? Colors.grey[300],
      child: Center(
        child: Text(text ?? 'Placeholder',
            style: TextStyle(color: Colors.grey[600])),
      ),
    );
  }
}

// ── LoadingOverlayStack (convenience wrapper using LoadingIndicator) ──────────

class LoadingStack extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingStack({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          const ColoredBox(
            color: Colors.black54,
            child: Center(child: LoadingIndicator(size: 30)),
          ),
      ],
    );
  }
}
