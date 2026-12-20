/// نموذج طلب التقديم على وظيفة
class JobApplication {
  final String id;
  final String jobId;
  final String jobTitle;
  final String employerId;
  final String workerId;
  final String workerName;
  final String? workerProfession;
  final String workerCity;
  final String message;
  final String status; // pending | accepted | rejected
  final DateTime? createdAt;

  const JobApplication({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.employerId,
    required this.workerId,
    required this.workerName,
    this.workerProfession,
    this.workerCity = '',
    this.message = '',
    this.status = 'pending',
    this.createdAt,
  });

  factory JobApplication.fromDoc(dynamic doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return JobApplication(
      id: doc.id,
      jobId: (map['jobId'] ?? '') as String,
      jobTitle: (map['jobTitle'] ?? '') as String,
      employerId: (map['employerId'] ?? '') as String,
      workerId: (map['workerId'] ?? '') as String,
      workerName: (map['workerName'] ?? '') as String,
      workerProfession: map['workerProfession'] as String?,
      workerCity: (map['workerCity'] ?? '') as String,
      message: (map['message'] ?? '') as String,
      status: (map['status'] ?? 'pending') as String,
      createdAt: (map['createdAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'jobId': jobId,
      'jobTitle': jobTitle,
      'employerId': employerId,
      'workerId': workerId,
      'workerName': workerName,
      'workerProfession': workerProfession,
      'workerCity': workerCity,
      'message': message,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
