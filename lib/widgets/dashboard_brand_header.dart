import 'package:flutter/material.dart';

class DashboardBrandHeader extends StatelessWidget {
  final String brandName;
  final String pageTitle;
  final VoidCallback? onLogout;

  const DashboardBrandHeader({
    super.key,
    required this.brandName,
    required this.pageTitle,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand + page title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ BRAND (lebih wah)
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  ).createShader(bounds),
                  child: Text(
                    brandName,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white, // wajib untuk ShaderMask
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // ✅ PAGE TITLE (seragam dengan halaman lain)
                Text(
                  pageTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),

          // Logout icon
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}
