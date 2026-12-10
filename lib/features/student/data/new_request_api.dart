import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'new_request.dart';

/// Student Hub's category fields (Studenthub::RequestForms::CATEGORY_FIELD, SUB_CATEGORY_FIELD).
const categoryField = 'category2';
const subCategoryField = 'subcategory';
const campusField = 'campus';

class UploadedFile {
  const UploadedFile({required this.id, required this.name, required this.size, this.type});

  final String id;
  final String name;
  final int size;
  final String? type;
}

class CreatedTicket {
  const CreatedTicket({required this.id, required this.number, required this.title});

  final int id;
  final String number;
  final String title;
}

/// The ticket couldn't be created; with the server's reason when it gave one.
class RequestSendFailure implements Exception {
  const RequestSendFailure([this.message]);

  final String? message;
}

const _attributesQuery = r'''
query studentTicketAttributes {
  objectManagerFrontendAttributes(object: Ticket) {
    attributes { name display dataType dataOption isInternal }
  }
}
''';

const _uploadMutation = r'''
mutation studentUpload($formId: FormId!, $files: [UploadFileInput!]!) {
  formUploadCacheAdd(formId: $formId, files: $files) {
    uploadedFiles { id name size type }
  }
}
''';

const _removeUploadMutation = r'''
mutation studentRemoveUpload($formId: FormId!, $fileIds: [ID!]!) {
  formUploadCacheRemove(formId: $formId, fileIds: $fileIds) { success }
}
''';

const _formUpdaterQuery = r'''
query studentTicketGroup($meta: FormUpdaterMetaInput!, $data: JSON!) {
  formUpdater(
    formUpdaterId: FormUpdater__Updater__Ticket__Create
    meta: $meta
    data: $data
    relationFields: [{ name: "group_id", relation: "group" }]
  ) { fields }
}
''';

const _createMutation = r'''
mutation studentTicketCreate($input: TicketCreateInput!) {
  ticketCreate(input: $input) {
    ticket { internalId number title }
    errors { message field }
  }
}
''';

/// Sends a request the way the web app's request chat does: Zammad's upload cache for files,
/// the group Zammad's own form gives a student for these answers, and Zammad's ticket create
/// mutation, so the server checks it as it checks the web's.
class NewRequestApi {
  const NewRequestApi(this._api);

  final ApiClient _api;

  Future<RequestMetadata> metadata() async {
    final response = await _api.dio.get<Map<String, dynamic>>('/api/v1/studenthub/ticket_wizard_metadata');
    return RequestMetadata.fromJson(response.data!);
  }

  /// The admins' request form for the sub-category, or null.
  Future<RequestForm?> form({required String category, required String subCategory}) async {
    final response = await _api.dio.get<Object?>(
      '/api/v1/studenthub/request_forms/applicable',
      queryParameters: {'category': category, 'sub_category': subCategory},
    );
    return RequestForm.fromJson(response.data);
  }

  Future<Map<String, TicketAttribute>> attributes() async {
    final data = await _api.graphql(_attributesQuery);
    final list = (data['objectManagerFrontendAttributes'] as Map<String, dynamic>?)?['attributes'] as List<dynamic>?;
    return {
      for (final attribute in (list ?? const []).cast<Map<String, dynamic>>().map(TicketAttribute.fromJson))
        attribute.name: attribute,
    };
  }

  Future<List<UploadedFile>> upload({
    required String formId,
    required String name,
    required String? type,
    required List<int> bytes,
  }) async {
    final data = await _api.graphql(
      _uploadMutation,
      variables: {
        'formId': formId,
        'files': [
          {'name': name, 'type': type, 'content': base64Encode(bytes)},
        ],
      },
    );
    final files = (data['formUploadCacheAdd'] as Map<String, dynamic>?)?['uploadedFiles'] as List<dynamic>? ?? [];
    return [
      for (final file in files.cast<Map<String, dynamic>>())
        UploadedFile(
          id: '${file['id']}',
          name: '${file['name']}',
          size: int.tryParse('${file['size'] ?? 0}') ?? 0,
          type: file['type'] as String?,
        ),
    ];
  }

  Future<void> removeUpload({required String formId, required String fileId}) => _api.graphql(
    _removeUploadMutation,
    variables: {
      'formId': formId,
      'fileIds': [fileId],
    },
  );

  Future<CreatedTicket> send({
    required RequestDraft draft,
    required String subject,
    required String formId,
    required List<UploadedFile> files,
    required Map<String, TicketAttribute> attributes,
  }) async {
    final values = <String, Object>{
      categoryField: draft.category,
      subCategoryField: draft.subCategory,
      if (draft.campus.isNotEmpty) campusField: draft.campus,
      ...draft.fields,
    };

    final group = await _group(formId, values);
    if (group == null) throw const RequestSendFailure();

    final input = <String, Object?>{
      'title': subject,
      'groupId': 'gid://zammad/Group/$group',
      'article': {
        'body': requestBody(draft),
        'type': 'web',
        'sender': 'Customer',
        'contentType': 'text/html',
        if (files.isNotEmpty)
          'attachments': {
            'formId': formId,
            'files': [
              for (final file in files) {'name': file.name, 'type': file.type},
            ],
          },
        if (draft.answers != null)
          'preferences': {
            'studenthub_request_answers': {'form_id': draft.formId, 'answers': draft.answers},
          },
      },
      ...ticketInput(values, attributes),
    };

    final data = await _api.graphql(_createMutation, variables: {'input': input});
    final result = data['ticketCreate'] as Map<String, dynamic>?;
    final ticket = result?['ticket'] as Map<String, dynamic>?;
    if (ticket == null) {
      final errors = (result?['errors'] as List<dynamic>?)?.cast<Map<String, dynamic>>();
      throw RequestSendFailure(errors?.firstOrNull?['message'] as String?);
    }
    return CreatedTicket(id: ticket['internalId'] as int, number: '${ticket['number']}', title: '${ticket['title']}');
  }

  /// The group Zammad's own ticket form gives a student for these answers (its value, else its
  /// first choice), as the web app takes it.
  Future<Object?> _group(String formId, Map<String, Object> values) async {
    final data = await _api.graphql(
      _formUpdaterQuery,
      variables: {
        'meta': {'initial': true, 'formId': formId},
        'data': values,
      },
    );
    final fields = (data['formUpdater'] as Map<String, dynamic>?)?['fields'] as Map<String, dynamic>?;
    final group = fields?['group_id'] as Map<String, dynamic>?;
    if (group == null) return null;

    final options = group['options'] as List<dynamic>?;
    return group['value'] ??
        group['initialValue'] ??
        (options?.isNotEmpty ?? false ? (options!.first as Map<String, dynamic>)['value'] : null);
  }
}

String _camelize(String name) {
  final parts = name.split('_');
  return parts.first +
      parts.skip(1).map((part) => part.isEmpty ? '' : part[0].toUpperCase() + part.substring(1)).join();
}

String _className(String relation) =>
    relation.split('_').map((part) => part.isEmpty ? '' : part[0].toUpperCase() + part.substring(1)).join();

/// Splits ticket values as the web app does (useObjectAttributeFormData): the ticket's own
/// columns by camel-cased name, with relations as GraphQL IDs; Student Hub's fields as
/// `objectAttributeValues`.
Map<String, Object> ticketInput(Map<String, Object> values, Map<String, TicketAttribute> attributes) {
  final internal = <String, Object>{};
  final additional = <Map<String, Object>>[];

  Object relationId(TicketAttribute attribute, Object value) {
    final relation = attribute.relation;
    final isPlainId = value is int || (value is String && !value.startsWith('gid://'));
    if (relation == null || !isPlainId) return value;
    return 'gid://zammad/${_className(relation)}/$value';
  }

  for (final MapEntry(key: name, :value) in values.entries) {
    final attribute = attributes[name];
    if (attribute == null) {
      // Without the field list, Student Hub's own fields are known to be attribute values.
      additional.add({'name': name, 'value': value});
      continue;
    }
    if (attribute.isInternal) {
      internal[_camelize(name)] = value is List
          ? [for (final item in value) relationId(attribute, item as Object)]
          : (attribute.dataOption['guess'] == true && value is String ? value : relationId(attribute, value));
    } else {
      additional.add({'name': name, 'value': value});
    }
  }

  return {...internal, if (additional.isNotEmpty) 'objectAttributeValues': additional};
}

final newRequestApiProvider = Provider<NewRequestApi>((ref) => NewRequestApi(ref.read(apiClientProvider)));
