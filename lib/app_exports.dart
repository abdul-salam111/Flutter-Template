// Root barrel — re-exports third-party packages and delegates to
// per-layer sub-barrels. Add new features by creating a feature barrel
// (features/<name>/<name>_exports.dart) and adding one line here.
//
// IMPORTANT: Do NOT import this file from within core/di/ — import
// specific files directly there to avoid circular dependencies.

// ─── External packages ───────────────────────────────────────────────────────
export 'package:equatable/equatable.dart';
export 'package:flutter/services.dart';
export 'package:flutter_bloc/flutter_bloc.dart';
export 'package:get_it/get_it.dart';
export 'package:google_fonts/google_fonts.dart';
export 'package:iconsax/iconsax.dart';
export 'package:fpdart/fpdart.dart' hide State;
export 'package:go_router/go_router.dart';

// ─── DI (service locator + setupLocator) ─────────────────────────────────────
export 'core/di/app_dependencies.dart';

// ─── Core layer ──────────────────────────────────────────────────────────────
export 'core/core_exports.dart';

// ─── Features ────────────────────────────────────────────────────────────────
export 'features/auth/auth_exports.dart';
export 'features/splash/splash_exports.dart';


// ─── Routing ─────────────────────────────────────────────────────────────────
export 'routes/route_names.dart';
export 'routes/route_paths.dart';
export 'routes/routes.dart';
