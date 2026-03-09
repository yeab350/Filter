class User {
  User({
    required this.firstName,
    required this.lastName,
    required this.id,
    required this.lastSeen,
    required this.sex,
    required this.followersCount,
    required this.countryId,
    required this.countryTitle,
    required this.cityId,
    required this.cityTitle,
    required this.bdate,
    required this.byear,
    required this.contacts,
    required this.connections,
    required this.canWritePrivateMessage,
    required this.canPost,
  });

  final String firstName;
  final String lastName;
  final int? id;
  final String lastSeen;
  final int? sex;
  final int followersCount;
  final int? countryId;
  final String countryTitle;
  final int? cityId;
  final String cityTitle;
  final String bdate;
  final int? byear;
  final String contacts;
  final String connections;
  final int? canWritePrivateMessage;
  final int? canPost;

  factory User.fromCsvMap(Map<String, String> row) {
    int? parseInt(String key) {
      final value = row[key]?.trim() ?? '';
      if (value.isEmpty) {
        return null;
      }
      return int.tryParse(value);
    }

    return User(
      firstName: (row['first_name'] ?? '').trim(),
      lastName: (row['last_name'] ?? '').trim(),
      id: parseInt('id'),
      lastSeen: (row['last_seen'] ?? '').trim(),
      sex: parseInt('sex'),
      followersCount: parseInt('followers_count') ?? 0,
      countryId: parseInt('country_id'),
      countryTitle: (row['country_title'] ?? '').trim(),
      cityId: parseInt('city_id'),
      cityTitle: (row['city_title'] ?? '').trim(),
      bdate: (row['bdate'] ?? '').trim(),
      byear: parseInt('byear'),
      contacts: (row['contacts'] ?? '').trim(),
      connections: (row['connections'] ?? '').trim(),
      canWritePrivateMessage: parseInt('can_write_private_message'),
      canPost: parseInt('can_post'),
    );
  }
}
