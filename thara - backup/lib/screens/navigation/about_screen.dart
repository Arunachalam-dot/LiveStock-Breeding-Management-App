import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
<<<<<<< HEAD
import '../auth/terms_and_conditions_screen.dart';
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

/// About screen showing app information
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // App version info - update these when releasing new versions
  static const String _appVersion = '1.0.0';
  static const String _buildNumber = '1';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'About',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Image.asset(
<<<<<<< HEAD
                'lib/images/new-logo.png',
=======
                'lib/images/logo.png',
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),

            // App Name
            Text(
<<<<<<< HEAD
              'TharaGenix',
=======
              'Thara',
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),

            // Tagline
            Text(
<<<<<<< HEAD
              'Livestock Breeding Management',
=======
              'Livestock Management System',
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),

            // Version Info
            Text(
              'Version $_appVersion (Build $_buildNumber)',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),

            // About Section
            _buildSection(
<<<<<<< HEAD
              title: 'About TharaGenix',
              content:
                  'TharaGenix is a comprehensive livestock management application designed for veterinary doctors and AI technicians. '
=======
              title: 'About Thara',
              content:
                  'Thara is a comprehensive livestock management application designed for veterinary doctors and AI technicians. '
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  'It helps manage farmer records, animal health data, artificial insemination procedures, treatment records, '
                  'and inventory management - all in one unified platform.',
              icon: Icons.info_outline,
            ),

            const SizedBox(height: 24),

            // Features Section
            _buildSection(
              title: 'Key Features',
              icon: Icons.star_outline,
              child: Column(
                children: [
                  _buildFeatureItem('👨‍⚕️', 'Veterinary Doctor & AI Technician Profiles'),
                  _buildFeatureItem('👨‍🌾', 'Farmer & Animal Record Management'),
                  _buildFeatureItem('💉', 'AI Procedure Tracking & Timelines'),
                  _buildFeatureItem('🏥', 'Treatment Records & Medical History'),
                  _buildFeatureItem('📦', 'Inventory Management with Change Logs'),
                  _buildFeatureItem('📊', 'Analytics & Reporting Dashboard'),
                  _buildFeatureItem('🔔', 'Push Notifications & Reminders'),
                  _buildFeatureItem('🔒', 'Secure Authentication & Data Protection'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Purpose Section
            _buildSection(
              title: 'Our Mission',
              content:
                  'To empower veterinary professionals and AI technicians with modern digital tools that streamline livestock management, '
                  'improve record-keeping accuracy, and enhance animal welfare through better tracking and timely interventions.',
              icon: Icons.flag_outlined,
            ),

<<<<<<< HEAD
=======
            const SizedBox(height: 24),

            // Technology Section
            _buildSection(
              title: 'Built With',
              icon: Icons.code_outlined,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTechChip('Flutter'),
                  _buildTechChip('Node.js'),
                  _buildTechChip('MySQL'),
                  _buildTechChip('AWS S3'),
                  _buildTechChip('RESTful API'),
                ],
              ),
            ),

>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
            const SizedBox(height: 32),

            // Contact Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.contact_support_outlined,
                    size: 40,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Need Help?',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'For support, feedback, or inquiries:',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
<<<<<<< HEAD
                  _buildContactItem(Icons.email_outlined, 'mail@tharanutrition.com'),
                  const SizedBox(height: 8),
                  _buildContactItem(Icons.phone_outlined, '+91 86083 23222'),
                  const SizedBox(height: 8),
                  _buildContactItem(Icons.language_outlined, 'shop.tharanutrition.in'),
=======
                  _buildContactItem(Icons.email_outlined, 'tharanutrition@gmail.com'),
                  const SizedBox(height: 8),
                  _buildContactItem(Icons.phone_outlined, '+91 XXX XXX XXXX'),
                  const SizedBox(height: 8),
                  _buildContactItem(Icons.language_outlined, 'www.thara.app'),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Legal Links
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
<<<<<<< HEAD
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()));
=======
                    // Navigate to privacy policy
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  },
                  child: Text(
                    'Privacy Policy',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF42A5F5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 16,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                TextButton(
                  onPressed: () {
<<<<<<< HEAD
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()));
=======
                    // Navigate to terms of service
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  },
                  child: Text(
                    'Terms of Service',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF42A5F5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Copyright
            Text(
<<<<<<< HEAD
              '© ${DateTime.now().year} TharaGenix Livestock Breeding Management',
=======
              '© ${DateTime.now().year} Thara Livestock Management',
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'All Rights Reserved',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.grey.shade400,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    String? content,
    required IconData icon,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: const Color(0xFFC5A358)),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (content != null)
            Text(
              content,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          if (child != null) child,
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
=======
  Widget _buildTechChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF42A5F5).withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          color: const Color(0xFF1976D2),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
  Widget _buildContactItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
