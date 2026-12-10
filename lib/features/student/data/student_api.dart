import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'student_ticket.dart';

/// Student Hub's endpoints for the student app (the web mobile app uses the same ones).
class StudentApi {
  const StudentApi(this._api);

  final ApiClient _api;

  /// The newest ticket the student raised, or null.
  Future<StudentTicket?> latestTicket() async {
    final response = await _api.dio.get<Map<String, dynamic>?>('/api/v1/studenthub/customer_tickets/latest');
    final ticket = response.data;
    return ticket == null ? null : StudentTicket.fromJson(ticket);
  }

  /// Their tickets, latest change first, 50 a page from page 1.
  Future<TicketPage> tickets({required int page}) async {
    final response = await _api.dio.get<Map<String, dynamic>>(
      '/api/v1/studenthub/customer_tickets',
      queryParameters: {'page': page},
    );
    return TicketPage.fromJson(response.data!);
  }

  Future<List<PopularAnswer>> popularAnswers() async {
    final response = await _api.dio.get<List<dynamic>>('/api/v1/studenthub/mobile_app/popular_answers');
    return (response.data ?? const []).cast<Map<String, dynamic>>().map(PopularAnswer.fromJson).toList();
  }
}

final studentApiProvider = Provider<StudentApi>((ref) => StudentApi(ref.read(apiClientProvider)));
