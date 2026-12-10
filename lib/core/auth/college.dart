/// The colleges Student Hub serves. A student's college decides which quick links and which IT
/// support contacts they see.
enum College {
  lsst(
    name: 'London School of Science and Technology',
    abbreviations: ['lsst'],
    phrases: ['london school of science'],
    domains: ['lsst.ac', 'lsstmso365.onmicrosoft.com'],
    itSupportEmails: ['itsupport@lsst.ac', 'it@lsst.ac'],
  ),
  ukbc(
    name: 'UK Business College',
    abbreviations: ['ukbc'],
    phrases: ['uk business college', 'ukbusinesscollege'],
    domains: ['ukbusinesscollege.org'],
    itSupportEmails: ['IT@ukbusinesscollege.org'],
  ),
  fairfield(
    name: 'Fairfield School of Business',
    abbreviations: ['fsb'],
    phrases: ['fairfield'],
    domains: ['fairfield.ac', 'fsb.ac.uk'],
    itSupportEmails: ['it@fairfield.ac'],
  );

  const College({
    required this.name,
    required this.abbreviations,
    required this.phrases,
    required this.domains,
    required this.itSupportEmails,
  });

  final String name;

  /// Short names matched as whole words ("FSB Connect", not "fsbx").
  final List<String> abbreviations;

  /// Longer names matched anywhere ("Fairfield School of Business", "portal.fairfield.ac").
  final List<String> phrases;

  /// The colleges' email domains (Studenthub::OrganizationDomains on the server).
  final List<String> domains;

  /// From the help article "Emailing IT Support."
  final List<String> itSupportEmails;

  bool _named(String text) {
    final lower = text.toLowerCase();
    return phrases.any(lower.contains) ||
        abbreviations.any((short) => RegExp('(^|[^a-z0-9])$short([^a-z0-9]|\$)').hasMatch(lower));
  }

  /// The college a text names (an organisation, a link's label or site), if exactly one.
  static College? named(String text) {
    final found = College.values.where((college) => college._named(text)).toList();
    return found.length == 1 ? found.single : null;
  }

  /// The student's college: their organisation's (as the server assigns it from their email
  /// domain), else their own email's domain.
  static College? of({String? organization, required String email}) {
    final fromOrganization = organization == null ? null : named(organization);
    if (fromOrganization != null) return fromOrganization;

    final domain = email.split('@').last.toLowerCase();
    for (final college in College.values) {
      if (college.domains.any((own) => domain == own || domain.endsWith('.$own'))) return college;
    }
    return null;
  }
}
