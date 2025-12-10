import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/blockchain_simulation_service.dart'; // ENABLED SIMULATION
// import '../../services/polygon_service.dart'; // DISABLED REAL SERVICE
import '../../services/firestore_service.dart';
import '../../widgets/app_drawer.dart';

// Define the steps in the student process
enum StudentStep {
  requestQueue,     // Initial state: User sees the "Get Ticket" button
  queueStatus,       // State 2: User has reserved ticket, waits and selects transaction type
  processPayment,   // State 3: User inputs amount and executes blockchain payment
  completed,        // Final state: User received ticket (confirmed paid)
}

class StudentViewScreen extends StatefulWidget {
  const StudentViewScreen({super.key});

  @override
  State<StudentViewScreen> createState() => _StudentViewScreenState();
}

class _StudentViewScreenState extends State<StudentViewScreen> {
  final _amountController = TextEditingController();

  StudentStep _currentStep = StudentStep.requestQueue;
  String _selectedTransactionType = 'Tuition Fee';

  bool _isProcessing = false;
  double _progress = 0.0;
  String _statusText = "";
  String? _txHash;
  String? _reservedTicketNumber; // New state for the initial ticket reservation

  final List<String> _transactionOptions = ['Tuition Fee', 'Miscellaneous Fee', 'Other Transaction'];


  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  // --- LOGIC METHODS ---

  // STEP 1 Action: RESERVES the queue number (Simulated locally)
  void _requestAndReserveTicket() {
    // Fetch the last minted ticket number from Firestore snapshot to be more accurate
    FirestoreService().getLedgerStream().first.then((ledger) {
      // Determine the next expected ticket number
      final int baseTicket = 100;
      int nextNumber = baseTicket + 1;

      if (ledger.isNotEmpty) {
        // Find the highest ticket number, whether served or waiting
        int maxTicketNum = baseTicket;
        for (var item in ledger) {
          final ticket = item['ticket'].toString();
          try {
            final currentNum = int.parse(ticket.split('-')[1]);
            if (currentNum > maxTicketNum) {
              maxTicketNum = currentNum;
            }
          } catch (_) {
            // Ignore parse errors
          }
        }
        nextNumber = maxTicketNum + 1;
      }

      setState(() {
        _reservedTicketNumber = 'A-$nextNumber';
        _currentStep = StudentStep.queueStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reserved Ticket: A-$nextNumber. Please wait for your turn.')),
      );
    });
  }


  void _proceedToPaymentEntry() {
    setState(() {
      _currentStep = StudentStep.processPayment;
    });
  }

  void _startPaymentProcess() async {
    final double inputAmount = double.tryParse(_amountController.text) ?? 0;

    if (inputAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment amount must be greater than zero.")),
      );
      return;
    }
    if (_reservedTicketNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reservation lost. Please request a ticket again.")),
      );
      _reset();
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isProcessing = true;
      _statusText = "Simulating Blockchain Transaction...";
      _progress = 0.0;
    });

    final studentId = AuthService().currentUser['id'] ?? 'Unknown';

    // --- USE SIMULATION SERVICE HERE ---
    final simulationService = BlockchainSimulationService();

    try {
      // 1. Execute Simulated Transaction
      await for (final status in simulationService.payTuitionAndMintTicket(inputAmount)) {
        if (!mounted) return;
        setState(() {
          _statusText = status.step;
          _progress = status.progress;
        });

        if (status.isComplete && status.txHash != null) {
          _txHash = status.txHash;
        }
      }

      // 2. Create Ticket & Log Permanent Transaction (Official issuance)
      if (_txHash != null) {
        // The transaction hash is the static, real one from the simulation service
        String ticketCode = await FirestoreService().createPaidTicket(studentId, _txHash!, inputAmount);

        if (!mounted) return;
        setState(() {
          _isProcessing = false;
          _currentStep = StudentStep.completed;
          _reservedTicketNumber = ticketCode; // Final paid ticket
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment Confirmed! Ticket Generated.")),
        );
      } else {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Simulation Failed.")),
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusText = 'Payment failed.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("CRITICAL SIMULATION FAILURE: $e"), duration: const Duration(seconds: 5)),
      );
    }
  }

  void _reset() {
    setState(() {
      _isProcessing = false;
      _progress = 0.0;
      _statusText = "";
      _txHash = null;
      _currentStep = StudentStep.requestQueue;
      _reservedTicketNumber = null;
      _amountController.clear();
      _selectedTransactionType = 'Tuition Fee';
    });
  }

  // --- BUILD METHODS ---

  // REQUIRED: The main build method for the State class
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/student'),
      appBar: AppBar(
        title: const Text('Student Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. LIVE QUEUE MONITOR ---
            _buildQueueMonitor(),
            const SizedBox(height: 30),

            const Text('Tuition Payment', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
            const SizedBox(height: 8),
            // FIX: Use a raw string literal (r'') to allow '$'
            Text(r'Process: Get Ticket $\rightarrow$ Wait/Monitor $\rightarrow$ Pay & Confirm.', style: TextStyle(color: AppTheme.textMuted)),

            // --- SIMULATION WARNING BANNER ---
            Container(
              margin: const EdgeInsets.symmetric(vertical: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
              child: const Row(children: [
                Icon(Icons.monitor_heart, color: Colors.blue),
                SizedBox(width: 10),
                Expanded(child: Text("Mode: Simulation Active. Guaranteed success for demo purposes.", style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)))
              ]),
            ),

            // --- MAIN CONTENT BASED ON STEP ---
            _buildContentByStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildContentByStep() {
    switch (_currentStep) {
      case StudentStep.requestQueue:
        return _buildRequestQueue();
      case StudentStep.queueStatus:
        return _buildQueueStatusWaiting();
      case StudentStep.processPayment:
        return _buildPaymentForm();
      case StudentStep.completed:
        return _buildTicketResult();
      default:
        return Container();
    }
  }

  // STEP 1: Get Queue Number (Pre-Payment Reservation)
  Widget _buildRequestQueue() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Start Your Transaction",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMain),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              "Click the button to get your queue number and monitor your turn.",
              style: TextStyle(color: AppTheme.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _requestAndReserveTicket,
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('GET QUEUE NUMBER', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lpuRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // STEP 2: Queue Status and Transaction Selection (The Waiting Room)
  Widget _buildQueueStatusWaiting() {
    // Logic to calculate people ahead
    return StreamBuilder<int>(
      stream: FirestoreService().getCurrentServingStream(),
      initialData: 100,
      builder: (context, servingSnapshot) {
        final currentServing = servingSnapshot.data ?? 100;

        // Extract the reserved number
        int reservedNum = 0;
        try {
          reservedNum = int.parse(_reservedTicketNumber!.split('-')[1]);
        } catch (_) {
          // Should not happen, but safe fallback
        }

        final int peopleAhead = reservedNum > currentServing ? reservedNum - currentServing - 1 : 0;
        final bool isNear = peopleAhead <= 3 && peopleAhead > 0;
        final bool isReady = reservedNum <= currentServing;

        // Determine call status message
        String statusMessage;
        Color statusColor;

        if (isReady) {
          statusMessage = 'Your number is READY to be served!';
          statusColor = AppTheme.success;
        } else if (isNear) {
          statusMessage = 'You are near the counter. Prepare payment.';
          statusColor = AppTheme.lpuGold;
        } else {
          statusMessage = 'Please wait for your number to be called.';
          statusColor = AppTheme.info;
        }

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- TOP SECTION: TICKET AND STATUS ---
                Center(
                  child: Column(
                    children: [
                      const Text('YOUR QUEUE NUMBER', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      const SizedBox(height: 10),
                      Text(
                        _reservedTicketNumber ?? "---",
                        style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: AppTheme.lpuRed, height: 1.0),
                      ),
                      const SizedBox(height: 10),

                      // Status Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(statusMessage, style: TextStyle(fontWeight: FontWeight.bold, color: statusColor, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 30),

                // --- MIDDLE SECTION: WAIT DETAILS ---
                _QueueDetailRow(icon: Icons.person_outline, label: 'People Ahead', value: peopleAhead.toString()),
                const SizedBox(height: 10),
                _QueueDetailRow(icon: Icons.access_time, label: 'Estimated Wait', value: peopleAhead == 0 ? 'Now' : '${peopleAhead * 2} mins'),
                const Divider(height: 30),

                // --- BOTTOM SECTION: TRANSACTION TYPE & PROCEED ---
                const Text("Select Transaction Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                const SizedBox(height: 15),

                // Transaction Selection Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedTransactionType,
                  decoration: InputDecoration(
                    labelText: "Payment Type",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _transactionOptions.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedTransactionType = newValue;
                      }
                      );
                    }
                  },
                ),
                const SizedBox(height: 30),

                // Proceed Button: Disabled unless the user is READY or NEAR.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (isReady || isNear) ? _proceedToPaymentEntry : null,
                    icon: const Icon(Icons.send, size: 18),
                    label: Text(
                        isReady ? 'PROCEED TO PAYMENT ENTRY' : (isNear ? 'PREPARE PAYMENT NOW' : 'WAIT FOR YOUR TURN'),
                        style: const TextStyle(fontWeight: FontWeight.bold)
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReady ? AppTheme.success : AppTheme.lpuRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _reset,
                  child: const Center(child: Text('Cancel Reservation', style: TextStyle(color: AppTheme.textMuted))),
                )
              ],
            ),
          ),
        );
      },
    );
  }


  // STEP 3: Payment Form (Current Blockchain Logic)
  Widget _buildPaymentForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Reserved Ticket: $_reservedTicketNumber", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textMain)),
            Text("Transaction: $_selectedTransactionType", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.lpuRed)),
            const Divider(),
            const Text("Input Payment Amount", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              enabled: !_isProcessing,
              decoration: InputDecoration( // REMOVED CONST HERE
                labelText: 'Amount (PHP)', // Reverted to PHP for simulation mode
                hintText: 'e.g. 5000.00',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // REMOVED CONST HERE
                prefixIcon: const Icon(Icons.currency_ruble), // Using the generic icon
              ),
            ),
            const SizedBox(height: 30),
            if (_isProcessing) ...[
              Text(_statusText, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.lpuRed)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: _progress, color: AppTheme.lpuRed, backgroundColor: Colors.red.shade50),
            ] else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _startPaymentProcess,
                  icon: const Icon(Icons.send),
                  label: const Text('PAY & GET CONFIRMATION', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lpuRed, // Changed back to LPU red for simulation
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            if (!_isProcessing)
              TextButton(
                  onPressed: _reset,
                  child: const Text('Cancel Transaction', style: TextStyle(color: AppTheme.textMuted))
              )
          ],
        ),
      ),
    );
  }

  // STEP 4: Completed Result
  Widget _buildTicketResult() {
    return Center(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
                color: AppTheme.lpuGold,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]
            ),
            child: Column(
              children: [
                const Icon(Icons.confirmation_number_outlined, size: 50, color: AppTheme.lpuDark),
                const SizedBox(height: 16),
                const Text("YOUR CONFIRMED QUEUE NUMBER", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lpuDark, letterSpacing: 1, fontSize: 14)),
                const SizedBox(height: 10),
                Text(_reservedTicketNumber ?? "---", style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: AppTheme.lpuDark)),
                const SizedBox(height: 24),
                const Text("Payment is confirmed. This hash serves as immutable proof of payment.", textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (_txHash != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), borderRadius: BorderRadius.circular(8)),
                    child: SelectableText("Tx Hash: ${_txHash!}", style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppTheme.lpuDark), textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          TextButton(
              onPressed: _reset,
              child: const Text("Start New Transaction", style: TextStyle(color: AppTheme.textMuted))
          )
        ],
      ),
    );
  }

  // --- MONITOR WIDGET (Remains the same) ---
  Widget _buildQueueMonitor() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        child: StreamBuilder<int>(
          stream: FirestoreService().getCurrentServingStream(),
          initialData: 100, // Default start number
          builder: (context, snapshot) {
            final serving = snapshot.data ?? 100;
            return Column(
              children: [
                const Text('NOW SERVING', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                const SizedBox(height: 10),
                Text(
                  'A-$serving',
                  style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: AppTheme.textMain, height: 1.0),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    const Text('Live Sync', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Helper widget for status rows in the waiting area
class _QueueDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _QueueDetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.lpuRed),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 15, color: AppTheme.textMain)),
          ),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.lpuDark)),
        ],
      ),
    );
  }
}