import 'dart:async';
import 'dart:math';

/// A service to make the "Fake" blockchain interactions feel authentic.
class BlockchainSimulationService {
  static final BlockchainSimulationService _instance = BlockchainSimulationService._internal();
  factory BlockchainSimulationService() => _instance;
  BlockchainSimulationService._internal();

  final Random _random = Random();

  // Static hash for guaranteed proof of payment during demo
  static const String STATIC_TX_HASH = '0x41f8e9d1494b7e402d4f46a4208a833843fa0a7e471045db0a4dccd55e6079b';

  Future<String> connectWallet() async {
    await Future.delayed(Duration(milliseconds: 1000 + _random.nextInt(1000)));
    return _generateRandomAddress();
  }

  Stream<TransactionStatus> payTuitionAndMintTicket(double amount) async* {
    yield TransactionStatus(step: 'Preparing Transaction...', progress: 0.1);
    await Future.delayed(const Duration(milliseconds: 800));

    yield TransactionStatus(step: 'Estimating Gas Fees...', progress: 0.3);
    await Future.delayed(const Duration(milliseconds: 800));

    yield TransactionStatus(step: 'Waiting for Signature...', progress: 0.5);
    await Future.delayed(const Duration(milliseconds: 1500));

    yield TransactionStatus(step: 'Broadcasting to Network...', progress: 0.7);
    await Future.delayed(const Duration(milliseconds: 2000));

    yield TransactionStatus(step: 'Waiting for Block Confirmation...', progress: 0.9);
    await Future.delayed(const Duration(milliseconds: 2000));

    yield TransactionStatus(
      step: 'Transaction Confirmed!',
      progress: 1.0,
      txHash: STATIC_TX_HASH, // <-- Using the static, real hash!
      isComplete: true,
    );
  }

  String _generateRandomAddress() {
    const chars = '0123456789ABCDEF';
    String address = '0x';
    for (int i = 0; i < 40; i++) address += chars[_random.nextInt(chars.length)];
    return address;
  }

  String _generateRandomHash() {
    const chars = '0123456789abcdef';
    String hash = '0x';
    for (int i = 0; i < 64; i++) hash += chars[_random.nextInt(chars.length)];
    return hash;
  }
}

class TransactionStatus {
  final String step;
  final double progress;
  final bool isComplete;
  final String? txHash;

  TransactionStatus({required this.step, required this.progress, this.isComplete = false, this.txHash});
}