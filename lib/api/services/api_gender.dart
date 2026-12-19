String apiGender(String value) => switch (value.trim().toLowerCase()) {
  'male' => 'MALE',
  'female' => 'FEMALE',
  'other' || 'others' => 'OTHER',
  _ => throw const FormatException('Select a valid gender.'),
};
