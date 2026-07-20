enum PartyRelationshipType {
  parentOf,
  childOf,
  employs,
  suppliesTo,
  customerOf,
  partnerOf,
}

enum PartyRelationshipStatus { active, inactive, pending }

class PartyRelationship {
  const PartyRelationship({
    required this.id,
    required this.fromPartyId,
    required this.toPartyId,
    required this.fromRoleId,
    required this.toRoleId,
    required this.relationshipType,
    required this.statusType,
    required this.fromDate,
    this.thruDate,
    this.priorityType,
    this.description,
  });

  final String id;
  final String fromPartyId;
  final String toPartyId;
  final String fromRoleId;
  final String toRoleId;
  final PartyRelationshipType relationshipType;
  final PartyRelationshipStatus statusType;
  final DateTime fromDate;
  final DateTime? thruDate;
  final int? priorityType;
  final String? description;

  bool isActiveAt(DateTime asOf) {
    final startsBeforeOrOn = !fromDate.isAfter(asOf);
    final endsAfterOrOn = thruDate == null || !thruDate!.isBefore(asOf);
    return statusType == PartyRelationshipStatus.active &&
        startsBeforeOrOn &&
        endsAfterOrOn;
  }

  factory PartyRelationship.fromJson(Map<String, dynamic> json) {
    return PartyRelationship(
      id: json['id'] as String,
      fromPartyId: json['fromPartyId'] as String,
      toPartyId: json['toPartyId'] as String,
      fromRoleId: json['fromRoleId'] as String,
      toRoleId: json['toRoleId'] as String,
      relationshipType: PartyRelationshipType.values.byName(
        json['relationshipType'] as String,
      ),
      statusType: PartyRelationshipStatus.values.byName(
        json['statusType'] as String,
      ),
      fromDate: DateTime.parse(json['fromDate'] as String),
      thruDate: json['thruDate'] == null
          ? null
          : DateTime.parse(json['thruDate'] as String),
      priorityType: json['priorityType'] as int?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fromPartyId': fromPartyId,
      'toPartyId': toPartyId,
      'fromRoleId': fromRoleId,
      'toRoleId': toRoleId,
      'relationshipType': relationshipType.name,
      'statusType': statusType.name,
      'fromDate': fromDate.toIso8601String(),
      'thruDate': thruDate?.toIso8601String(),
      'priorityType': priorityType,
      'description': description,
    };
  }
}
