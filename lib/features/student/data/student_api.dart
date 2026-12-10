import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'student_ticket.dart';
import 'ticket_conversation.dart';

/// The message the server gives for a failed request (Zammad's `error_human`, else `error`), if any.
String? serverMessage(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map) return null;
  final message = data['error_human'] ?? data['error'];
  return message is String && message.trim().isNotEmpty ? message : null;
}

enum TicketAction { reply, close, reopen, rating }

const _articlesQuery = r'''
query studentTicketArticles($ticketId: ID!) {
  ticketArticles(ticketId: $ticketId) {
    edges {
      node {
        internalId
        bodyWithUrls
        contentType
        internal
        createdAt
        author { id fullname }
        sender { name }
        attachmentsWithoutInline { internalId name size type }
      }
    }
  }
}
''';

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

  /// Where the ticket stands and what the student can do with it.
  Future<TicketOverview> overview(int ticketId) async {
    final response = await _api.dio.get<Map<String, dynamic>>('/api/v1/studenthub/customer_tickets/$ticketId');
    return TicketOverview.fromJson(response.data!);
  }

  /// The conversation, oldest first. Zammad leaves out internal notes for students; the check
  /// on `internal` keeps them out should a student ever be shown one.
  Future<List<Article>> articles(int ticketId) async {
    final data = await _api.graphql(_articlesQuery, variables: {'ticketId': 'gid://zammad/Ticket/$ticketId'});
    final edges = (data['ticketArticles'] as Map<String, dynamic>?)?['edges'] as List<dynamic>? ?? const [];
    return [
      for (final edge in edges.cast<Map<String, dynamic>>())
        if ((edge['node'] as Map<String, dynamic>)['internal'] != true)
          Article.fromGraphql(edge['node'] as Map<String, dynamic>),
    ];
  }

  /// Whether the ticket's agent, or without one an agent of its team, is online.
  Future<({bool online, bool assigned})> agentsOnline(int ticketId) async {
    final response = await _api.dio.get<Map<String, dynamic>>(
      '/api/v1/studenthub/customer_tickets/$ticketId/agents_online',
    );
    final data = response.data ?? const {};
    return (online: data['online'] == true, assigned: data['assigned'] == true);
  }

  /// Replies, closes, reopens or rates; the server answers with the ticket's new overview.
  Future<TicketOverview> act(int ticketId, TicketAction action, Map<String, dynamic> body) async {
    final response = await _api.dio.post<Map<String, dynamic>>(
      '/api/v1/studenthub/customer_tickets/$ticketId/${action.name}',
      data: body,
    );
    return TicketOverview.fromJson(response.data!);
  }
}

final studentApiProvider = Provider<StudentApi>((ref) => StudentApi(ref.read(apiClientProvider)));
