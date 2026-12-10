import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/features/student/data/new_request.dart';
import 'package:studenthub_app/features/student/data/new_request_api.dart';

const texts = RequestTexts(
  askCategory: 'What do you need help with?',
  askSubCategory: 'Which of these is it?',
  askSite: 'Which site are you at?',
  askDescription: 'Tell us what happened.',
  yes: 'Yes',
  no: 'No',
  skipped: 'Skipped',
);

final metadata = RequestMetadata.fromJson({
  'categories': [
    {'name': 'Service Request', 'value': 'Service Request'},
    {'name': 'IT Support', 'value': 'IT Support'},
  ],
  'subcategories_by_category': {
    'Service Request': [
      {
        'name': 'New ID Card',
        'value': 'New ID Card',
        'keywords': ['lanyard'],
      },
      {'name': 'Password Reset', 'value': 'Password Reset'},
      {'name': 'Others', 'value': 'Others'},
    ],
    'IT Support': [
      {'name': 'Wi-Fi', 'value': 'Wi-Fi'},
      {'name': 'Café printer', 'value': 'Café printer'},
    ],
  },
  'campuses': [
    {'name': 'FSB Sheffield', 'value': 'FSB Sheffield'},
    {'name': 'LSST Luton', 'value': 'LSST Luton'},
  ],
  'default_campus': 'FSB Sheffield',
});

RequestConversation start({bool sitesOn = true}) =>
    RequestConversation(metadata: metadata, texts: texts, sitesOn: sitesOn);

void main() {
  group('search', () {
    test('finds sub-categories by every word, whatever the case and accents, and by keyword', () {
      expect(subCategoryMatches(metadata, 'reset PASSWORD').single.subCategory.name, 'Password Reset');
      expect(subCategoryMatches(metadata, 'cafe').single.subCategory.name, 'Café printer');
      expect(subCategoryMatches(metadata, 'lanyard').single.subCategory.name, 'New ID Card');
      expect(subCategoryMatches(metadata, 'card wifi'), isEmpty);
      expect(subCategoryMatches(metadata, '  '), isEmpty);
    });

    test('keeps to the chosen category', () {
      expect(subCategoryMatches(metadata, 'i', inCategory: 'IT Support').map((m) => m.category.value).toSet(), {
        'IT Support',
      });
    });
  });

  group('RequestConversation', () {
    test('asks category, sub-category, site, then what happened', () {
      var chat = start();
      expect(chat.currentStep!.id, 'category');

      chat = chat.answer('category', 'Service Request', 'Service Request');
      expect(chat.currentStep!.id, 'subCategory');
      expect(chat.currentStep!.options.map((option) => option.label), ['New ID Card', 'Password Reset', 'Others']);

      chat = chat.answer('subCategory', 'Password Reset', 'Password Reset');
      expect(chat.currentStep!.id, 'campus');
      expect(chat.currentStep!.options.map((option) => option.group), ['FSB', 'LSST']);

      chat = chat.answer('campus', 'LSST Luton', 'LSST Luton');
      expect(chat.currentStep!.id, 'description');
      expect(chat.isComplete, isFalse);

      chat = chat.answer('description', 'I forgot it after the holidays', 'I forgot it after the holidays');
      expect(chat.isComplete, isTrue);
      expect(chat.draft.subject, 'Password Reset - LSST Luton');
    });

    test('a match found by typing answers both category and sub-category, showing one answer', () {
      final chat = start().pickMatch(
        RequestSearchMatch(
          category: metadata.categories.first,
          subCategory: metadata.subCategoriesByCategory['Service Request']!.first,
        ),
      );

      expect(chat.currentStep!.id, 'campus');
      expect(chat.messages.where((message) => message.fromStudent).map((message) => message.text), ['New ID Card']);
    });

    test("last time's site answers for the student until they change it", () {
      var chat = start()
          .answer('category', 'Service Request', 'Service Request')
          .answer('subCategory', 'Password Reset', 'Password Reset')
          .withDefaultSite();
      expect(chat.valueOf('campus'), 'FSB Sheffield');

      chat = chat.change('campus').withDefaultSite();
      expect(chat.currentStep!.id, 'campus');
      expect(chat.siteChanged, isTrue);
    });

    test('changing an answer asks again from that step on', () {
      final chat = start()
          .answer('category', 'Service Request', 'Service Request')
          .answer('subCategory', 'Password Reset', 'Password Reset')
          .answer('campus', 'LSST Luton', 'LSST Luton')
          .change('subCategory');

      expect(chat.answers.keys, ['category']);
      expect(chat.currentStep!.id, 'subCategory');
    });

    test('without sites there is no site question, and Others takes the category for the subject', () {
      final chat = start(sitesOn: false)
          .answer('category', 'Service Request', 'Service Request')
          .answer('subCategory', 'Others', 'Others')
          .answer('description', 'Something else entirely', 'Something else entirely');

      expect(chat.isComplete, isTrue);
      expect(chat.draft.subject, 'Service Request');
      expect(chat.draft.campus, isEmpty);
    });

    test("waits for the request form, then asks its questions and fields instead of what happened", () {
      var chat = start()
          .answer('category', 'Service Request', 'Service Request')
          .answer('subCategory', 'New ID Card', 'New ID Card')
          .copyWith(formLoading: true)
          .answer('campus', 'LSST Luton', 'LSST Luton');
      expect(chat.isWaiting, isTrue);
      expect(chat.isComplete, isFalse);

      final form = RequestForm.fromJson({
        'id': 3,
        'items': [
          {'type': 'heading', 'text': 'About your card'},
          {'type': 'question', 'key': 'lost', 'label': 'Was it lost?', 'kind': 'boolean', 'help': '', 'required': true},
          {'type': 'field', 'name': 'student_id', 'required': false},
        ],
        'fields': [],
      });
      chat = chat.copyWith(
        form: () => form,
        formLoading: false,
        attributes: {
          'student_id': TicketAttribute.fromJson({
            'name': 'student_id',
            'display': 'Student ID',
            'dataType': 'input',
            'dataOption': {},
            'isInternal': false,
          }),
        },
      );

      expect(chat.currentStep!.id, 'question:lost');
      expect(chat.currentStep!.intro, ['About your card']);
      expect(chat.currentStep!.options.map((option) => option.value), [true, false]);

      chat = chat.answer('question:lost', true, 'Yes');
      expect(chat.currentStep!.id, 'field:student_id');
      expect(chat.currentStep!.required, isFalse);

      chat = chat.skip('field:student_id');
      expect(chat.isComplete, isTrue);
      expect(chat.draft.formId, 3);
      expect(chat.draft.answers, {'lost': true});
      expect(chat.draft.fields, isEmpty);
    });
  });

  group('answers', () {
    const description = RequestStep(id: 'description', prompt: '', input: RequestInput.longText);
    const number = RequestStep(id: 'field:age', prompt: '', input: RequestInput.number);
    const optional = RequestStep(id: 'question:note', prompt: '', input: RequestInput.text, required: false);

    test('a description needs ten characters, a number digits, and only required steps an answer', () {
      expect(isAnswerValid(description, 'too short'), isFalse);
      expect(isAnswerValid(description, 'long enough now'), isTrue);
      expect(isAnswerValid(number, '12a'), isFalse);
      expect(isAnswerValid(number, '-12'), isTrue);
      expect(isAnswerValid(optional, ''), isTrue);
    });
  });

  test('the first message has the category and site lines, then the escaped description', () {
    final draft = start()
        .answer('category', 'Service Request', 'Service Request')
        .answer('subCategory', 'Password Reset', 'Password Reset')
        .answer('campus', 'LSST Luton', 'LSST Luton')
        .answer('description', 'Line <one>\n\nLine two', 'Line <one>')
        .draft;

    expect(
      requestBody(draft),
      '<p><strong>Category:</strong> Service Request &gt; Password Reset</p>'
      '<p><strong>Site:</strong> LSST Luton</p><hr/>'
      '<div>Line &lt;one&gt;</div><div><br></div><div>Line two</div>',
    );
  });

  test("ticket columns go by camel-cased name with relation IDs, Student Hub's fields as attribute values", () {
    final input = ticketInput(
      {'category2': 'IT Support', 'priority_id': 2, 'student_id': 'F123'},
      {
        'priority_id': TicketAttribute.fromJson({
          'name': 'priority_id',
          'dataType': 'select',
          'dataOption': {'relation': 'ticket_priority'},
          'isInternal': true,
        }),
        'student_id': TicketAttribute.fromJson({'name': 'student_id', 'dataType': 'input', 'isInternal': false}),
      },
    );

    expect(input['priorityId'], 'gid://zammad/TicketPriority/2');
    expect(input['objectAttributeValues'], [
      {'name': 'category2', 'value': 'IT Support'},
      {'name': 'student_id', 'value': 'F123'},
    ]);
  });
}
