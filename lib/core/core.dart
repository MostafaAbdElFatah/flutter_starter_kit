/// Primary barrel for the `core` layer.
///
/// Re-exports the packages and core modules used pervasively across features
/// (Material, routing, BLoC, localization) plus the design system, assets,
/// components, extensions and shared utils. Importing `core/core.dart` gives a
/// feature access to the common toolkit in a single line.
library;

// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
export 'package:flutter/material.dart';
export 'package:go_router/go_router.dart';
export 'package:flutter_bloc/flutter_bloc.dart';
export 'package:easy_localization/easy_localization.dart' hide TextDirection;

export '../core/infrastructure/presentation/states/failure_state.dart';

// ================================
//            assets
// ================================

export 'assets/assets.dart';

// ================================
//            components
// ================================

export 'components/components.dart';

// ================================
//            constants
// ================================

export 'design_system/design_system.dart';

// ================================
//            theme (design system)
// ================================

// ================================
//            extensions
// ================================
export 'extensions/extensions.dart';

export 'extensions/datetime/datetime_extension.dart';

// ================================
//            extensions
// ================================
export 'router/app_router.dart';

// ================================
//            utils
// ================================

export 'utils/app_locale.dart';
export 'utils/responsive/responsive_layout.dart';
