import 'party.dart';
import 'party_relationship.dart';
import 'party_role.dart';

class PartyService {
  const PartyService({
    required this.parties,
    required this.roles,
    required this.relationships,
  });

  final List<Party> parties;
  final List<PartyRole> roles;
  final List<PartyRelationship> relationships;

  List<PartyRole> activeRolesForParty(
    String partyId, {
    required DateTime asOf,
  }) {
    return roles
        .where((role) => role.partyId == partyId && role.isActiveAt(asOf))
        .toList();
  }

  List<Party> organizationRollup(String partyId, {required DateTime asOf}) {
    final visited = <String>{};
    final result = <Party>[];
    final pending = <String>[partyId];

    while (pending.isNotEmpty) {
      final current = pending.removeLast();
      if (!visited.add(current)) {
        continue;
      }

      final currentParty = parties.firstWhere(
        (party) => party.id == current,
        orElse: () => throw StateError('Party not found'),
      );
      result.add(currentParty);

      final children = relationships
          .where(
            (relationship) =>
                relationship.fromPartyId == current &&
                relationship.relationshipType ==
                    PartyRelationshipType.parentOf &&
                relationship.isActiveAt(asOf),
          )
          .map((relationship) => relationship.toPartyId)
          .toList();

      pending.addAll(children);
    }

    return result;
  }
}
