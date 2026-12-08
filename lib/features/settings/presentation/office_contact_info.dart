class OfficeContact {
  const OfficeContact({
    this.name = '',
    this.addressLines = const [],
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.website = '',
    this.hours = '',
    this.latitude,
    this.longitude,
  });

  final String name;

  final List<String> addressLines;

  final String phone;

  final String whatsapp;

  final String email;
  final String website;

  final String hours;

  final double? latitude;
  final double? longitude;

  bool get hasMap => latitude != null && longitude != null;

  bool get hasAny =>
      name.isNotEmpty ||
      addressLines.isNotEmpty ||
      phone.isNotEmpty ||
      email.isNotEmpty ||
      hours.isNotEmpty ||
      hasMap;

  String get fullAddress => addressLines.join(', ');
}

/// TODO: replace with your real details.
const officeContact = OfficeContact(
  name: 'Indocampas Tech Private Limited',
  addressLines: [
    'Tidel Neo, Thiruchitrambalam-Koot Road, Vanur, Villupuram, Thiruchitrambalam, Tamil Nadu 605111'
  ],
  phone: '',
  whatsapp: '',
  website: '',
  email: '',
  hours: '9.30 AM - 6.30 PM',
  latitude: null,
  longitude: null,
);
