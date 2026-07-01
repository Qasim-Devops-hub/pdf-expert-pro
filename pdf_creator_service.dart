import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PdfCreatorService {

  // Scans and returns list of image paths
  static Future<List<String>> scanImages(BuildContext context) async {
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(
        documentFormats: {DocumentFormat.jpeg},
        mode: ScannerMode.full,
        isGalleryImport: true,
      ),
    );
    try {
      final result = await scanner.scanDocument();
      return result.images ?? [];
    } catch (e) {
      return [];
    } finally {
      scanner.close();
    }
  }

  // Picks multiple images from gallery
  static Future<List<String>> pickGalleryImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.image,
    );
    if (result != null) return result.paths.whereType<String>().toList();
    return [];
  }

  // Converts selected list to PDF
  static Future<void> convertToPdf(BuildContext context, List<String> imagePaths, VoidCallback onReset) async {
    try {
      final PdfDocument document = PdfDocument();
      document.pageSettings.margins.all = 0;

      for (var path in imagePaths) {
        final File imageFile = File(path);
        final List<int> imageBytes = await imageFile.readAsBytes();
        final PdfBitmap image = PdfBitmap(imageBytes);

        PdfSection section = document.sections!.add();
        section.pageSettings.size = Size(image.width.toDouble(), image.height.toDouble());
        section.pageSettings.margins.all = 0;

        section.pages.add().graphics.drawImage(
            image,
            Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble())
        );
      }

      final directory = await getApplicationDocumentsDirectory();
      final String tempPath = "${directory.path}/Doc_${DateTime.now().millisecondsSinceEpoch}.pdf";
      await File(tempPath).writeAsBytes(await document.save());
      document.dispose();

      _showActionDialog(context, tempPath, onReset);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error creating PDF")));
    }
  }

  static void _showActionDialog(BuildContext context, String filePath, VoidCallback onReset) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("PDF Ready!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Share.shareXFiles([XFile(filePath)]).then((_) => onReset());
            },
            child: const Text("SHARE", style: TextStyle(color: Color(0xFF00897B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _saveFinal(context, filePath, onReset);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00897B)),
            child: const Text("SAVE TO DEVICE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static Future<void> _saveFinal(BuildContext context, String sourcePath, VoidCallback onReset) async {
    const String downloadsPath = '/storage/emulated/0/Download';
    final String fileName = sourcePath.split('/').last;
    final String newPath = "$downloadsPath/$fileName";
    await File(sourcePath).copy(newPath);

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("File Saved Successfully!"),
          content: Text("Name: $fileName\nLocation: Downloads Folder"),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
        ),
      ).then((_) => onReset());
    }
  }
}