import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../data/new_request.dart';
import '../data/new_request_api.dart';
import '../data/student_api.dart';
import 'student_providers.dart';

class NewRequestState {
  const NewRequestState({
    required this.formId,
    this.conversation,
    this.loading = false,
    this.loadError = false,
    this.disabled = false,
    this.files = const [],
    this.uploading = false,
    this.sending = false,
    this.sent,
  });

  /// Zammad's upload cache for this request's files; one per request, as one per web form.
  final String formId;
  final RequestConversation? conversation;
  final bool loading;
  final bool loadError;

  /// Students may not raise tickets (the setting `customer_ticket_create`).
  final bool disabled;
  final List<UploadedFile> files;
  final bool uploading;
  final bool sending;
  final CreatedTicket? sent;

  NewRequestState copyWith({
    RequestConversation? conversation,
    bool? loading,
    bool? loadError,
    bool? disabled,
    List<UploadedFile>? files,
    bool? uploading,
    bool? sending,
    CreatedTicket? sent,
  }) => NewRequestState(
    formId: formId,
    conversation: conversation ?? this.conversation,
    loading: loading ?? this.loading,
    loadError: loadError ?? this.loadError,
    disabled: disabled ?? this.disabled,
    files: files ?? this.files,
    uploading: uploading ?? this.uploading,
    sending: sending ?? this.sending,
    sent: sent ?? this.sent,
  );
}

/// The New request tab's conversation. Every start is a new request.
class NewRequestController extends Notifier<NewRequestState> {
  RequestTexts? _texts;

  NewRequestApi get _api => ref.read(newRequestApiProvider);

  @override
  NewRequestState build() => NewRequestState(formId: const Uuid().v4());

  /// Starts the conversation, in the app's language.
  Future<void> start(RequestTexts texts) async {
    _texts = texts;
    final config = await ref.read(appConfigProvider.future);
    if (config.setting('customer_ticket_create') == false) {
      state = state.copyWith(disabled: true);
      return;
    }

    state = state.copyWith(loading: true, loadError: false);
    try {
      final metadata = await _api.metadata();
      final conversation = RequestConversation(
        metadata: metadata,
        texts: texts,
        sitesOn: config.setting('studenthub_sites') != false,
      );
      state = state.copyWith(conversation: conversation, loading: false);
    } catch (_) {
      state = state.copyWith(loading: false, loadError: true);
    }
  }

  /// A new, empty request after one was sent.
  Future<void> restart() async {
    final texts = _texts;
    state = NewRequestState(formId: const Uuid().v4());
    if (texts != null) await start(texts);
  }

  void answer(String stepId, Object? value, String text) => _update((chat) => chat.answer(stepId, value, text));

  void skip(String stepId) => _update((chat) => chat.skip(stepId));

  void pickMatch(RequestSearchMatch match) => _update((chat) => chat.pickMatch(match));

  void change(String stepId) => _update((chat) => chat.change(stepId));

  void _update(RequestConversation Function(RequestConversation chat) apply) {
    final before = state.conversation;
    if (before == null || state.sent != null) return;

    final after = apply(before);
    final chosen = (
      after.valueOf(RequestConversation.categoryStep),
      after.valueOf(RequestConversation.subCategoryStep),
    );
    final wasChosen = (
      before.valueOf(RequestConversation.categoryStep),
      before.valueOf(RequestConversation.subCategoryStep),
    );

    if (chosen == wasChosen) {
      state = state.copyWith(conversation: after.withDefaultSite());
      return;
    }

    // Another sub-category: its request form decides what is asked next.
    state = state.copyWith(
      conversation: after.copyWith(form: () => null, formLoading: chosen.$2 != null),
    );
    if (chosen case (final String category, final String subCategory)) {
      _loadForm(category, subCategory);
    } else {
      state = state.copyWith(conversation: state.conversation!.withDefaultSite());
    }
  }

  Future<void> _loadForm(String category, String subCategory) async {
    RequestForm? form;
    var attributes = state.conversation?.attributes ?? const <String, TicketAttribute>{};
    try {
      form = await _api.form(category: category, subCategory: subCategory);
      if (form != null && form.hasFields && attributes.isEmpty) attributes = await _api.attributes();
    } catch (_) {
      // Without the form the student describes the problem instead, as on the web.
      form = null;
    }

    final current = state.conversation;
    if (current == null) return;
    final stillChosen =
        current.valueOf(RequestConversation.categoryStep) == category &&
        current.valueOf(RequestConversation.subCategoryStep) == subCategory;
    if (!stillChosen) return;

    state = state.copyWith(
      conversation: current.copyWith(form: () => form, formLoading: false, attributes: attributes).withDefaultSite(),
    );
  }

  /// Adds a file to the request; false when it couldn't be uploaded.
  Future<bool> attach({required String name, required String? type, required List<int> bytes}) async {
    state = state.copyWith(uploading: true);
    try {
      final uploaded = await _api.upload(formId: state.formId, name: name, type: type, bytes: bytes);
      state = state.copyWith(files: [...state.files, ...uploaded], uploading: false);
      return true;
    } catch (_) {
      state = state.copyWith(uploading: false);
      return false;
    }
  }

  Future<void> detach(UploadedFile file) async {
    state = state.copyWith(files: state.files.where((entry) => entry.id != file.id).toList());
    try {
      await _api.removeUpload(formId: state.formId, fileId: file.id);
    } catch (_) {
      // Left in the upload cache, which Zammad clears; it is no longer sent.
    }
  }

  /// Raises the ticket. Throws [RequestSendFailure] with the server's reason when it has one.
  Future<void> send(String subject) async {
    final conversation = state.conversation;
    if (conversation == null || !conversation.isComplete || state.sending || state.sent != null) return;

    state = state.copyWith(sending: true);
    try {
      final ticket = await _api.send(
        draft: conversation.draft,
        subject: subject.trim(),
        formId: state.formId,
        files: state.files,
        attributes: conversation.attributes,
      );
      state = state.copyWith(sending: false, sent: ticket);
      ref
        ..invalidate(latestTicketProvider)
        ..invalidate(myTicketsProvider);
    } on RequestSendFailure {
      state = state.copyWith(sending: false);
      rethrow;
    } catch (error) {
      state = state.copyWith(sending: false);
      throw RequestSendFailure(error is GraphqlException ? error.message : serverMessage(error));
    }
  }
}

final newRequestProvider = NotifierProvider<NewRequestController, NewRequestState>(NewRequestController.new);
