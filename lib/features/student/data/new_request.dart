/// New request as a chat, as the web app's mobile New request does (useStudenthubRequestChat.ts):
/// the student answers one step at a time (what it is about, found by typing or picked as a
/// category, the sub-category, the site, then the admins' request form for it or what happened),
/// and the answers make the ticket.
library;

import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// A category, sub-category or site (/api/v1/studenthub/ticket_wizard_metadata).
class RequestChoice {
  const RequestChoice({required this.name, required this.value, this.keywords = const []});

  factory RequestChoice.fromJson(Map<String, dynamic> json) => RequestChoice(
    name: '${json['name'] ?? json['value'] ?? ''}',
    value: '${json['value'] ?? ''}',
    keywords: (json['keywords'] as List<dynamic>? ?? const []).map((word) => '$word').toList(),
  );

  final String name;
  final String value;

  /// Words admins gave a sub-category that find it too.
  final List<String> keywords;
}

class RequestMetadata {
  const RequestMetadata({
    required this.categories,
    required this.subCategoriesByCategory,
    required this.campuses,
    this.defaultCampus,
  });

  factory RequestMetadata.fromJson(Map<String, dynamic> json) {
    List<RequestChoice> choices(Object? list) =>
        (list as List<dynamic>? ?? const []).cast<Map<String, dynamic>>().map(RequestChoice.fromJson).toList();

    return RequestMetadata(
      categories: choices(json['categories']),
      subCategoriesByCategory: {
        for (final MapEntry(:key, :value) in (json['subcategories_by_category'] as Map<String, dynamic>? ?? {}).entries)
          key: choices(value),
      },
      campuses: choices(json['campuses']),
      defaultCampus: json['default_campus'] as String?,
    );
  }

  final List<RequestChoice> categories;
  final Map<String, List<RequestChoice>> subCategoriesByCategory;
  final List<RequestChoice> campuses;

  /// The site of the student's last ticket, while they may still choose it.
  final String? defaultCampus;
}

class RequestSearchMatch {
  const RequestSearchMatch({required this.category, required this.subCategory});

  final RequestChoice category;
  final RequestChoice subCategory;
}

String _plain(String text) => unorm.nfd(text).replaceAll(RegExp(r'[̀-ͯ]'), '').toLowerCase();

/// Whether each word typed is in one of the texts, whatever the case and accents.
bool requestMatches(String query, List<String> texts) {
  final searched = _plain(texts.join(' '));
  final words = _plain(query).split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
  return words.isNotEmpty && words.every(searched.contains);
}

/// The sub-categories a student finds by typing ("card" → New ID Card · Service Request).
List<RequestSearchMatch> subCategoryMatches(
  RequestMetadata metadata,
  String query, {
  String? inCategory,
  int limit = 8,
}) {
  if (query.trim().isEmpty) return const [];

  return metadata.categories
      .where((category) => inCategory == null || category.value == inCategory)
      .expand(
        (category) => (metadata.subCategoriesByCategory[category.value] ?? const <RequestChoice>[])
            .where((sub) => requestMatches(query, [sub.name, ...sub.keywords]))
            .map((sub) => RequestSearchMatch(category: category, subCategory: sub)),
      )
      .take(limit)
      .toList();
}

/// An item of an admins' request form (studenthubRequestForm.ts).
sealed class RequestFormItem {
  const RequestFormItem();

  static RequestFormItem? fromJson(Map<String, dynamic> json) => switch (json['type']) {
    'question' => RequestFormQuestion(
      key: '${json['key']}',
      label: '${json['label'] ?? ''}',
      kind: '${json['kind'] ?? 'text'}',
      help: '${json['help'] ?? ''}',
      required: json['required'] == true,
      options: (json['options'] as List<dynamic>? ?? const []).map((option) => '$option').toList(),
    ),
    'field' => RequestFormField(name: '${json['name']}', required: json['required'] == true),
    'heading' || 'note' => RequestFormText('${json['text'] ?? ''}'),
    _ => null,
  };
}

/// A question of the form itself; its answers go with the ticket's first message.
class RequestFormQuestion extends RequestFormItem {
  const RequestFormQuestion({
    required this.key,
    required this.label,
    required this.kind,
    required this.help,
    required this.required,
    required this.options,
  });

  final String key;
  final String label;
  final String kind;
  final String help;
  final bool required;
  final List<String> options;
}

/// A Zammad ticket field the form asks for.
class RequestFormField extends RequestFormItem {
  const RequestFormField({required this.name, required this.required});

  final String name;
  final bool required;
}

/// A heading or note, said before the next question.
class RequestFormText extends RequestFormItem {
  const RequestFormText(this.text);

  final String text;
}

class RequestForm {
  const RequestForm({required this.id, required this.items});

  static RequestForm? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final items = json['items'] as List<dynamic>?;
    // A form from before items has only its fields.
    final source =
        items ??
        [
          for (final field in json['fields'] as List<dynamic>? ?? const []) {...field, 'type': 'field'},
        ];

    return RequestForm(
      id: json['id'] as int?,
      items: source.cast<Map<String, dynamic>>().map(RequestFormItem.fromJson).nonNulls.toList(),
    );
  }

  final int? id;
  final List<RequestFormItem> items;

  bool get hasFields => items.any((item) => item is RequestFormField);
}

/// A Zammad ticket field (GraphQL objectManagerFrontendAttributes).
class TicketAttribute {
  const TicketAttribute({
    required this.name,
    required this.display,
    required this.dataType,
    required this.dataOption,
    required this.isInternal,
  });

  factory TicketAttribute.fromJson(Map<String, dynamic> json) => TicketAttribute(
    name: '${json['name']}',
    display: '${json['display'] ?? json['name']}',
    dataType: '${json['dataType'] ?? ''}',
    dataOption: (json['dataOption'] as Map?)?.cast<String, dynamic>() ?? const {},
    isInternal: json['isInternal'] == true,
  );

  final String name;
  final String display;
  final String dataType;
  final Map<String, dynamic> dataOption;

  /// A column of the ticket itself (title, priority…), sent by name; others go as attribute values.
  final bool isInternal;

  String? get relation => dataOption['relation'] as String?;
}

enum RequestInput { choice, multi, text, longText, date, dateTime, number }

class RequestOption {
  const RequestOption({required this.label, required this.value, this.group});

  final String label;
  final Object value;

  /// Sites are grouped by their college (the first word of their name).
  final String? group;
}

List<RequestOption> _yesNo(String yes, String no) => [
  RequestOption(label: yes, value: true),
  RequestOption(label: no, value: false),
];

/// Zammad's tree fields name an option by its path ("Parent::Child").
List<RequestOption> _flattenTree(List<dynamic> options, [List<String> parents = const []]) => [
  for (final option in options.cast<Map<String, dynamic>>()) ...[
    RequestOption(
      label: [...parents, '${option['value'] ?? option['name'] ?? ''}'].join(' › '),
      value: [...parents, '${option['value'] ?? option['name'] ?? ''}'].join('::'),
    ),
    if (option['children'] case final List<dynamic> children when children.isNotEmpty)
      ..._flattenTree(children, [...parents, '${option['value'] ?? option['name'] ?? ''}']),
  ],
];

List<RequestOption> _fieldOptions(TicketAttribute attribute, RequestTexts texts) {
  if (attribute.dataType == 'boolean') return _yesNo(texts.yes, texts.no);
  final options = attribute.dataOption['options'];
  if (options is List) return _flattenTree(options);
  if (options is Map) {
    return [for (final MapEntry(:key, :value) in options.entries) RequestOption(label: '$value', value: '$key')];
  }
  return const [];
}

const _questionInput = {
  'text': RequestInput.text,
  'textarea': RequestInput.longText,
  'select': RequestInput.choice,
  'multiselect': RequestInput.multi,
  'date': RequestInput.date,
  'datetime': RequestInput.dateTime,
  'boolean': RequestInput.choice,
  'integer': RequestInput.number,
};

const _fieldInput = {
  'select': RequestInput.choice,
  'tree_select': RequestInput.choice,
  'boolean': RequestInput.choice,
  'multiselect': RequestInput.multi,
  'multi_tree_select': RequestInput.multi,
  'date': RequestInput.date,
  'datetime': RequestInput.dateTime,
  'integer': RequestInput.number,
  'textarea': RequestInput.longText,
  'richtext': RequestInput.longText,
};

class RequestStep {
  const RequestStep({
    required this.id,
    required this.prompt,
    required this.input,
    this.intro = const [],
    this.help,
    this.options = const [],
    this.required = true,
  });

  final String id;

  /// Headings and notes of a request form, said before the question.
  final List<String> intro;
  final String prompt;
  final String? help;
  final RequestInput input;
  final List<RequestOption> options;
  final bool required;

  bool get isSearch => id == RequestConversation.categoryStep || id == RequestConversation.subCategoryStep;

  bool get isTyped => switch (input) {
    RequestInput.choice || RequestInput.multi => false,
    _ => true,
  };
}

class RequestAnswer {
  const RequestAnswer({required this.value, required this.text, this.hidden = false});

  /// Null when skipped.
  final Object? value;
  final String text;

  /// A sub-category found by typing answers the category step too; only that one shows.
  final bool hidden;
}

class RequestMessage {
  const RequestMessage({required this.id, required this.fromStudent, required this.text, this.stepId});

  final String id;
  final bool fromStudent;
  final String text;

  /// The step a student's answer belongs to, so it can be changed.
  final String? stepId;
}

/// The words the conversation says, from the app's translations.
class RequestTexts {
  const RequestTexts({
    required this.askCategory,
    required this.askSubCategory,
    required this.askSite,
    required this.askDescription,
    required this.yes,
    required this.no,
    required this.skipped,
  });

  final String askCategory;
  final String askSubCategory;
  final String askSite;
  final String askDescription;
  final String yes;
  final String no;
  final String skipped;
}

/// What the ticket is made of, once every step is answered.
class RequestDraft {
  const RequestDraft({
    required this.category,
    required this.categoryName,
    required this.subCategory,
    required this.subCategoryName,
    required this.campus,
    required this.description,
    required this.fields,
    required this.formId,
    required this.answers,
    required this.subject,
  });

  final String category;
  final String categoryName;
  final String subCategory;

  /// The name the student chose: the stored value can be another option's old name.
  final String subCategoryName;
  final String campus;
  final String description;

  /// Zammad ticket fields of the request form.
  final Map<String, Object> fields;

  /// The request form and the answers to its own questions, when there is one.
  final int? formId;
  final Map<String, Object>? answers;
  final String subject;
}

String _escape(String text) =>
    text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _textToHtml(String text) {
  final lines = _escape(text.trim()).replaceAll(RegExp(r'\r\n?'), '\n').replaceAll('  ', ' &nbsp;').split('\n');
  return lines.map((line) => line.isEmpty ? '<div><br></div>' : '<div>$line</div>').join();
}

/// The first message: the Category and Site lines, then what the student wrote. With a request
/// form it is empty below the line: the server puts the answers there.
String requestBody(RequestDraft draft) => [
  '<p><strong>Category:</strong> ${_escape(draft.categoryName)} &gt; ${_escape(draft.subCategoryName)}</p>',
  if (draft.campus.isNotEmpty) '<p><strong>Site:</strong> ${_escape(draft.campus)}</p>',
  '<hr/>',
  if (draft.description.trim().isNotEmpty) _textToHtml(draft.description),
].join();

const descriptionMinLength = 10;

bool isAnswerValid(RequestStep step, String text) {
  final value = text.trim();
  if (value.isEmpty) return !step.required;
  if (step.id == RequestConversation.descriptionStep) return value.length >= descriptionMinLength;
  if (step.input == RequestInput.number) return RegExp(r'^-?\d+$').hasMatch(value);
  return true;
}

/// The conversation so far. Immutable: each answer makes a new one.
class RequestConversation {
  const RequestConversation({
    required this.metadata,
    required this.texts,
    this.sitesOn = true,
    this.form,
    this.formLoading = false,
    this.attributes = const {},
    this.answers = const {},
    this.siteChanged = false,
  });

  static const categoryStep = 'category';
  static const subCategoryStep = 'subCategory';
  static const campusStep = 'campus';
  static const descriptionStep = 'description';

  final RequestMetadata metadata;
  final RequestTexts texts;

  /// Whether tickets have a site (the setting `studenthub_sites`).
  final bool sitesOn;
  final RequestForm? form;

  /// The request form for the chosen sub-category is on its way.
  final bool formLoading;
  final Map<String, TicketAttribute> attributes;
  final Map<String, RequestAnswer> answers;

  /// The student changed the site, so last time's site no longer answers for them.
  final bool siteChanged;

  RequestConversation copyWith({
    RequestForm? Function()? form,
    bool? formLoading,
    Map<String, TicketAttribute>? attributes,
    Map<String, RequestAnswer>? answers,
    bool? siteChanged,
  }) => RequestConversation(
    metadata: metadata,
    texts: texts,
    sitesOn: sitesOn,
    form: form == null ? this.form : form(),
    formLoading: formLoading ?? this.formLoading,
    attributes: attributes ?? this.attributes,
    answers: answers ?? this.answers,
    siteChanged: siteChanged ?? this.siteChanged,
  );

  String? valueOf(String stepId) => answers[stepId]?.value as String?;

  RequestChoice? get category =>
      metadata.categories.where((choice) => choice.value == valueOf(categoryStep)).firstOrNull;

  List<RequestChoice> get subCategories => metadata.subCategoriesByCategory[category?.value] ?? const [];

  List<RequestStep> get steps {
    final list = [
      RequestStep(
        id: categoryStep,
        prompt: texts.askCategory,
        input: RequestInput.choice,
        options: [for (final choice in metadata.categories) RequestOption(label: choice.name, value: choice.value)],
      ),
      RequestStep(
        id: subCategoryStep,
        prompt: texts.askSubCategory,
        input: RequestInput.choice,
        options: [for (final choice in subCategories) RequestOption(label: choice.name, value: choice.value)],
      ),
      if (sitesOn)
        RequestStep(
          id: campusStep,
          prompt: texts.askSite,
          input: RequestInput.choice,
          options: [
            for (final choice in metadata.campuses)
              RequestOption(label: choice.name, value: choice.value, group: choice.name.split(' ').first),
          ],
        ),
    ];
    if (formLoading) return list;

    final form = this.form;
    if (form != null) return [...list, ..._formSteps(form)];

    return [...list, RequestStep(id: descriptionStep, prompt: texts.askDescription, input: RequestInput.longText)];
  }

  List<RequestStep> _formSteps(RequestForm form) {
    final steps = <RequestStep>[];
    var intro = <String>[];

    for (final item in form.items) {
      switch (item) {
        case RequestFormText(:final text):
          intro.add(text);
        case RequestFormQuestion():
          steps.add(
            RequestStep(
              id: 'question:${item.key}',
              intro: intro,
              prompt: item.label,
              help: item.help.trim().isEmpty ? null : item.help,
              input: _questionInput[item.kind] ?? RequestInput.text,
              options: item.kind == 'boolean'
                  ? _yesNo(texts.yes, texts.no)
                  : [for (final option in item.options) RequestOption(label: option, value: option)],
              required: item.required,
            ),
          );
          intro = [];
        case RequestFormField():
          final attribute = attributes[item.name];
          if (attribute == null) continue;
          steps.add(
            RequestStep(
              id: 'field:${item.name}',
              intro: intro,
              prompt: attribute.display,
              input: _fieldInput[attribute.dataType] ?? RequestInput.text,
              options: _fieldOptions(attribute, texts),
              required: item.required,
            ),
          );
          intro = [];
      }
    }
    return steps;
  }

  RequestStep? get currentStep => steps.where((step) => !answers.containsKey(step.id)).firstOrNull;

  /// The site (else the sub-category) is answered while the request form is on its way.
  bool get isWaiting => answers.containsKey(sitesOn ? campusStep : subCategoryStep) && formLoading;

  bool get isComplete => !isWaiting && currentStep == null;

  List<RequestMessage> get messages {
    final list = <RequestMessage>[];
    for (final step in steps) {
      final answer = answers[step.id];
      if (answer?.hidden ?? false) continue;

      for (final (index, text) in step.intro.indexed) {
        list.add(RequestMessage(id: '${step.id}:intro:$index', fromStudent: false, text: text));
      }
      list.add(
        RequestMessage(
          id: '${step.id}:prompt',
          fromStudent: false,
          text: step.help == null ? step.prompt : '${step.prompt}\n${step.help}',
        ),
      );
      if (answer == null) break;
      list.add(RequestMessage(id: '${step.id}:answer', fromStudent: true, text: answer.text, stepId: step.id));
    }
    return list;
  }

  RequestConversation answer(String stepId, Object? value, String text) => copyWith(
    answers: {
      ...answers,
      stepId: RequestAnswer(value: value, text: text),
    },
  );

  RequestConversation skip(String stepId) => answer(stepId, null, texts.skipped);

  RequestConversation pickMatch(RequestSearchMatch match) => copyWith(
    answers: {
      ...answers,
      categoryStep: RequestAnswer(value: match.category.value, text: match.subCategory.name),
      subCategoryStep: RequestAnswer(value: match.subCategory.value, text: match.subCategory.name, hidden: true),
    },
  );

  /// Last time's site answers "Which site are you at?", until the student changes that answer.
  RequestConversation withDefaultSite() {
    if (currentStep?.id != campusStep || siteChanged) return this;
    final site = metadata.campuses.where((choice) => choice.value == metadata.defaultCampus).firstOrNull;
    if (site == null) return this;
    return answer(campusStep, site.value, site.name);
  }

  /// Changing an answer asks again from that step on.
  RequestConversation change(String stepId) {
    final all = steps;
    final index = all.indexWhere((step) => step.id == stepId);
    if (index < 0) return this;
    final dropped = all.skip(index).map((step) => step.id).toSet();
    return copyWith(
      answers: {
        for (final MapEntry(:key, :value) in answers.entries)
          if (!dropped.contains(key)) key: value,
      },
      siteChanged: siteChanged || stepId == campusStep,
    );
  }

  RequestDraft get draft {
    final subCategory = valueOf(subCategoryStep) ?? '';
    final subCategoryName = answers[subCategoryStep]?.text ?? subCategory;
    final campus = valueOf(campusStep) ?? '';
    final categoryName = category?.name ?? '';
    final fields = <String, Object>{};
    final questionAnswers = <String, Object>{};

    for (final MapEntry(key: stepId, value: answer) in answers.entries) {
      final value = answer.value;
      if (value == null) continue;
      if (stepId.startsWith('field:')) fields[stepId.substring('field:'.length)] = value;
      if (stepId.startsWith('question:')) questionAnswers[stepId.substring('question:'.length)] = value;
    }

    final subjectStart = RegExp(r'^others?$', caseSensitive: false).hasMatch(subCategory)
        ? categoryName
        : subCategoryName;

    return RequestDraft(
      category: valueOf(categoryStep) ?? '',
      categoryName: categoryName,
      subCategory: subCategory,
      subCategoryName: subCategoryName,
      campus: campus,
      description: valueOf(descriptionStep) ?? '',
      fields: fields,
      formId: form?.id,
      answers: form == null ? null : questionAnswers,
      subject: campus.isEmpty ? subjectStart : '$subjectStart - $campus',
    );
  }
}
