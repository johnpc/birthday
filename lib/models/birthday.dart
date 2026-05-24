import 'dart:convert';

class Birthday {
  final String id;
  final String firstName;
  final String lastName;
  final int month;
  final int day;
  final int? year;

  Birthday({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.month,
    required this.day,
    this.year,
  });

  String get fullName => '$firstName $lastName';

  String get dateString {
    if (year != null) {
      return '$month/$day/$year';
    }
    return '$month/$day';
  }

  Birthday copyWith({
    String? firstName,
    String? lastName,
    int? month,
    int? day,
    int? year,
    bool clearYear = false,
  }) {
    return Birthday(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      month: month ?? this.month,
      day: day ?? this.day,
      year: clearYear ? null : (year ?? this.year),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'month': month,
        'day': day,
        'year': year,
      };

  factory Birthday.fromJson(Map<String, dynamic> json) => Birthday(
        id: json['id'] as String,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        month: json['month'] as int,
        day: json['day'] as int,
        year: json['year'] as int?,
      );

  static String encode(List<Birthday> birthdays) =>
      json.encode(birthdays.map((b) => b.toJson()).toList());

  static List<Birthday> decode(String encoded) =>
      (json.decode(encoded) as List)
          .map((item) => Birthday.fromJson(item as Map<String, dynamic>))
          .toList();
}
