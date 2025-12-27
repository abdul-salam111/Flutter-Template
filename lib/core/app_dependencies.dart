import 'package:get_it/get_it.dart';
import 'networks/network_manager/dio_helper.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  sl.registerSingleton<DioHelper>(DioHelper());
}
