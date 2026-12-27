/// The name and contacts a member may change, as on the website's profile page.
enum ProfileField {
  fullName('full_name', maxLength: 255),
  phoneNumber('phone_number', maxLength: 20),
  email('email', maxLength: 254);

  const ProfileField(this.key, {required this.maxLength});

  final String key;
  final int maxLength;
}

class ContactProfile {
  const ContactProfile(this._values);

  final Map<ProfileField, String> _values;

  factory ContactProfile.fromJson(Map<String, dynamic> json) {
    return ContactProfile({
      for (final field in ProfileField.values)
        field: json[field.key]?.toString() ?? '',
    });
  }

  String operator [](ProfileField field) => _values[field] ?? '';

  /// The fields whose value differs from [saved], ready to send.
  Map<String, String> changesFrom(ContactProfile saved) {
    return {
      for (final field in ProfileField.values)
        if (this[field] != saved[field]) field.key: this[field],
    };
  }
}
