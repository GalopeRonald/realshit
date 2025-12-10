import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- COLLECTIONS ---
  CollectionReference get _usersRef => _db.collection('users');
  CollectionReference get _ticketsRef => _db.collection('tickets');
  CollectionReference get _transactionsRef => _db.collection('transactions');
  DocumentReference get _systemRef => _db.collection('system').doc('queue_state');

  // --- USER MANAGEMENT ---
  Future<void> registerUser(String id, String name, String role, String email) async {
    // NOTE: Storing the ID as the document ID, which is good.
    await _usersRef.doc(id).set({
      'id': id,
      'name': name,
      'role': role,
      'email': email,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> getUser(String id) async {
    try {
      final doc = await _usersRef.doc(id).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print("Error fetching user: $e");
    }
    return null;
  }

  // --- QUEUE & PAYMENT MANAGEMENT ---

  Stream<int> getCurrentServingStream() {
    return _systemRef.snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return (snapshot.data() as Map<String, dynamic>)['current_serving'] ?? 100;
      }
      return 100;
    });
  }

  // Listen to the Ledger (List of Tickets)
  Stream<List<Map<String, dynamic>>> getLedgerStream() {
    return _ticketsRef
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'ticket': data['ticket'] ?? '???',
          // FIX: Ensure we use the actual student_id saved in Firestore
          'student_id': data['student_id'] ?? 'Unknown',
          'hash': data['hash'] ?? 'Pending',
          'status': data['status'] ?? 'WAITING',
          'timestamp': data['timestamp'],
        };
      }).toList();
    });
  }

  // Create a Paid Ticket
  Future<String> createPaidTicket(String studentId, String txHash, double amount) async {
    final batch = _db.batch();

    // 1. Get current ticket counter
    final sysSnap = await _systemRef.get();
    int lastMinted = 100;
    if (sysSnap.exists && sysSnap.data() != null) {
      lastMinted = (sysSnap.data() as Map<String, dynamic>)['last_minted'] ?? 100;
    }
    int newTicketNum = lastMinted + 1;
    String ticketCode = 'A-$newTicketNum';

    // 2. Add to "transactions" (Permanent Proof of Payment)
    final txDoc = _transactionsRef.doc(txHash);
    batch.set(txDoc, {
      'hash': txHash,
      'student_id': studentId, // Using the correct ID
      'amount': amount,
      'ticket_issued': ticketCode,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'VERIFIED',
    });

    // 3. Add to "tickets" (Temporary Queue Item)
    final ticketDoc = _ticketsRef.doc();
    batch.set(ticketDoc, {
      'ticket': ticketCode,
      'student_id': studentId, // Using the correct ID
      'hash': txHash,
      'status': 'WAITING',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // 4. Update System Counter
    await _systemRef.set({'last_minted': newTicketNum}, SetOptions(merge: true));

    // Commit all changes
    await batch.commit();

    return ticketCode; // Return the code so UI can show it
  }

  Future<void> callNext(int nextNumber) async {
    // Update system status
    await _systemRef.set({'current_serving': nextNumber}, SetOptions(merge: true));

    // Also update the status of the ticket in the 'tickets' collection to SERVED
    // Note: In real app, you'd want to query by 'ticket' field accurately
    final query = await _ticketsRef.where('ticket', isEqualTo: 'A-$nextNumber').limit(1).get();
    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({'status': 'SERVED'});
    }
  }

  // --- ADMIN ACTIONS ---
  Future<void> resetQueue() async {
    await _systemRef.set({
      'current_serving': 100,
      'last_minted': 100,
    });

    final snapshot = await _ticketsRef.get();
    if (snapshot.docs.isNotEmpty) {
      final batch = _db.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}