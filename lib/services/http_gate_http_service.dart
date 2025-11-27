import 'package:dio/dio.dart';
import 'gate_http_service.dart';
import 'settings_service.dart';

/// HTTP implementation of GateHttpService using Dio.
class HttpGateHttpService implements GateHttpService {
  final SettingsService _settingsService;
  final Dio _dio;

  HttpGateHttpService(this._settingsService)
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ));

  @override
  Future<GateHttpResult> openGate() async {
    try {
      final url = await _settingsService.loadGateUrl();
      if (url.isEmpty) {
        return const GateHttpResult(
          success: false,
          error: 'Gate URL is not configured',
        );
      }

      final response = await _dio.get(url);

      // Interpret codes 200-299 as success
      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        return const GateHttpResult(success: true);
      } else {
        return GateHttpResult(
          success: false,
          error: 'HTTP ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return GateHttpResult(
        success: false,
        error: e.message ?? 'Network error',
      );
    } catch (e) {
      return GateHttpResult(
        success: false,
        error: e.toString(),
      );
    }
  }
}


