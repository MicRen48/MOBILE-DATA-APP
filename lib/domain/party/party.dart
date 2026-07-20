import 'dart:convert';

import 'party_role.dart';

enum PartyType { person, organization }

abstract class Party {
  const Party({
    required this.id,
    required this.name,
    required this.description,
    this.createdAt,
    this.updatedAt,
    this.roles = const [],
  });

  final String id;
  final String name;
  final String description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<PartyRole> roles;

  PartyType get type;

  factory Party.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? PartyType.person.name;
    switch (type) {
      case 'organization':
        return OrganizationParty.fromJson(json);
      case 'person':
      default:
        return PersonParty.fromJson(json);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'roles': roles.map((role) => role.toJson()).toList(),
    };
  }

  String toJsonString() => jsonEncode(toJson());
}

class PersonParty extends Party {
  const PersonParty({
    required super.id,
    required super.name,
    super.description = '',
    super.createdAt,
    super.updatedAt,
    super.roles,
  });

  @override
  PartyType get type => PartyType.person;

  factory PersonParty.fromJson(Map<String, dynamic> json) {
    return PersonParty(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      roles: (json['roles'] as List<dynamic>? ?? const [])
          .map((role) => PartyRole.fromJson(role as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {...super.toJson(), 'type': type.name};
  }
}

class OrganizationParty extends Party {
  const OrganizationParty({
    required super.id,
    required super.name,
    super.description = '',
    super.createdAt,
    super.updatedAt,
    super.roles,
  });

  @override
  PartyType get type => PartyType.organization;

  factory OrganizationParty.fromJson(Map<String, dynamic> json) {
    return OrganizationParty(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      roles: (json['roles'] as List<dynamic>? ?? const [])
          .map((role) => PartyRole.fromJson(role as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {...super.toJson(), 'type': type.name};
  }
}
