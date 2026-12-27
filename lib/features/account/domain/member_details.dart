/// The details a member may change without the church office.
///
/// Names and lengths follow the server's `MemberSelfDetailsForm`; labels follow
/// the website's profile page.
enum DetailField {
  education('education', 'Education · Elimu'),
  occupation('occupation', 'Occupation · Kazi au shughuli'),
  workplace('workplace', 'Workplace · Mahali pa kazi'),
  skills(
    'professional_skills',
    'Skills or profession · Ujuzi au fani',
    maxLength: 255,
  ),
  area('residence_area', 'Area · Eneo'),
  neighborhood('residence_neighborhood', 'Neighborhood · Mtaa'),
  street('residence_street', 'Street · Barabara'),
  houseNumber(
    'residence_house_number',
    'House number · Namba ya nyumba',
    maxLength: 40,
  ),
  directions(
    'residence_directions',
    'Directions · Maelekezo ya kufika',
    maxLength: 255,
  );

  const DetailField(this.key, this.label, {this.maxLength = 120});

  final String key;
  final String label;
  final int maxLength;
}

class MemberDetails {
  const MemberDetails(this._values);

  final Map<DetailField, String> _values;

  factory MemberDetails.fromJson(Map<String, dynamic> json) {
    return MemberDetails({
      for (final field in DetailField.values)
        field: json[field.key]?.toString() ?? '',
    });
  }

  String operator [](DetailField field) => _values[field] ?? '';

  /// The fields whose value differs from [saved], ready to send.
  Map<String, String> changesFrom(MemberDetails saved) {
    return {
      for (final field in DetailField.values)
        if (this[field] != saved[field]) field.key: this[field],
    };
  }
}

/// Education levels offered at registration, with their Swahili names.
const educationLevels = {
  'Primary': 'Msingi',
  'Secondary': 'Sekondari',
  'Certificate': 'Cheti',
  'Diploma': 'Stashahada',
  'Degree': 'Shahada',
  'Postgraduate': 'Uzamili',
};
