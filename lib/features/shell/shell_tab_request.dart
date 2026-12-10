import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A screen pushed over the shell asks it to open a tab (e.g. a closed ticket's "New ticket").
class ShellTabRequest extends Notifier<int?> {
  @override
  int? build() => null;

  void open(int tab) => state = tab;

  void handled() => state = null;
}

final shellTabRequestProvider = NotifierProvider<ShellTabRequest, int?>(ShellTabRequest.new);

/// The student's New request tab.
const studentNewRequestTab = 1;
