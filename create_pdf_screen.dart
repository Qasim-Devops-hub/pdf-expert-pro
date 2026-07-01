import 'dart:io';
import 'package:flutter/material.dart';
import 'pdf_creator_service.dart';
import 'theme_controller.dart';

class CreatePdfScreen extends StatefulWidget {
  const CreatePdfScreen({super.key});

  @override
  State<CreatePdfScreen> createState() => _CreatePdfScreenState();
}

class _CreatePdfScreenState extends State<CreatePdfScreen> {
  List<String> _imagePaths = [];
  bool _isProcessing = false;

  void _resetUI() {
    setState(() {
      _imagePaths.clear();
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final Color primary = themeController.primaryColor;
        final Color accent = themeController.accentColor;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primary,
            centerTitle: true,
            title: const Text("Create Studio", style: TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              if (_imagePaths.isNotEmpty)
                TextButton(
                  onPressed: _resetUI,
                  child: const Text("Clear", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          body: Column(
            children: [
              // --- TOP ACTION BAR (Clean & Aesthetic) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildHeaderTool(
                          "Scan Doc",
                          Icons.document_scanner,
                          primary,
                              () async {
                            final images = await PdfCreatorService.scanImages(context);
                            if (images.isNotEmpty) setState(() => _imagePaths.addAll(images));
                          }
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildHeaderTool(
                          "Import Gallery",
                          Icons.photo_library_outlined,
                          accent,
                              () async {
                            final images = await PdfCreatorService.pickGalleryImages();
                            if (images.isNotEmpty) setState(() => _imagePaths.addAll(images));
                          }
                      ),
                    ),
                  ],
                ),
              ),

              // --- PREVIEW / REORDER LIST ---
              Expanded(
                child: _imagePaths.isEmpty
                    ? _buildEmptyContent()
                    : _buildReorderableList(primary),
              ),

              // --- FOOTER ---
              _buildProfessionalFooter(),
            ],
          ),
          bottomNavigationBar: _imagePaths.isNotEmpty ? _buildActionBottomBar(primary) : null,
        );
      },
    );
  }

  Widget _buildHeaderTool(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.filter_none_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No pages added yet", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildReorderableList(Color primary) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      itemCount: _imagePaths.length,
      onReorder: (oldIdx, newIdx) {
        setState(() {
          if (newIdx > oldIdx) newIdx -= 1;
          final item = _imagePaths.removeAt(oldIdx);
          _imagePaths.insert(newIdx, item);
        });
      },
      itemBuilder: (context, index) {
        return Container(
          key: ValueKey(_imagePaths[index]),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(_imagePaths[index]), width: 50, height: 70, fit: BoxFit.cover),
            ),
            title: Text("Page ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text("Hold & drag to reorder"),
            trailing: IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
              onPressed: () => setState(() => _imagePaths.removeAt(index)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionBottomBar(Color primary) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() => _isProcessing = true);
                  PdfCreatorService.convertToPdf(context, _imagePaths, _resetUI);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("GENERATE PDF", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalFooter() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Text("100% SECURE • NO DATA LEAVES DEVICE",
          style: TextStyle(color: Colors.grey, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
    );
  }
}