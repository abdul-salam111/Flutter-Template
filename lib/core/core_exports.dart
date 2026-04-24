// Core barrel — exports all cross-cutting utilities, theme, widgets,
// shared base classes, and services. Does NOT export DI setup
// (core/di/app_dependencies.dart) to avoid circular dependencies.

// Constants
export 'constants/api_endpoints.dart';
export 'constants/app_conts.dart';
export 'constants/app_enums.dart';
export 'constants/app_icons.dart';
export 'constants/app_images.dart';

// Network
export 'networks/exceptions/app_exceptions.dart';
export 'networks/network_manager/dio_helper.dart';
export 'networks/network_manager/prints.dart';

// Storage & services
export 'local_storage/storage.dart';
export 'services/session_manager.dart';
export 'services/splash_services.dart';

// Shared base classes
export 'shared/datasource/base_datasource.dart';
export 'shared/domain/failures/failure.dart';
export 'shared/domain/repository/base_repository.dart';
export 'shared/domain/usecases/usecase.dart';
export 'shared/presentation/mixins/usecase_executer_mixin.dart';

// Theme
export 'theme/colors.dart';
export 'theme/theme.dart';
export 'theme/theme_bloc/theme_bloc.dart';
export 'theme/theme_bloc/theme_events.dart';
export 'theme/theme_bloc/theme_states.dart';
export 'theme/theme_utils.dart';

// Utilities
export 'utils/apptoast.dart';
export 'utils/failure_mapper.dart';
export 'utils/apptoast_utils.dart';
export 'utils/currency_utils.dart';
export 'utils/date_utils.dart';
export 'utils/extensions.dart';
export 'utils/file_picker.dart';
export 'utils/math_utils.dart';
export 'utils/type_conversion.dart';
export 'utils/validators.dart';
export 'utils/widget_utils.dart';

// Shared widgets
export 'widgets/app_logo.dart';
export 'widgets/custom_appbar.dart';
export 'widgets/custom_button.dart';
export 'widgets/custom_dropdown_textfield.dart';
export 'widgets/custom_searchfield.dart';
export 'widgets/custom_textfield.dart';
export 'widgets/loading_indicator.dart';
export 'widgets/loading_popup.dart';
export 'widgets/widgets.dart';
