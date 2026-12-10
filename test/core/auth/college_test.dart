import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studenthub_app/core/auth/college.dart';
import 'package:studenthub_app/core/theme/app_theme.dart';
import 'package:studenthub_app/core/theme/brand_colors.dart';
import 'package:studenthub_app/features/student/data/student_ticket.dart';

QuickLink link(String label, String url) => QuickLink(label: label, url: Uri.parse(url));

void main() {
  group('a student\'s college', () {
    test('comes from their organisation', () {
      expect(College.of(organization: 'LSST', email: 'x@gmail.com'), College.lsst);
      expect(College.of(organization: 'Fairfield School of Business', email: 'x@gmail.com'), College.fairfield);
      expect(College.of(organization: 'UK Business College', email: 'x@gmail.com'), College.ukbc);
    });

    test('else from their email domain', () {
      expect(College.of(email: 'test@fairfield.ac'), College.fairfield);
      expect(College.of(email: 'a.b@lsstmso365.onmicrosoft.com'), College.lsst);
      expect(College.of(organization: 'Partners', email: 'a@ukbusinesscollege.org'), College.ukbc);
      expect(College.of(email: 'someone@gmail.com'), isNull);
    });
  });

  group('quick links', () {
    final links = [
      link('Email', 'https://outlook.office365.com/mail'),
      link('LSST Connect', 'https://portal.lsst.ac'),
      link('FSB Connect', 'https://portal.fairfield.ac'),
      link('SAPR', 'https://sapr.studenthub.ac'),
    ];

    List<String> seenBy(College? college) =>
        links.where((link) => link.isFor(college)).map((link) => link.label).toList();

    test('a Fairfield student sees Fairfield\'s and everyone\'s, not LSST\'s', () {
      expect(seenBy(College.fairfield), ['Email', 'FSB Connect', 'SAPR']);
    });

    test('an LSST student sees LSST\'s and everyone\'s', () {
      expect(seenBy(College.lsst), ['Email', 'LSST Connect', 'SAPR']);
    });

    test('a UKBC student sees only everyone\'s', () {
      expect(seenBy(College.ukbc), ['Email', 'SAPR']);
    });

    test('everything shows while the college is unknown', () {
      expect(seenBy(null), hasLength(4));
    });

    test('short names count only as whole words', () {
      expect(College.named('LSST-Students Wi-Fi'), College.lsst);
      expect(College.named('Mylsstuff'), isNull);
      expect(College.named('LSST and FSB timetable'), isNull);
    });
  });

  test("a student's app takes their college's colour; LSST and unknown keep the application colour", () {
    const red = Color(0xFF8B0000);
    expect(collegeAppColor(College.ukbc, red), BrandColors.ukbcApp);
    expect(collegeAppColor(College.fairfield, red), BrandColors.fsbApp);
    expect(collegeAppColor(College.lsst, red), red);
    expect(collegeAppColor(null, red), red);
  });
}
