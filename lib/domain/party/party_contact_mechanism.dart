enum ContactMechanismType {
  postalAddress,
  telecommunicationsNumber,
  electronicAddress,
}

class ContactMechanism {
  const ContactMechanism({
    required this.id,
    required this.type,
    required this.value,
    this.description,
  });

  final String id;
  final ContactMechanismType type;
  final String value;
  final String? description;

  factory ContactMechanism.fromJson(Map<String, dynamic> json) {
    return ContactMechanism(
      id: json['id'] as String,
      type: ContactMechanismType.values.byName(json['type'] as String),
      value: json['value'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'value': value,
      'description': description,
    };
  }
}

/// Specialized contact mechanism for telephone numbers with component fields.
class TelecomNumber extends ContactMechanism {
  TelecomNumber({
    required String id,
    required this.countryCode,
    required this.areaCode,
    required this.number,
    String? description,
  }) : super(
         id: id,
         type: ContactMechanismType.telecommunicationsNumber,
         value: '${countryCode.trim()}${areaCode.trim()}${number.trim()}',
         description: description,
       );

  final String countryCode;
  final String areaCode;
  final String number;

  factory TelecomNumber.fromJson(Map<String, dynamic> json) {
    // Prefer explicit components if provided, otherwise attempt to parse `value`.
    final id = json['id'] as String;
    final description = json['description'] as String?;
    if (json.containsKey('countryCode') ||
        json.containsKey('areaCode') ||
        json.containsKey('number')) {
      return TelecomNumber(
        id: id,
        countryCode: json['countryCode'] as String? ?? '',
        areaCode: json['areaCode'] as String? ?? '',
        number: json['number'] as String? ?? '',
        description: description,
      );
    }

    final value = json['value'] as String? ?? '';
    // Naive parsing: try to split as +<country><area><number> or fallback to whole value as number.
    final cleaned = value.replaceAll(RegExp(r'[^0-9+]'), '');
    String cc = '';
    String ac = '';
    String num = cleaned;
    if (cleaned.startsWith('+')) {
      // take up to 3 digits for country code
      final rest = cleaned.substring(1);
      cc = '+' + (rest.length <= 3 ? rest : rest.substring(0, 3));
      num = rest.substring(cc.length - 1);
    }

    return TelecomNumber(
      id: id,
      countryCode: cc,
      areaCode: ac,
      number: num,
      description: description,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'countryCode': countryCode,
      'areaCode': areaCode,
      'number': number,
      'value': value,
      'description': description,
    };
  }
}

/// Postal address with component fields.
class PostalAddress extends ContactMechanism {
  PostalAddress({
    required String id,
    required this.street1,
    this.street2,
    required this.city,
    required this.stateProvince,
    required this.postalCode,
    required this.country,
    String? description,
  }) : super(
         id: id,
         type: ContactMechanismType.postalAddress,
         value:
             '${street1}${street2 != null && street2.isNotEmpty ? ', $street2' : ''}, $city, $stateProvince, $postalCode, $country',
         description: description,
       );

  final String street1;
  final String? street2;
  final String city;
  final String stateProvince;
  final String postalCode;
  final String country;

  factory PostalAddress.fromJson(Map<String, dynamic> json) {
    return PostalAddress(
      id: json['id'] as String,
      street1: json['street1'] as String? ?? '',
      street2: json['street2'] as String?,
      city: json['city'] as String? ?? '',
      stateProvince: json['stateProvince'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
      description: json['description'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'street1': street1,
      'street2': street2,
      'city': city,
      'stateProvince': stateProvince,
      'postalCode': postalCode,
      'country': country,
      'value': value,
      'description': description,
    };
  }
}

/// Electronic contact (email, URL, etc.).
class ElectronicAddress extends ContactMechanism {
  ElectronicAddress({
    required String id,
    required this.address,
    this.addressType,
    String? description,
  }) : super(
         id: id,
         type: ContactMechanismType.electronicAddress,
         value: address,
         description: description,
       );

  final String address;
  final String? addressType; // e.g. 'email', 'url'

  factory ElectronicAddress.fromJson(Map<String, dynamic> json) {
    return ElectronicAddress(
      id: json['id'] as String,
      address: json['address'] as String? ?? json['value'] as String? ?? '',
      addressType: json['addressType'] as String?,
      description: json['description'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'address': address,
      'addressType': addressType,
      'value': value,
      'description': description,
    };
  }
}

class PartyContactMechanism {
  const PartyContactMechanism({
    required this.id,
    required this.partyId,
    required this.contactMechanismId,
    required this.fromDate,
    this.thruDate,
    this.isPreferred = false,
  });

  final String id;
  final String partyId;
  final String contactMechanismId;
  final DateTime fromDate;
  final DateTime? thruDate;
  final bool isPreferred;

  bool isActiveAt(DateTime asOf) {
    final startsBeforeOrOn = !fromDate.isAfter(asOf);
    final endsAfterOrOn = thruDate == null || !thruDate!.isBefore(asOf);
    return startsBeforeOrOn && endsAfterOrOn;
  }

  factory PartyContactMechanism.fromJson(Map<String, dynamic> json) {
    return PartyContactMechanism(
      id: json['id'] as String,
      partyId: json['partyId'] as String,
      contactMechanismId: json['contactMechanismId'] as String,
      fromDate: DateTime.parse(json['fromDate'] as String),
      thruDate: json['thruDate'] == null
          ? null
          : DateTime.parse(json['thruDate'] as String),
      isPreferred: json['isPreferred'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'contactMechanismId': contactMechanismId,
      'fromDate': fromDate.toIso8601String(),
      'thruDate': thruDate?.toIso8601String(),
      'isPreferred': isPreferred,
    };
  }
}
