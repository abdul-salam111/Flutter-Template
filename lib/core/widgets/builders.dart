import 'package:flutter/material.dart';
import 'loading_indicator.dart';
import 'state_widgets.dart';

// ── AsyncBuilder ─────────────────────────────────────────────────────────────

class AsyncBuilder<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final Widget Function(BuildContext context)? loading;
  final Widget Function(BuildContext context, Object error)? error;

  const AsyncBuilder({
    super.key,
    required this.future,
    required this.builder,
    this.loading,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading?.call(context) ??
              const Center(child: LoadingIndicator(size: 30));
        }
        if (snapshot.hasError) {
          return error?.call(context, snapshot.error!) ??
              ErrorStateWidget(message: snapshot.error.toString());
        }
        if (snapshot.hasData) return builder(context, snapshot.data as T);
        return const SizedBox.shrink();
      },
    );
  }
}

// ── StreamBuilderWrapper ──────────────────────────────────────────────────────

class StreamBuilderWrapper<T> extends StatelessWidget {
  final Stream<T> stream;
  final Widget Function(BuildContext context, T data) builder;
  final Widget Function(BuildContext context)? loading;
  final Widget Function(BuildContext context, Object error)? error;
  final T? initialData;

  const StreamBuilderWrapper({
    super.key,
    required this.stream,
    required this.builder,
    this.loading,
    this.error,
    this.initialData,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: stream,
      initialData: initialData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return loading?.call(context) ??
              const Center(child: LoadingIndicator(size: 30));
        }
        if (snapshot.hasError) {
          return error?.call(context, snapshot.error!) ??
              ErrorStateWidget(message: snapshot.error.toString());
        }
        if (snapshot.hasData) return builder(context, snapshot.data as T);
        return const SizedBox.shrink();
      },
    );
  }
}

// ── ResponsiveBuilder ─────────────────────────────────────────────────────────

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext, BoxConstraints)? builder;
  final Widget Function(BuildContext)? mobile;
  final Widget Function(BuildContext)? tablet;
  final Widget Function(BuildContext)? desktop;
  final double mobileBreakpoint;
  final double tabletBreakpoint;

  const ResponsiveBuilder({
    super.key,
    this.builder,
    this.mobile,
    this.tablet,
    this.desktop,
    this.mobileBreakpoint = 600,
    this.tabletBreakpoint = 900,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (builder != null) return builder!(context, constraints);
        if (constraints.maxWidth < mobileBreakpoint) {
          return mobile?.call(context) ?? const SizedBox.shrink();
        } else if (constraints.maxWidth < tabletBreakpoint) {
          return tablet?.call(context) ??
              mobile?.call(context) ??
              const SizedBox.shrink();
        } else {
          return desktop?.call(context) ??
              tablet?.call(context) ??
              mobile?.call(context) ??
              const SizedBox.shrink();
        }
      },
    );
  }
}

// ── AnimatedVisibility ────────────────────────────────────────────────────────

class AnimatedVisibility extends StatelessWidget {
  final bool visible;
  final Widget child;
  final Duration duration;
  final Curve curve;

  const AnimatedVisibility({
    super.key,
    required this.visible,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: duration,
      curve: curve,
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        height: visible ? null : 0,
        child: child,
      ),
    );
  }
}
