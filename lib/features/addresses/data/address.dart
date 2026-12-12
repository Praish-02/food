/// Django sends these names as text: "home", "work" or "other".
enum AddressLabel { home, work, other }

/// A place where the user wants food delivered.
class Address {
  const Address({
    this.id,
    required this.label,
    required this.house,
    required this.area,
    this.landmark = '',
    required this.city,
    required this.pincode,
    required this.contactName,
    required this.contactPhone,
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as int,
        // A label this version of the app doesn't know becomes "other".
        label: AddressLabel.values.asNameMap()[json['label']] ??
            AddressLabel.other,
        house: json['house'] as String,
        area: json['area'] as String,
        landmark: json['landmark'] as String? ?? '',
        city: json['city'] as String,
        pincode: json['pincode'] as String,
        contactName: json['contact_name'] as String,
        contactPhone: json['contact_phone'] as String,
        isDefault: json['is_default'] as bool? ?? false,
      );

  /// Null while the address isn't saved yet.
  final int? id;
  final AddressLabel label;

  /// Flat or house number and building.
  final String house;

  /// Street, area or colony.
  final String area;

  /// Empty when there is none.
  final String landmark;
  final String city;
  final String pincode;

  /// Who the rider calls. The phone number comes as +91XXXXXXXXXX.
  final String contactName;
  final String contactPhone;

  /// The address the app picks by itself. Django makes sure there is
  /// exactly one.
  final bool isDefault;

  /// "Flat 12, Main Market Road, Near SBI Bank, Robertsganj 231216"
  String get oneLine => [
        house,
        area,
        if (landmark.isNotEmpty) landmark,
        '$city $pincode',
      ].join(', ');

  /// What Django needs to save the address.
  Map<String, dynamic> toJson() => {
        'label': label.name,
        'house': house,
        'area': area,
        'landmark': landmark,
        'city': city,
        'pincode': pincode,
        'contact_name': contactName,
        'contact_phone': contactPhone,
        'is_default': isDefault,
      };
}
