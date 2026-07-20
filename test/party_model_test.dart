import 'package:flutter_application_1/domain/party/party.dart';
import 'package:flutter_application_1/domain/party/party_relationship.dart';
import 'package:flutter_application_1/domain/party/party_role.dart';
import 'package:flutter_application_1/domain/party/party_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Party model', () {
    test('active roles are filtered by date and status', () {
      final party = PersonParty(
        id: 'p1',
        name: 'Ada Lovelace',
        description: 'Engineer',
        roles: [
          PartyRole(
            id: 'r1',
            partyId: 'p1',
            roleType: PartyRoleType.employee,
            statusType: PartyRoleStatus.active,
            fromDate: DateTime(2020, 1, 1),
            thruDate: DateTime(2022, 12, 31),
          ),
          PartyRole(
            id: 'r2',
            partyId: 'p1',
            roleType: PartyRoleType.customer,
            statusType: PartyRoleStatus.active,
            fromDate: DateTime(2023, 1, 1),
          ),
        ],
      );

      final service = PartyService(
        parties: [party],
        roles: party.roles,
        relationships: const [],
      );

      final activeRoles = service.activeRolesForParty(
        party.id,
        asOf: DateTime(2024, 1, 1),
      );

      expect(activeRoles, hasLength(1));
      expect(activeRoles.single.id, 'r2');
    });

    test(
      'organization rollup traverses parent and subsidiary relationships',
      () {
        final parent = OrganizationParty(
          id: 'org-1',
          name: 'Acme Holdings',
          description: 'Parent company',
        );
        final child = OrganizationParty(
          id: 'org-2',
          name: 'Acme Labs',
          description: 'Subsidiary',
        );
        final grandChild = OrganizationParty(
          id: 'org-3',
          name: 'Acme Cloud',
          description: 'Child subsidiary',
        );

        final relationships = <PartyRelationship>[
          PartyRelationship(
            id: 'rel-1',
            fromPartyId: parent.id,
            toPartyId: child.id,
            fromRoleId: 'role-parent',
            toRoleId: 'role-subsidiary',
            relationshipType: PartyRelationshipType.parentOf,
            statusType: PartyRelationshipStatus.active,
            fromDate: DateTime(2020, 1, 1),
          ),
          PartyRelationship(
            id: 'rel-2',
            fromPartyId: child.id,
            toPartyId: grandChild.id,
            fromRoleId: 'role-parent',
            toRoleId: 'role-subsidiary',
            relationshipType: PartyRelationshipType.parentOf,
            statusType: PartyRelationshipStatus.active,
            fromDate: DateTime(2021, 1, 1),
          ),
        ];

        final service = PartyService(
          parties: [parent, child, grandChild],
          roles: const [],
          relationships: relationships,
        );

        final rollup = service.organizationRollup(
          parent.id,
          asOf: DateTime(2024, 1, 1),
        );

        expect(
          rollup.map((party) => party.id),
          containsAll(<String>['org-2', 'org-3']),
        );
      },
    );

    test('serialization round-trip preserves the subtype payload', () {
      final original = PersonParty(
        id: 'p9',
        name: 'Grace Hopper',
        description: 'Computer scientist',
        roles: [
          PartyRole(
            id: 'r9',
            partyId: 'p9',
            roleType: PartyRoleType.employee,
            statusType: PartyRoleStatus.active,
            fromDate: DateTime(2023, 1, 1),
          ),
        ],
      );

      final json = original.toJson();
      final restored = Party.fromJson(json);

      expect(restored, isA<PersonParty>());
      expect((restored as PersonParty).name, 'Grace Hopper');
      expect(restored.roles.single.roleType, PartyRoleType.employee);
    });
  });
}
