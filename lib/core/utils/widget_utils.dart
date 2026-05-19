import 'package:flutter/material.dart';

// ── Widget Extensions ─────────────────────────────────────────────────────────

extension WidgetExtensions on Widget {
  Widget withPadding(EdgeInsets padding) =>
      Padding(padding: padding, child: this);

  Widget withMargin(EdgeInsets margin) =>
      Container(margin: margin, child: this);

  Widget showIf(bool condition) =>
      condition ? this : const SizedBox.shrink();

  Widget onTap(VoidCallback onTap, {bool opaque = true}) => GestureDetector(
        onTap: onTap,
        behavior:
            opaque ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        child: this,
      );

  Widget center() => Center(child: this);

  Widget withBorder({
    Color color = Colors.black,
    double width = 1.0,
    BorderRadius? borderRadius,
  }) =>
      Container(
        decoration: BoxDecoration(
          border: Border.all(color: color, width: width),
          borderRadius: borderRadius,
        ),
        child: this,
      );

  Widget withBackground(Color color, {BorderRadius? borderRadius}) =>
      Container(
        decoration: BoxDecoration(color: color, borderRadius: borderRadius),
        child: this,
      );

  Widget withTooltip(String message, {double height = 32}) => Tooltip(
        message: message,
        constraints: BoxConstraints(minHeight: height),
        child: this,
      );

  Widget withSize({double? width, double? height}) =>
      SizedBox(width: width, height: height, child: this);

  Widget expanded({int flex = 1}) => Expanded(flex: flex, child: this);

  Widget flexible({int flex = 1, FlexFit fit = FlexFit.loose}) =>
      Flexible(flex: flex, fit: fit, child: this);

  Widget withHero({required String tag}) => Hero(tag: tag, child: this);

  Widget withRotation(double angle, {Offset? origin}) =>
      Transform.rotate(angle: angle, origin: origin, child: this);

  Widget withScale(double scale, {Offset? origin}) =>
      Transform.scale(scale: scale, origin: origin, child: this);

  Widget withTranslation(Offset offset) =>
      Transform.translate(offset: offset, child: this);

  Widget withFadeAnimation(AnimationController controller) =>
      FadeTransition(opacity: controller, child: this);

  Widget withOpacity(double opacity) => Opacity(opacity: opacity, child: this);

  Widget align(Alignment alignment) => Align(alignment: alignment, child: this);

  Widget withShadow({
    Color color = Colors.black26,
    double blurRadius = 4.0,
    Offset offset = Offset.zero,
    double spreadRadius = 0.0,
  }) =>
      Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: blurRadius,
              offset: offset,
              spreadRadius: spreadRadius,
            )
          ],
        ),
        child: this,
      );

  Widget withRoundedCorners(double radius) =>
      ClipRRect(borderRadius: BorderRadius.circular(radius), child: this);

  Widget onLongPress(VoidCallback onLongPress, {bool opaque = true}) =>
      GestureDetector(
        onLongPress: onLongPress,
        behavior:
            opaque ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        child: this,
      );

  Widget onDoubleTap(VoidCallback onDoubleTap, {bool opaque = true}) =>
      GestureDetector(
        onDoubleTap: onDoubleTap,
        behavior:
            opaque ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        child: this,
      );

  Widget withInkWell({
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    VoidCallback? onDoubleTap,
    BorderRadius? borderRadius,
  }) =>
      InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onDoubleTap: onDoubleTap,
        borderRadius: borderRadius,
        child: this,
      );

  Widget positioned({
    double? top,
    double? bottom,
    double? left,
    double? right,
    double? width,
    double? height,
  }) =>
      Positioned(
        top: top,
        bottom: bottom,
        left: left,
        right: right,
        width: width,
        height: height,
        child: this,
      );

  Widget withAspectRatio(double aspectRatio) =>
      AspectRatio(aspectRatio: aspectRatio, child: this);

  Widget constrained({
    double? minWidth,
    double? maxWidth,
    double? minHeight,
    double? maxHeight,
  }) =>
      ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minWidth ?? 0.0,
          maxWidth: maxWidth ?? double.infinity,
          minHeight: minHeight ?? 0.0,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: this,
      );

  Widget fitted({
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
  }) =>
      FittedBox(fit: fit, alignment: alignment, child: this);

  Widget clipOval() => ClipOval(child: this);

  Widget asCard({
    Color? color,
    double? elevation,
    ShapeBorder? shape,
    EdgeInsets? margin,
    Clip? clipBehavior,
  }) =>
      Card(
        color: color,
        elevation: elevation,
        shape: shape,
        margin: margin,
        clipBehavior: clipBehavior ?? Clip.none,
        child: this,
      );

  Widget safeArea({
    bool top = true,
    bool bottom = true,
    bool left = true,
    bool right = true,
  }) =>
      SafeArea(top: top, bottom: bottom, left: left, right: right, child: this);

  Widget scrollable({
    Axis scrollDirection = Axis.vertical,
    ScrollPhysics? physics,
    EdgeInsets? padding,
  }) =>
      SingleChildScrollView(
        scrollDirection: scrollDirection,
        physics: physics,
        padding: padding,
        child: this,
      );

  Widget visible(bool visible, {Widget? replacement}) => Visibility(
        visible: visible,
        replacement: replacement ?? const SizedBox.shrink(),
        child: this,
      );

  Widget decorated(BoxDecoration decoration) =>
      DecoratedBox(decoration: decoration, child: this);

  Widget withGradient(Gradient gradient, {BorderRadius? borderRadius}) =>
      Container(
        decoration:
            BoxDecoration(gradient: gradient, borderRadius: borderRadius),
        child: this,
      );

  Widget intrinsicHeight() => IntrinsicHeight(child: this);
  Widget intrinsicWidth() => IntrinsicWidth(child: this);

  Widget absorbPointer({bool absorbing = true}) =>
      AbsorbPointer(absorbing: absorbing, child: this);

  Widget ignorePointer({bool ignoring = true}) =>
      IgnorePointer(ignoring: ignoring, child: this);

  Widget withSlideAnimation(Animation<Offset> position) =>
      SlideTransition(position: position, child: this);

  Widget withScaleAnimation(Animation<double> scale) =>
      ScaleTransition(scale: scale, child: this);

  Widget withRotationAnimation(Animation<double> turns) =>
      RotationTransition(turns: turns, child: this);

  Widget container({
    double? width,
    double? height,
    Color? color,
    EdgeInsets? padding,
    EdgeInsets? margin,
    BoxDecoration? decoration,
    AlignmentGeometry? alignment,
    BoxConstraints? constraints,
  }) =>
      Container(
        width: width,
        height: height,
        color: decoration == null ? color : null,
        padding: padding,
        margin: margin,
        decoration: decoration,
        alignment: alignment,
        constraints: constraints,
        child: this,
      );

  Widget color(Color color) => ColoredBox(color: color, child: this);
}

