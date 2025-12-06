
import 'api_service.dart';

class DashboardService {
  static Future<Map<String, dynamic>> getDashboard({
    required String groupId,
    required String from,
    required String to,
  }) async {
    final data = await ApiService.get(
      '${ApiService.getBaseUrl()}/dashboard?groupId=$groupId&from=$from&to=$to',
    );

    return Map<String, dynamic>.from(data);
  }
}
