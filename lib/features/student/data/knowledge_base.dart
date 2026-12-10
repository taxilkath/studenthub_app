import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// The help center's published Knowledge Base as the app shows it (Studenthub::MobileApp::KnowledgeBase):
/// topics with published answers in them, those answers, and search.

class KbCrumb {
  const KbCrumb({required this.id, required this.title});

  factory KbCrumb.fromJson(Map<String, dynamic> json) => KbCrumb(id: json['id'] as int, title: '${json['title']}');

  final int id;
  final String title;
}

List<KbCrumb> _crumbs(Object? list) =>
    (list as List<dynamic>? ?? const []).cast<Map<String, dynamic>>().map(KbCrumb.fromJson).toList();

class KbTopicSummary {
  const KbTopicSummary({required this.id, required this.title, required this.icon, required this.answerCount});

  factory KbTopicSummary.fromJson(Map<String, dynamic> json) => KbTopicSummary(
    id: json['id'] as int,
    title: '${json['title']}',
    icon: json['icon'] as String?,
    answerCount: (json['answer_count'] as num?)?.toInt() ?? 0,
  );

  final int id;
  final String title;

  /// The help center's Font Awesome code for the topic (e.g. f023), chosen by admins.
  final String? icon;

  /// Published answers in it and its sub-topics.
  final int answerCount;
}

/// The top level (no [id]), or a topic with its sub-topics and own answers.
class KbTopic {
  const KbTopic({
    required this.id,
    required this.title,
    required this.path,
    required this.topics,
    required this.answers,
  });

  factory KbTopic.fromJson(Map<String, dynamic> json) {
    final topic = json['topic'] as Map<String, dynamic>?;
    return KbTopic(
      id: topic?['id'] as int?,
      title: topic?['title'] as String?,
      path: _crumbs(topic?['path']),
      topics: (json['topics'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(KbTopicSummary.fromJson)
          .toList(),
      answers: _crumbs(json['answers']),
    );
  }

  final int? id;
  final String? title;

  /// The topics above this one, from the top.
  final List<KbCrumb> path;
  final List<KbTopicSummary> topics;
  final List<KbCrumb> answers;
}

class KbAttachment {
  const KbAttachment({required this.id, required this.filename, required this.size});

  final int id;
  final String filename;
  final int size;
}

class KbAnswer {
  const KbAnswer({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    required this.path,
    required this.attachments,
    required this.helpful,
  });

  factory KbAnswer.fromJson(Map<String, dynamic> json) => KbAnswer(
    id: json['id'] as int,
    title: '${json['title'] ?? ''}',
    body: '${json['body'] ?? ''}',
    updatedAt: DateTime.tryParse('${json['updated_at']}')?.toLocal(),
    path: _crumbs(json['path']),
    attachments: [
      for (final file in (json['attachments'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
        KbAttachment(
          id: file['id'] as int,
          filename: '${file['filename'] ?? ''}',
          size: (file['size'] as num?)?.toInt() ?? 0,
        ),
    ],
    helpful: json['helpful'] as bool?,
  );

  final int id;
  final String title;

  /// HTML; links to other answers point to `/mobile/knowledge-base/answers/:id`.
  final String body;
  final DateTime? updatedAt;
  final List<KbCrumb> path;
  final List<KbAttachment> attachments;

  /// The student's "Was this helpful?" answer, if they gave one.
  final bool? helpful;
}

class KbSearchResult {
  const KbSearchResult({required this.id, required this.title, required this.topic, required this.snippet});

  factory KbSearchResult.fromJson(Map<String, dynamic> json) => KbSearchResult(
    id: json['id'] as int,
    title: '${json['title'] ?? ''}',
    topic: '${json['topic'] ?? ''}',
    snippet: '${json['snippet'] ?? ''}',
  );

  final int id;
  final String title;
  final String topic;
  final String snippet;
}

/// An answer another answer links to, as the server rewrites those links.
int? linkedAnswerId(String href) {
  final match = RegExp(r'^/mobile/knowledge-base/answers/(\d+)$').firstMatch(href);
  return match == null ? null : int.parse(match.group(1)!);
}

class KnowledgeBaseApi {
  const KnowledgeBaseApi(this._api);

  final ApiClient _api;

  static const _base = '/api/v1/studenthub/mobile_app/knowledge_base';

  Future<KbTopic> topic([int? id]) async {
    final response = await _api.dio.get<Map<String, dynamic>>(id == null ? _base : '$_base/categories/$id');
    return KbTopic.fromJson(response.data!);
  }

  Future<KbAnswer> answer(int id) async {
    final response = await _api.dio.get<Map<String, dynamic>>('$_base/answers/$id');
    return KbAnswer.fromJson(response.data!);
  }

  Future<List<KbSearchResult>> search(String query, {CancelToken? cancel}) async {
    final response = await _api.dio.get<List<dynamic>>(
      '$_base/search',
      queryParameters: {'query': query},
      cancelToken: cancel,
    );
    return (response.data ?? const []).cast<Map<String, dynamic>>().map(KbSearchResult.fromJson).toList();
  }

  Future<bool?> feedback(int answerId, {required bool helpful}) async {
    final response = await _api.dio.put<Map<String, dynamic>>(
      '$_base/answers/$answerId/feedback',
      data: {'helpful': helpful},
    );
    return response.data?['helpful'] as bool?;
  }
}

final knowledgeBaseApiProvider = Provider<KnowledgeBaseApi>((ref) => KnowledgeBaseApi(ref.read(apiClientProvider)));

final kbTopicProvider = FutureProvider.autoDispose.family<KbTopic, int?>(
  (ref, id) => ref.read(knowledgeBaseApiProvider).topic(id),
);

final kbAnswerProvider = FutureProvider.autoDispose.family<KbAnswer, int>(
  (ref, id) => ref.read(knowledgeBaseApiProvider).answer(id),
);
