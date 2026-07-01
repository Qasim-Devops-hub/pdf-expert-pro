import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PdfMergerService {

  static Future<void> mergeSpecificFiles(
      BuildContext context,
      List<String> paths,
      {required VoidCallback onReset} // Callback to clear the UI
      ) async {
    try {
      final PdfDocument finalDoc = PdfDocument();
      finalDoc.pageSettings.margins.all = 0;

      for (String path in paths) {
        final File file = File(path);
        if (await file.exists()) {
          final List<int> bytes = await file.readAsBytes();
          final PdfDocument inputDoc = PdfDocument(inputBytes: bytes);

          for (int i = 0; i < inputDoc.pages.count; i++) {
            final PdfSection section = finalDoc.sections!.add();
            section.pageSettings.size = inputDoc.pages[i].size;
            section.pageSettings.margins.all = 0;

            section.pages.add().graphics.drawPdfTemplate(
              inputDoc.pages[i].createTemplate(),
              const Offset(0, 0),
            );
          }
          inputDoc.dispose();
        }
      }

      final directory = await getApplicationDocumentsDirectory();
      final String fileName = "Merged_${DateTime.now().millisecondsSinceEpoch}.pdf";
      final String tempPath = "${directory.path}/$fileName";

      await File(tempPath).writeAsBytes(await finalDoc.save());
      finalDoc.dispose();

      // Show Initial Choice Dialog
      _showInitialActionDialog(context, tempPath, onReset);

    } catch (e) {
      _showError(context, "Merge failed.");
    }
  }

  static void _showInitialActionDialog(BuildContext context, String filePath, VoidCallback onReset) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("PDF Ready!", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Would you like to share this file or save it to your device?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Share.shareXFiles([XFile(filePath)]).then((_) => onReset());
            },
            child: const Text("SHARE"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _saveAndShowSuccess(context, filePath, onReset);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), foregroundColor: Colors.white),
            child: const Text("SAVE TO DEVICE"),
          ),
        ],
      ),
    );
  }

  static Future<void> _saveAndShowSuccess(BuildContext context, String sourcePath, VoidCallback onReset) async {
    try {
      const String downloadsPath = '/storage/emulated/0/Download';
      final String fileName = sourcePath.split('/').last;
      final String newPath = "$downloadsPath/$fileName";

      await File(sourcePath).copy(newPath);

      // --- SECOND SUCCESS DIALOG ---
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: true, // User can click anywhere to hide
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Column(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 50),
                SizedBox(height: 10),
                Text("Saved Successfully!", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("File Name:", style: TextStyle(fontWeight: FontWeight.bold)),
                Text(fileName, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 15),
                const Text("Location:", style: TextStyle(fontWeight: FontWeight.bold)),
                const Text("Internal Storage > Download", style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 5),
                Text(newPath, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
            actions: [
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ).then((_) {
          // When dialog is closed (via OK or tapping outside), clear the screen
          onReset();
        });
      }
    } catch (e) {
      _showError(context, "Could not save to Downloads. Check permissions.");
    }
  }

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.redAccent));
  }
}