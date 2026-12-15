import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/receipt_amount_parser.dart';

class ReceiptScanResult {
  const ReceiptScanResult({
    required this.sourcePath,
    this.amount,
    this.ocrText,
  });

  final String sourcePath;
  final double? amount;
  final String? ocrText;
}

/// Picks a receipt image and optionally OCR-extracts an amount (mobile only).
class ReceiptScanner {
  ReceiptScanner({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<ReceiptScanResult?> pickAndScan({
    required ImageSource source,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2000,
    );
    if (picked == null) return null;

    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return ReceiptScanResult(sourcePath: picked.path);
    }

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(picked.path);
      final recognized = await recognizer.processImage(input);
      final text = recognized.text;
      final amount = parseReceiptAmount(text);
      return ReceiptScanResult(
        sourcePath: picked.path,
        amount: amount,
        ocrText: text,
      );
    } finally {
      await recognizer.close();
    }
  }
}
