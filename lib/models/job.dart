/// نموذج الوظيفة / طلب العمل المنشور من صاحب العمل
class Job {
  final String id;
  final String employerId;
  final String employerName;
  final String title;
  final String description;
  final String profession;
  final String city;
  final num salary;
  final String salaryType; // يومي | شهري | عن المهمة
  final String status; // open | assigned | done
  final int applicantsCount;
  final String? workerId;
  final DateTime? createdAt;

  const Job({
    required this.id,
    required this.employerId,
    required this.employerName,
    required this.title,
    required this.description,
    required this.profession,
    required this.city,
    required this.salary,
    required this.salaryType,
    this.status = 'open',
    this.applicantsCount = 0,
    this.workerId,
    this.createdAt,
  });

  factory Job.fromDoc(dynamic doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return Job(
      id: doc.id,
      employerId: (map['employerId'] ?? '') as String,
      employerName: (map['employerName'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      profession: (map['profession'] ?? '') as String,
      city: (map['city'] ?? '') as String,
      salary: (map['salary'] ?? 0) as num,
      salaryType: (map['salaryType'] ?? 'يومي') as String,
      status: (map['status'] ?? 'open') as String,
      applicantsCount: (map['applicantsCount'] ?? 0) as int,
      workerId: map['workerId'] as String?,
      createdAt: (map['createdAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'employerId': employerId,
      'employerName': employerName,
      'title': title,
      'description': description,
      'profession': profession,
      'city': city,
      'salary': salary,
      'salaryType': salaryType,
      'status': status,
      'applicantsCount': applicantsCount,
      'workerId': workerId,
      'createdAt': createdAt,
    };
  }
}
