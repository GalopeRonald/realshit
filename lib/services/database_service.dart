import 'dart:async';

/// --- CENTRALIZED DATA LAYER (Simulates Firebase Realtime Database) ---
/// As defined in Chapter 3, Figure 3.1 of your thesis.
/// This service manages the "Off-Chain" data and ensures all screens
/// (Student, Cashier, Admin) stay in sync in real-time.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // --- MOCK DATABASE STATE ---
  int _currentServing = 102;
  final List<Map<String, dynamic>> _queueLedger = [
    {'ticket': 'A-104', 'id': '2023-1004', 'hash': '0x1d...4E', 'status': 'WAITING', 'timestamp': DateTime.now().subtract(const Duration(minutes: 5))},
    {'ticket': 'A-103', 'id': '2023-1003', 'hash': '0x9c...3D', 'status': 'WAITING', 'timestamp': DateTime.now().subtract(const Duration(minutes: 10))},
    {'ticket': 'A-102', 'id': '2023-1002', 'hash': '0x8b...2C', 'status': 'SERVED', 'timestamp': DateTime.now().subtract(const Duration(minutes: 15))},
    {'ticket': 'A-101', 'id': '2023-1001', 'hash': '0x7a...9F', 'status': 'SERVED', 'timestamp': DateTime.now().subtract(const Duration(minutes: 20))},
  ];

  // --- STREAMS (The "Real-Time" aspect) ---
  // These StreamControllers broadcast updates to any screen listening
  final _queueController = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _servingController = StreamController<int>.broadcast();

  // Getters for Streams
  Stream<List<Map<String, dynamic>>> get queueStream => _queueController.stream;
  Stream<int> get servingStream => _servingController.stream;

  // Getters for current value (Snapshot)
  int get currentServing => _currentServing;
  List<Map<String, dynamic>> get currentLedger => _queueLedger;

  // --- ACTIONS ---

  /// Called by Cashier to move queue forward
  void callNext() {
    _currentServing++;

    // Update the status of the new serving number in ledger if it exists
    final index = _queueLedger.indexWhere((item) => item['ticket'] == 'A-$_currentServing');
    if (index != -1) {
      _queueLedger[index]['status'] = 'SERVED';
    }

    // Broadcast updates to all listeners
    _servingController.add(_currentServing);
    _queueController.add(List.from(_queueLedger)); // Send copy to trigger refresh
  }

  /// Called by Student to get a new ticket
  String generateTicket(String studentId, String txHash) {
    int lastTicketNum = int.parse(_queueLedger.first['ticket'].split('-')[1]);
    int newTicketNum = lastTicketNum + 1;
    String ticketCode = 'A-$newTicketNum';

    Map<String, dynamic> newEntry = {
      'ticket': ticketCode,
      'id': studentId,
      'hash': txHash,
      'status': 'WAITING',
      'timestamp': DateTime.now()
    };

    // Add to top of list (LIFO display or FIFO logic depending on UI preference, usually append for FIFO)
    _queueLedger.insert(0, newEntry);

    // Broadcast update
    _queueController.add(List.from(_queueLedger));

    return ticketCode;
  }
}