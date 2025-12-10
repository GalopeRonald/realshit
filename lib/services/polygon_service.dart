import 'package:flutter/services.dart'; // for rootBundle
import 'package:http/http.dart'; // for Client
import 'package:web3dart/web3dart.dart'; // for all Web3 types
import 'dart:async';

// Define Chain ID as a standard integer constant to resolve casting conflicts
const int GANACHE_CHAIN_ID = 1337;

class PolygonService {
  // --- CONFIGURATION ---
  // CRITICAL FIX: Using 10.0.2.2 to reach the host machine (Ganache) from the Android Emulator
  static const String rpcUrl = "http://10.0.2.2:7545";

  // 1. CRITICAL: INJECTED FRESH CONTRACT ADDRESS (From latest successful deployment)
  static const String contractAddress = "0x626f9c8202e6106047AD127d76481bf761116761";

  // 2. INJECTED: Private Key of Ganache Account 0 (Used for signing)
  static const String privateKey = "0xb04d7a0520d463bce4013c0860d830390bb02d523d58392fecbc90ac525dd31d";

  late Web3Client _client;
  late EthPrivateKey _credentials;
  late DeployedContract _contract;
  late ContractFunction _payFunction;
  bool _initialized = false;

  PolygonService() {
    _init();
  }

  Future<void> _init() async {
    if (_initialized) return;

    try {
      _client = Web3Client(rpcUrl, Client());

      // CRITICAL CONNECTIVITY CHECK
      await _client.getClientVersion();
      print("Ganache connection established successfully.");

      String key = privateKey.startsWith('0x') ? privateKey : '0x$privateKey';
      _credentials = EthPrivateKey.fromHex(key);

      // Load the ABI file (requires assets/abi.json and pubspec.yaml setup)
      String abi = await rootBundle.loadString('assets/abi.json');

      _contract = DeployedContract(
        ContractAbi.fromJson(abi, 'TuitionPayment'),
        EthereumAddress.fromHex(contractAddress),
      );

      _payFunction = _contract.function('payTuition');
      _initialized = true;

    } catch (e) {
      print("CRITICAL GANACHE INIT ERROR: $e");
      // If ABI or key loading fails, the service is broken.
      _initialized = true;
      // Changed exception message to guide firewall/network diagnosis
      throw Exception("Connection Failed. Check Ganache/Emulator settings.");
    }
  }

  Stream<TransactionStatus> payTuition(String studentId, double amountInMatic) async* {
    yield TransactionStatus(step: 'Connecting to Local Ganache Node...', progress: 0.1);

    if (!_initialized) {
      yield TransactionStatus(
        step: 'Error: Service Not Initialized.',
        progress: 0.0,
        isComplete: false,
      );
      return;
    }

    try {
      // 1. Convert amount to Wei
      double actualAmountToSend = amountInMatic > 0 ? amountInMatic : 0.01;
      final amountWei = EtherAmount.fromUnitAndValue(EtherUnit.ether, actualAmountToSend);

      yield TransactionStatus(step: 'Preparing Transaction...', progress: 0.3);

      final transaction = Transaction.callContract(
        contract: _contract,
        function: _payFunction,
        parameters: [studentId],
        value: amountWei,
      );

      yield TransactionStatus(step: 'Signing with Local Key...', progress: 0.5);

      // 2. Send Transaction
      final txHashFinal = await _client.sendTransaction(
        _credentials,
        transaction,
        chainId: GANACHE_CHAIN_ID,
      );

      yield TransactionStatus(step: 'Transaction Sent to Ganache...', progress: 0.8);
      print("Tx Hash: $txHashFinal");

      // Ganache confirms transactions instantly, so waiting for receipt is fast
      TransactionReceipt? receipt = await _client.getTransactionReceipt(txHashFinal);
      int retries = 0;
      while (receipt == null && retries < 5) {
        receipt = await _client.getTransactionReceipt(txHashFinal);
        await Future.delayed(const Duration(milliseconds: 500));
        retries++;
      }


      if (receipt != null && receipt.status == true) {
        yield TransactionStatus(
          step: 'Transaction Confirmed Instantly by Ganache!',
          progress: 1.0,
          isComplete: true,
          txHash: txHashFinal,
        );
      } else {
        // This is the final check: Contract failed execution.
        throw Exception("Transaction Reverted (Check Ganache logs for details)");
      }

    } catch (e) {
      print("FATAL GANACHE SEND ERROR: $e");

      yield TransactionStatus(
        step: 'Error: Local Execution Failure. Reason: ${e.toString()}',
        progress: 0.0,
        isComplete: false,
      );
    }
  }
}

class TransactionStatus {
  final String step;
  final double progress;
  final bool isComplete;
  final String? txHash;

  TransactionStatus({required this.step, required this.progress, this.isComplete = false, this.txHash});
}