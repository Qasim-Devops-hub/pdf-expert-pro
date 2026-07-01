import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add to pubspec.yaml for date formatting
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<File> _pdfFiles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    // We check the public Downloads folder where we saved the files
    const String downloadsPath = '/storage/emulated/0/Download';
    final directory = Directory(downloadsPath);

    if (await directory.exists()) {
      final files = directory.listSync()
          .where((item) => item.path.endsWith('.pdf'))
          .map((item) => File(item.path))
          .toList();

      // Sort by newest first
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

      setState(() {
        _pdfFiles = files;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1A237E),
        title: const Text("My Archive",
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        actions: [
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pdfFiles.isEmpty
          ? _buildEmptyState()
          : _buildFileGrid(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_outlined, size: 80, color: Colors.indigo.withOpacity(0.1)),
            const SizedBox(height: 16),
            const Text("No documents yet",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            const SizedBox(height: 8),
            const Text("Your created and merged PDFs will appear here.",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildFileGrid() {
    return RefreshIndicator(
      onRefresh: _loadFiles,
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75, // Taller cards for document look
        ),
        itemCount: _pdfFiles.length,
        itemBuilder: (context, index) {
          final file = _pdfFiles[index];
          final fileName = file.path.split('/').last;
          final date = DateFormat('MMM dd, yyyy').format(file.lastModifiedSync());
          final size = (file.lengthSync() / 1024 / 1024).toStringAsFixed(2);

          return _buildFileCard(file, fileName, date, size);
        },
      ),
    );
  }

  Widget _buildFileCard(File file, String name, String date, String size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Upper Section: Preview Area
          Expanded(
            child: InkWell(
              onTap: () => OpenFile.open(file.path),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Center(
                  child: Icon(Icons.picture_as_pdf_rounded, size: 48, color: Colors.indigo.withOpacity(0.3)),
                ),
              ),
            ),
          ),
          // Lower Section: Info Area
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("$date • ${size}MB", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    _buildPopupMenu(file),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopupMenu(File file) {
    return SizedBox(
      height: 20,
      width: 20,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.more_vert, size: 18, color: Colors.grey),
        onSelected: (value) async {
          if (value == 'share') {
            Share.shareXFiles([XFile(file.path)]);
          } else if (value == 'delete') {
            await file.delete();
            _loadFiles();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'share', child: ListTile(leading: Icon(Icons.share, size: 20), title: Text("Share"))),
          const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete, color: Colors.red, size: 20), title: Text("Delete", style: TextStyle(color: Colors.red)))),
        ],
      ),
    );
  }
}

Widget _buildProfessionalFooter() {
  return const Padding(
    padding: EdgeInsets.only(bottom: 24),
    child: Column(
      children: [
        Divider(indent: 80, endIndent: 80, thickness: 0.5),
        SizedBox(height: 12),
        Text("PRIVATE • SECURE • OFFLINE",
            style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}