class Doctor {
  final int userId;
  final String name;
  final String? specialty;
  final String? hospital;
  final String? area;
  final String? phone;
  final String? licenseNumber;
  final int? experienceYears;
  final String? bio;
  final String? location;
  final double? consultationFee;
  final double rating;
  final String? email;
  final int reviewCount;
  final List<TimeSlot> timeSlots;
  final List<Review> reviews;

  Doctor({
    required this.userId,
    required this.name,
    this.specialty,
    this.hospital,
    this.area,
    this.phone,
    this.licenseNumber,
    this.experienceYears,
    this.bio,
    this.location,
    this.consultationFee,
    this.rating = 0,
    this.email,
    this.reviewCount = 0,
    this.timeSlots = const [],
    this.reviews = const [],
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      specialty: json['specialty'],
      hospital: json['hospital'],
      area: json['area'],
      phone: json['phone'],
      licenseNumber: json['licenseNumber'],
      experienceYears: json['experienceYears'],
      bio: json['bio'],
      location: json['location'],
      consultationFee: (json['consultationFee'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      email: json['user'] != null ? json['user']['email'] : null,
      reviewCount: json['_count'] != null ? (json['_count']['reviews'] ?? 0) : (json['reviews']?.length ?? 0),
      timeSlots: (json['timeSlots'] as List?)?.map((e) => TimeSlot.fromJson(e)).toList() ?? const [],
      reviews: (json['reviews'] as List?)?.map((e) => Review.fromJson(e)).toList() ?? const [],
    );
  }
}

class TimeSlot {
  final int? id;
  final String day;
  final String? date;
  final String startTime;
  final String endTime;

  TimeSlot({this.id, required this.day, this.date, required this.startTime, required this.endTime});

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'],
      day: json['day'] ?? '',
      date: json['date'],
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        if (date != null && date!.isNotEmpty) 'date': date,
        'startTime': startTime,
        'endTime': endTime,
      };
}

class Review {
  final int? id;
  final int patientId;
  final int doctorId;
  final int rating;
  final String? comment;
  final String? patientName;

  Review({this.id, required this.patientId, required this.doctorId, required this.rating, this.comment, this.patientName});

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      patientId: json['patientId'] ?? 0,
      doctorId: json['doctorId'] ?? 0,
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      patientName: json['patient'] != null ? json['patient']['name'] : null,
    );
  }
}

class Appointment {
  final int id;
  final int patientId;
  final int doctorId;
  final DateTime date;
  final String time;
  final String? reason;
  final String status;
  final String? doctorName;
  final String? doctorSpecialty;
  final double? doctorFee;
  final double? doctorRating;
  final String? patientName;
  final String? patientEmail;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.date,
    required this.time,
    this.reason,
    required this.status,
    this.doctorName,
    this.doctorSpecialty,
    this.doctorFee,
    this.doctorRating,
    this.patientName,
    this.patientEmail,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? 0,
      patientId: json['patientId'] ?? 0,
      doctorId: json['doctorId'] ?? 0,
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      time: json['time'] ?? '',
      reason: json['reason'],
      status: json['status'] ?? 'pending',
      doctorName: json['doctor'] != null ? json['doctor']['name'] : null,
      doctorSpecialty: json['doctor'] != null ? json['doctor']['specialty'] : null,
      doctorFee: json['doctor'] != null ? (json['doctor']['consultationFee'] as num?)?.toDouble() : null,
      doctorRating: json['doctor'] != null ? (json['doctor']['rating'] as num?)?.toDouble() : null,
      patientName: json['patient'] != null ? json['patient']['name'] : null,
      patientEmail: json['patient'] != null && json['patient']['user'] != null ? json['patient']['user']['email'] : null,
    );
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}
