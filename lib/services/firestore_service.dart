import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/chat_models.dart';
import '../models/job.dart';
import '../models/job_application.dart';

/// كل عمليات قاعدة البيانات (Firestore)
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _users => _db.collection('users');
  CollectionReference get _jobs => _db.collection('jobs');
  CollectionReference get _applications => _db.collection('applications');
  CollectionReference get _chats => _db.collection('chats');

  // ======================= المستخدمون =======================

  Stream<AppUser?> userStream(String uid) {
    return _users.doc(uid).snapshots().map(
          (d) => d.exists ? AppUser.fromMap(uid, d.data() as Map<String, dynamic>) : null,
        );
  }

  Future<AppUser?> getUser(String uid) async {
    final d = await _users.doc(uid).get();
    if (!d.exists) return null;
    return AppUser.fromMap(uid, d.data() as Map<String, dynamic>);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) {
    return _users.doc(uid).update(data);
  }

  /// تقييم عامل — يحدث المجموع والعدد تلقائيًا
  Future<void> rateWorker({
    required String workerId,
    required String raterId,
    required int stars,
  }) async {
    final ratingRef = _users.doc(workerId).collection('ratings').doc(raterId);
    final workerRef = _users.doc(workerId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ratingRef);
      final oldStars = snap.exists ? (snap.data()!['stars'] ?? 0) as int : 0;

      tx.set(ratingRef, {'stars': stars, 'ratedAt': DateTime.now()});

      final diff = stars - oldStars;
      final countDelta = snap.exists ? 0 : 1;
      tx.update(workerRef, {
        'ratingSum': FieldValue.increment(diff),
        'ratingCount': FieldValue.increment(countDelta),
      });
    });
  }

  /// هل قيّم المستخدم هذا العامل سابقًا؟
  Future<bool> hasRated({required String workerId, required String raterId}) async {
    final d = await _users.doc(workerId).collection('ratings').doc(raterId).get();
    return d.exists;
  }

  // ======================= الوظائف =======================

  /// بث الوظائف مع فلاتر — الترتيب يتم محليًا لتجنب الحاجة لفهارس مركّبة
  Stream<List<Job>> jobsStream({
    String? profession,
    String? city,
    String? employerId,
    String? workerId,
    String? status,
  }) {
    Query q = _jobs;
    if (profession != null && profession.isNotEmpty) {
      q = q.where('profession', isEqualTo: profession);
    }
    if (city != null && city.isNotEmpty) {
      q = q.where('city', isEqualTo: city);
    }
    if (employerId != null) {
      q = q.where('employerId', isEqualTo: employerId);
    }
    if (workerId != null) {
      q = q.where('workerId', isEqualTo: workerId);
    }
    if (status != null) {
      q = q.where('status', isEqualTo: status);
    }
    return q.snapshots().map((s) {
      final list = s.docs.map(Job.fromDoc).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  /// بث قائمة العمال مع فلاتر (الترتيب والبحث يتمّان محليًا)
  Stream<List<AppUser>> workersStream({String? profession, String? city}) {
    Query q = _users.where('role', isEqualTo: 'worker');
    if (profession != null && profession.isNotEmpty) {
      q = q.where('profession', isEqualTo: profession);
    }
    if (city != null && city.isNotEmpty) {
      q = q.where('city', isEqualTo: city);
    }
    return q.snapshots().map((s) => s.docs
        .map((d) => AppUser.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList());
  }

  /// بث وظيفة واحدة حسب المعرّف
  Stream<Job?> jobStream(String jobId) {
    return _jobs.doc(jobId).snapshots().map(
          (d) => d.exists ? Job.fromDoc(d) : null,
        );
  }

  Future<String> postJob({
    required AppUser employer,
    required String title,
    required String description,
    required String profession,
    required String city,
    required num salary,
    required String salaryType,
  }) async {
    final doc = _jobs.doc();
    await doc.set({
      'employerId': employer.uid,
      'employerName': employer.name,
      'title': title.trim(),
      'description': description.trim(),
      'profession': profession,
      'city': city,
      'salary': salary,
      'salaryType': salaryType,
      'status': kJobOpen,
      'applicantsCount': 0,
      'workerId': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateJob(String jobId, Map<String, dynamic> data) {
    return _jobs.doc(jobId).update(data);
  }

  Future<void> deleteJob(String jobId) async {
    // حذف الطلبات المرتبطة أولًا
    final apps = await _applications.where('jobId', isEqualTo: jobId).get();
    final batch = _db.batch();
    for (final d in apps.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_jobs.doc(jobId));
    await batch.commit();
  }

  // ======================= طلبات التقديم =======================

  Future<void> applyToJob({
    required Job job,
    required AppUser worker,
    required String message,
  }) async {
    final existing =
        await _applications.where('jobId', isEqualTo: job.id).where('workerId', isEqualTo: worker.uid).get();
    if (existing.docs.isNotEmpty) {
      throw Exception('لقد قدّمت على هذه الوظيفة مسبقًا.');
    }

    final batch = _db.batch();
    final appRef = _applications.doc();

    batch.set(appRef, {
      'jobId': job.id,
      'jobTitle': job.title,
      'employerId': job.employerId,
      'workerId': worker.uid,
      'workerName': worker.name,
      'workerProfession': worker.profession,
      'workerCity': worker.city,
      'message': message.trim(),
      'status': kAppPending,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(_jobs.doc(job.id), {
      'applicantsCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  Stream<List<JobApplication>> applicationsStream({
    String? jobId,
    String? workerId,
  }) {
    Query q = _applications;
    if (jobId != null) q = q.where('jobId', isEqualTo: jobId);
    if (workerId != null) q = q.where('workerId', isEqualTo: workerId);
    return q.snapshots().map((s) {
      final list = s.docs.map(JobApplication.fromDoc).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  /// قبول طلب: يحدّث حالة الطلب + يعيّن العامل على الوظيفة
  Future<void> acceptApplication(JobApplication app) async {
    final batch = _db.batch();
    batch.update(_applications.doc(app.id), {'status': kAppAccepted});
    batch.update(_jobs.doc(app.jobId), {
      'status': kJobAssigned,
      'workerId': app.workerId,
    });
    await batch.commit();
  }

  Future<void> rejectApplication(String appId) {
    return _applications.doc(appId).update({'status': kAppRejected});
  }

  /// إنهاء العمل في وظيفة
  Future<void> completeJob(String jobId) {
    return _jobs.doc(jobId).update({'status': kJobDone});
  }

  // ======================= المحادثات =======================

  static String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}__${ids[1]}';
  }

  Future<void> sendMessage({
    required String myUid,
    required String myName,
    required String myRole,
    required String otherUid,
    required String otherName,
    required String otherRole,
    required String text,
  }) async {
    final cid = chatIdFor(myUid, otherUid);
    final chatRef = _chats.doc(cid);
    final msgRef = chatRef.collection('messages').doc();

    await _db.runTransaction((tx) async {
      tx.set(msgRef, {
        'senderId': myUid,
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      tx.set(chatRef, {
        'participants': [myUid, otherUid],
        'names': {myUid: myName, otherUid: otherName},
        'roles': {myUid: myRole, otherUid: otherRole},
        'lastMessage': text.trim(),
        'lastSenderId': myUid,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Stream<List<ChatMessage>> messagesStream(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .limit(200)
        .snapshots()
        .map((s) => s.docs.map(ChatMessage.fromDoc).toList());
  }

  Stream<List<Chat>> chatsStream(String myUid) {
    return _chats
        .where('participants', arrayContains: myUid)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => Chat.fromDoc(d, myUid)).toList();
      list.sort((a, b) => (b.lastMessageAt ?? DateTime(0)).compareTo(a.lastMessageAt ?? DateTime(0)));
      return list;
    });
  }
}
