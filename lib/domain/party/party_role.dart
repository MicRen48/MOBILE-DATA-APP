enum PartyRoleType { employee, supplier, customer, partner, owner }

enum PartyRoleStatus { active, inactive, pending }

class PartyRole {
  const PartyRole({
    required this.id,
    required this.partyId,
    required this.roleType,
    required this.statusType,
    required this.fromDate,
    this.thruDate,
    this.description,
  });

  final String id;
  final String partyId;
  final PartyRoleType roleType;
  final PartyRoleStatus statusType;
  final DateTime fromDate;
  final DateTime? thruDate;
  final String? description;

  bool isActiveAt(DateTime asOf) {
    final startsBeforeOrOn = !fromDate.isAfter(asOf);
    final endsAfterOrOn = thruDate == null || !thruDate!.isBefore(asOf);
    return statusType == PartyRoleStatus.active &&
        startsBeforeOrOn &&
        endsAfterOrOn;
  }

  factory PartyRole.fromJson(Map<String, dynamic> json) {
    return PartyRole(
      id: json['id'] as String,
      partyId: json['partyId'] as String,
      roleType: PartyRoleType.values.byName(json['roleType'] as String),
      statusType: PartyRoleStatus.values.byName(json['statusType'] as String),
      fromDate: DateTime.parse(json['fromDate'] as String),
      thruDate: json['thruDate'] == null
          ? null
          : DateTime.parse(json['thruDate'] as String),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'roleType': roleType.name,
      'statusType': statusType.name,
      'fromDate': fromDate.toIso8601String(),
      'thruDate': thruDate?.toIso8601String(),
      'description': description,
    };
  }
}
