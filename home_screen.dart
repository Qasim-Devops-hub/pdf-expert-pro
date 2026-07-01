import 'package:flutter/material.dart';
import 'merge_screen.dart';
import 'create_pdf_screen.dart';
import 'history_screen.dart';
import 'theme_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final Color primary = themeController.primaryColor;
        final Color accent = themeController.accentColor;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F7FA),
          body: Column(
            children: [
              // --- PREMIUM HEADER WITH THEME TOGGLE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: const BorderRadius.only(bottomRight: Radius.circular(40)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("PDF EXPERT",
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        // Theme Toggle Switch
                        Row(
                          children: [
                            const Icon(Icons.palette_outlined, color: Colors.white, size: 16),
                            Switch(
                              value: themeController.primaryColor == const Color(0xFF00695C),
                              onChanged: (val) => themeController.toggleTheme(val),
                              activeColor: Colors.tealAccent,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Text("Document Studio",
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text("Secure, Offline, Professional",
                        style: TextStyle(color: Colors.white.withOpacity(0.6))),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _buildHeroCard(
                      context,
                      title: "Create & Scan",
                      desc: "Convert images or scan documents",
                      icon: Icons.document_scanner_outlined,
                      color: accent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePdfScreen())),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSquareCard(
                            context,
                            title: "Merge PDF",
                            icon: Icons.call_merge_rounded,
                            color: const Color(0xFF5C6BC0),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MergeScreen())),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildSquareCard(
                            context,
                            title: "Archive",
                            icon: Icons.folder_open_rounded,
                            color: Colors.orangeAccent,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // --- PROFESSIONAL FOOTER ---
              _buildProfessionalFooter(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroCard(BuildContext context, {required String title, required String desc, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
                  Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSquareCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
          ],
        ),
      ),
    );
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
}