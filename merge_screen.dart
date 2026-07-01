import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'pdf_merger_service.dart';
import 'theme_controller.dart';

class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key});

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen> {
  List<PlatformFile> _selectedFiles = [];
  bool _isProcessing = false;

  void _resetUI() {
    setState(() {
      _selectedFiles.clear();
      _isProcessing = false;
    });
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() => _selectedFiles.addAll(result.files));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final Color primary = themeController.primaryColor;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primary,
            centerTitle: true,
            title: const Text("Merge Studio", style: TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              if (_selectedFiles.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                  onPressed: _resetUI,
                ),
            ],
          ),
          body: Column(
            children: [
              // --- TOP ACTION BAR (Matches Create Studio) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child: InkWell(
                  onTap: _pickFiles,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primary.withOpacity(0.15)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.add_circle_outline_rounded, color: primary, size: 32),
                        const SizedBox(height: 8),
                        Text("SELECT PDF FILES",
                            style: TextStyle(color: primary, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                        const Text("Choose 2 or more files to combine",
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),

              // --- FILE LIST AREA ---
              Expanded(
                child: _selectedFiles.isEmpty
                    ? _buildEmptyState()
                    : _buildReorderableList(),
              ),

              // --- PROFESSIONAL FOOTER ---
              _buildProfessionalFooter(),
            ],
          ),
          bottomNavigationBar: _selectedFiles.length >= 2 ? _buildBottomAction(primary) : null,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.copy_all_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No files selected for merging",
              style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildReorderableList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      itemCount: _selectedFiles.length,
      onReorder: (oldIdx, newIdx) {
        setState(() {
          if (newIdx > oldIdx) newIdx -= 1;
          final item = _selectedFiles.removeAt(oldIdx);
          _selectedFiles.insert(newIdx, item);
        });
      },
      itemBuilder: (context, index) {
        return Container(
          key: ValueKey(_selectedFiles[index].path! + index.toString()),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
            border: Border.all(color: Colors.black.withOpacity(0.03)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.drag_indicator, color: Colors.grey),
            title: Text(_selectedFiles[index].name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text("${(_selectedFiles[index].size / 1024).toStringAsFixed(1)} KB",
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
              onPressed: () => setState(() => _selectedFiles.removeAt(index)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomAction(Color primary) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            setState(() => _isProcessing = true);
            final paths = _selectedFiles.map((e) => e.path!).toList();
            PdfMergerService.mergeSpecificFiles(context, paths, onReset: _resetUI);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: _isProcessing
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text("COMBINE DOCUMENTS",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.1)),
        ),
      ),
    );
  }

  Widget _buildProfessionalFooter() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Text("LOCAL MERGE • SECURE • OFFLINE ",
          style: TextStyle(color: Colors.grey, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
    );
  }
}