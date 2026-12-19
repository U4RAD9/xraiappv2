import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/features/partner/views/pages/add_family_member_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_head_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_member_details_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_registration_complete_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_registration_review_page.dart';
import 'package:xraiappv2/features/partner/views/pages/partner_page.dart';

void main() {
  testWidgets(
    'family registration validates, adds and edits up to three members',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PartnerPage()));
      await tester.tap(find.byKey(const ValueKey('partner-tab-Package')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('select-health-package')),
      );
      await tester.tap(find.byKey(const ValueKey('select-health-package')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid 10-digit mobile number.'),
        findsOneWidget,
      );

      Future<void> enterField(String key, String value) async {
        final field = find.byKey(ValueKey(key));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pump();
      }

      await enterField('family-address-mobileNumber', '9876543210');
      await enterField('family-address-pincode', '560001');
      await enterField('family-address-village', 'Bengaluru');
      await enterField('family-address-district', 'Bengaluru Urban');
      await enterField('family-address-state', 'Karnataka');
      await tester.ensureVisible(
        find.byKey(const ValueKey('family-address-confirm')),
      );
      await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyHeadPage), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('family-head-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Enter the Family Head name.'), findsOneWidget);
      expect(find.text('Select a gender.'), findsOneWidget);

      await enterField('family-head-fullName', 'Anita Rao');
      await enterField('family-head-dateOfBirth', '01/01/1980');
      await enterField('family-head-age', '46');
      await tester.tap(find.byKey(const ValueKey('family-gender-Female')));
      await tester.ensureVisible(
        find.byKey(const ValueKey('family-head-confirm')),
      );
      await tester.tap(find.byKey(const ValueKey('family-head-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(AddFamilyMemberPage), findsOneWidget);
      expect(find.text('#1  Anita Rao'), findsOneWidget);
      expect(find.text('Family Head'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('add-family-member')),
      );
      await tester.tap(find.byKey(const ValueKey('add-family-member')));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyMemberDetailsPage), findsOneWidget);
      expect(find.text('Family Member #2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('family-member-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Enter the member name.'), findsOneWidget);
      expect(
        find.text('Select a relationship to the Family Head.'),
        findsOneWidget,
      );

      Future<void> setRelationship(String relationship) async {
        final dropdown = find.byKey(
          const ValueKey('family-member-relationship'),
        );
        await tester.ensureVisible(dropdown);
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.text(relationship).last);
        await tester.pumpAndSettle();
      }

      Future<void> addMember({
        required String name,
        required String relationship,
        required String birthDate,
        required String age,
        required String gender,
      }) async {
        await enterField('family-member-fullName', name);
        await setRelationship(relationship);
        await enterField('family-member-dateOfBirth', birthDate);
        await enterField('family-member-age', age);
        await tester.tap(find.byKey(ValueKey('family-gender-$gender')));
        await tester.ensureVisible(
          find.byKey(const ValueKey('family-member-confirm')),
        );
        await tester.tap(find.byKey(const ValueKey('family-member-confirm')));
        await tester.pumpAndSettle();
      }

      await addMember(
        name: 'Rohan Rao',
        relationship: 'Son',
        birthDate: '01/02/2005',
        age: '21',
        gender: 'Male',
      );
      expect(find.byType(AddFamilyMemberPage), findsOneWidget);
      expect(find.text('#2  Rohan Rao'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('family-member-card-2')),
      );
      await tester.tap(find.byKey(const ValueKey('family-member-card-2')));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyMemberDetailsPage), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('family-member-age')),
            )
            .initialValue,
        '21',
      );
      await enterField('family-member-age', '22');
      await tester.ensureVisible(
        find.byKey(const ValueKey('family-member-confirm')),
      );
      await tester.tap(find.byKey(const ValueKey('family-member-confirm')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Age 22'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('add-family-member')),
      );
      await tester.tap(find.byKey(const ValueKey('add-family-member')));
      await tester.pumpAndSettle();
      expect(find.text('Family Member #3'), findsOneWidget);
      await addMember(
        name: 'Maya Rao',
        relationship: 'Daughter',
        birthDate: '01/03/2010',
        age: '16',
        gender: 'Female',
      );
      expect(find.text('#3  Maya Rao'), findsOneWidget);
      expect(
        find.text('You can register up to 3 family members.'),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('add-family-member')),
      );
      await tester.tap(find.byKey(const ValueKey('add-family-member')));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyMemberDetailsPage), findsNothing);
      expect(find.text('Maximum of 3 members reached'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('family-members-confirm')),
      );
      await tester.tap(find.byKey(const ValueKey('family-members-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyRegistrationReviewPage), findsOneWidget);
      expect(find.text('#1  Anita Rao'), findsOneWidget);
      expect(find.text('#2  Rohan Rao'), findsOneWidget);
      expect(find.text('#3  Maya Rao'), findsOneWidget);
      expect(find.text('FAMILY ADDRESS'), findsOneWidget);
      expect(find.text('Demo Package'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('family-registration-continue')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FamilyRegistrationCompletePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('family head form remains scrollable on a compact screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: PartnerPage()));
    await tester.tap(find.byKey(const ValueKey('partner-tab-Package')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('select-health-package')),
    );
    await tester.tap(find.byKey(const ValueKey('select-health-package')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('family-address-mobileNumber')),
      '9876543210',
    );
    await tester.enterText(
      find.byKey(const ValueKey('family-address-pincode')),
      '560001',
    );
    await tester.enterText(
      find.byKey(const ValueKey('family-address-village')),
      'Bengaluru',
    );
    await tester.enterText(
      find.byKey(const ValueKey('family-address-district')),
      'Bengaluru',
    );
    await tester.enterText(
      find.byKey(const ValueKey('family-address-state')),
      'Karnataka',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('family-address-confirm')),
    );
    await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
    await tester.pumpAndSettle();
    expect(find.byType(FamilyHeadPage), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('family-head-confirm')),
    );
    expect(find.byKey(const ValueKey('family-head-confirm')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
