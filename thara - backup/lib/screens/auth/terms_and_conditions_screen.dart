import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Terms and Conditions',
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLastUpdated(),
            const SizedBox(height: 24),
            _buildSectionTitle('1. INTRODUCTION AND ACCEPTANCE'),
            _buildParagraph(
              'Welcome to Thara Livestock Breeding Management Application. These Terms and Conditions govern '
              'your access to and use of our mobile application and services.\n\n'
              'By registering for, accessing, or using the App, you acknowledge that you have read, understood, and '
              'agree to be bound by these Terms. If you do not agree to these Terms, you must not access or use the App.',
            ),

            _buildSectionTitle('2. DEFINITIONS'),
            _buildBulletList([
              '"User" refers to any individual who registers and uses the App, including Veterinary Doctors and AI Technicians.',
              '"Veterinary Doctor" refers to a licensed veterinary practitioner registered with the Veterinary Council of India (VCI) or equivalent regulatory body.',
              '"AI Technician" refers to an Artificial Insemination Technician certified to perform livestock insemination services.',
              '"Admin" refers to authorized personnel who manage, approve, and oversee user accounts and app functionality.',
              '"Farmer Data" refers to information about livestock owners, including contact details and property information.',
              '"Animal Data" refers to information about livestock, including species, breed, health records, and identification details.',
              '"AI Records" refers to Artificial Insemination records, including dates, procedures, and outcomes.',
              '"Treatment Records" refers to veterinary treatment history and medical interventions.',
              '"Services" refers to all features, functionalities, and content provided through the App.',
            ]),

            _buildSectionTitle('3. ELIGIBILITY AND USER REGISTRATION'),
            _buildSubSectionTitle('3.1 Eligibility Requirements'),
            _buildParagraph('To use the App, you must:'),
            _buildBulletList([
              'Be at least 18 years of age',
              'Possess valid professional credentials:\n  - Veterinary Doctors: Valid VCI registration number or equivalent veterinary license\n  - AI Technicians: Valid certification number for artificial insemination services',
              'Provide accurate, current, and complete registration information',
              'Have legal authority to enter into these Terms',
            ]),
            _buildSubSectionTitle('3.2 Registration Process'),
            _buildBoldText('Step 1: Account Creation'),
            _buildBulletList([
              'Provide your mobile number (with country code)',
              'Submit required professional information:\n  - Full name\n  - Email address\n  - Professional role (Veterinary Doctor or AI Technician)\n  - Registration/Certificate number\n  - Qualification details\n  - Employment information\n  - Upload of professional certificates',
            ]),
            _buildBoldText('Step 2: OTP Verification'),
            _buildBulletList([
              'A One-Time Password (OTP) will be sent to your registered mobile number',
              'Enter the OTP within the specified time limit (typically 10 minutes)',
              'OTP verification confirms your mobile number ownership',
            ]),
            _buildBoldText('Step 3: Profile Submission'),
            _buildBulletList([
              'Complete your professional profile with accurate information',
              'Upload required documentation (degree certificates, registration proofs)',
              'Submit profile for admin review',
            ]),
            _buildBoldText('Step 4: Admin Approval'),
            _buildBulletList([
              'Your profile will be reviewed by our admin team',
              'Approval typically takes 24-48 hours',
              'You will be notified via SMS/push notification once approved or if additional information is required',
            ]),
            _buildSubSectionTitle('3.3 Account Security'),
            _buildParagraph('You are responsible for:'),
            _buildBulletList([
              'Maintaining the confidentiality of your account credentials',
              'All activities that occur under your account',
              'Notifying us immediately of any unauthorized access or security breaches',
              'Ensuring your mobile number remains active and accessible',
            ]),

            _buildSectionTitle('4. OTP VERIFICATION AND AUTHENTICATION'),
            _buildSubSectionTitle('4.1 OTP System'),
            _buildBulletList([
              'OTPs are sent via SMS to your registered mobile number',
              'Each OTP is valid for a limited time (typically 10 minutes)',
              'OTPs are single-use and cannot be reused',
              'You may request a new OTP after the specified cooldown period',
            ]),
            _buildSubSectionTitle('4.2 Security Responsibilities'),
            _buildBulletList([
              'You must not share OTPs with any third party',
              'We will never ask for your OTP via phone, email, or any other communication channel',
              'Failed verification attempts may result in temporary account suspension',
            ]),
            _buildSubSectionTitle('4.3 Session Management'),
            _buildBulletList([
              'Upon successful authentication, a session token is generated',
              'Sessions expire after a period of inactivity or when you log out',
              'Multiple concurrent sessions may be restricted for security purposes',
            ]),

            _buildSectionTitle('5. USER ROLES AND RESPONSIBILITIES'),
            _buildSubSectionTitle('5.1 Veterinary Doctor Role'),
            _buildBoldText('Permitted Activities:'),
            _buildBulletList([
              'Manage farmer and animal records',
              'Record and track AI (Artificial Insemination) procedures',
              'Create and maintain treatment records',
              'Update animal health status and medical histories',
              'Access diagnostic and calving/lambing/kidding timelines',
              'Generate reports and analytics',
            ]),
            _buildBoldText('Professional Responsibilities:'),
            _buildBulletList([
              'Maintain valid VCI registration or equivalent license',
              'Provide accurate medical information and diagnoses',
              'Follow veterinary ethics and professional standards',
              'Ensure confidentiality of farmer and animal data',
              'Report any adverse events or complications',
            ]),
            _buildSubSectionTitle('5.2 AI Technician Role'),
            _buildBoldText('Permitted Activities:'),
            _buildBulletList([
              'Manage farmer and animal records',
              'Record and track AI (Artificial Insemination) procedures',
              'Update insemination status and outcomes',
              'Access AI-related timelines and schedules',
              'Generate AI service reports',
            ]),
            _buildBoldText('Limitations:'),
            _buildBulletList([
              'Cannot access treatment records or prescribe medications',
              'Cannot modify diagnosis or medical treatment data',
              'Services limited to artificial insemination activities',
            ]),
            _buildBoldText('Professional Responsibilities:'),
            _buildBulletList([
              'Maintain valid AI certification',
              'Follow best practices for artificial insemination',
              'Accurately record procedure details and outcomes',
              'Report complications or unsuccessful procedures',
              'Ensure animal welfare during procedures',
            ]),
            _buildSubSectionTitle('5.3 Common Responsibilities for All Users'),
            _buildBulletList([
              'Provide accurate and truthful information',
              'Respect farmer privacy and data confidentiality',
              'Use the App solely for professional purposes',
              'Comply with all applicable laws and regulations',
              'Report any technical issues or data discrepancies',
              'Maintain professional conduct in all interactions',
            ]),

            _buildSectionTitle('6. PROFILE APPROVAL AND VERIFICATION'),
            _buildSubSectionTitle('6.1 Admin Review Process'),
            _buildBulletList([
              'All new user registrations require admin approval',
              'Admin team verifies professional credentials, including:\n  - Registration/certificate numbers\n  - Educational qualifications\n  - Uploaded documentation authenticity\n  - Employment details',
            ]),
            _buildSubSectionTitle('6.2 Approval Status'),
            _buildBoldText('Under Review:'),
            _buildBulletList([
              'Your profile is being verified by the admin team',
              'You cannot access full app features during this period',
              'You will see a status screen indicating review progress',
            ]),
            _buildBoldText('Approved:'),
            _buildBulletList([
              'You gain full access to all features based on your role',
              'You can begin managing farmer and animal data',
              'Your professional credentials are verified',
            ]),
            _buildBoldText('Rejected/Additional Information Required:'),
            _buildBulletList([
              'You will be notified of the reason for rejection',
              'You may be asked to provide additional documentation',
              'You can resubmit your profile after corrections',
            ]),
            _buildSubSectionTitle('6.3 Profile Updates'),
            _buildBulletList([
              'Approved users can update certain profile information',
              'Changes to professional credentials require re-verification',
              'Updates to registration numbers must be accompanied by supporting documents',
            ]),

            _buildSectionTitle('7. SERVICES PROVIDED'),
            _buildSubSectionTitle('7.1 Farmer Management'),
            _buildBulletList([
              'Create, view, update, and delete farmer profiles',
              'Store farmer contact information and addresses',
              'Upload farmer photographs',
              'Search and filter farmer records',
            ]),
            _buildSubSectionTitle('7.2 Animal Management'),
            _buildBulletList([
              'Register animals with species, breed, and identification details',
              'Upload animal photographs',
              'Track milk yield and productivity',
              'Maintain animal health records',
              'Assign animals to farmers',
            ]),
            _buildSubSectionTitle('7.3 AI Record Management'),
            _buildBulletList([
              'Record artificial insemination procedures',
              'Track insemination dates and technician details',
              'Monitor oestrus cycles and calving/lambing/kidding periods',
              'Update AI status (Inseminated, Success, Failed, Pregnant)',
              'View AI timelines and expected birth dates',
            ]),
            _buildSubSectionTitle('7.4 Treatment Record Management (Veterinary Doctors Only)'),
            _buildBulletList([
              'Record medical treatments and prescriptions',
              'Track vaccination schedules',
              'Maintain diagnosis and treatment history',
              'Document follow-up appointments',
            ]),
            _buildSubSectionTitle('7.5 Notifications'),
            _buildBulletList([
              'Push notifications for important events',
              'Reminders for upcoming procedures or appointments',
              'Status update notifications',
              'Admin messages and announcements',
            ]),
            _buildSubSectionTitle('7.6 Data Analytics'),
            _buildBulletList([
              'View statistics on farmers, animals, and procedures',
              'Generate reports on AI success rates',
              'Track revenue and service fees',
              'Monitor species distribution',
            ]),

            _buildSectionTitle('8. DATA COLLECTION AND PRIVACY'),
            _buildSubSectionTitle('8.1 Data We Collect'),
            _buildBoldText('User Data:'),
            _buildBulletList([
              'Name, email, mobile number',
              'Professional credentials (registration/certificate numbers)',
              'Qualification and employment details',
              'Profile photographs',
              'Device information and location (when permitted)',
            ]),
            _buildBoldText('Farmer Data:'),
            _buildBulletList([
              'Name, contact information, address',
              'Profile photographs',
            ]),
            _buildBoldText('Animal Data:'),
            _buildBulletList([
              'Species, breed, identification numbers',
              'Photographs',
              'Health records, milk yield, reproductive history',
            ]),
            _buildBoldText('Procedure Data:'),
            _buildBulletList([
              'AI records (dates, technicians, materials used, outcomes)',
              'Treatment records (diagnoses, medications, procedures)',
              'Service fees and payment information',
            ]),
            _buildSubSectionTitle('8.2 Data Usage'),
            _buildParagraph('We use collected data to:'),
            _buildBulletList([
              'Provide and improve our Services',
              'Verify user credentials and maintain security',
              'Facilitate record-keeping and data management',
              'Generate analytics and reports',
              'Send notifications and updates',
              'Comply with legal and regulatory requirements',
            ]),
            _buildSubSectionTitle('8.3 Data Sharing'),
            _buildParagraph('We do not sell or rent your personal data. We may share data:'),
            _buildBulletList([
              'With farmers (their own data and animal records)',
              'With other authorized veterinarians/technicians serving the same farmer (with consent)',
              'With regulatory authorities when legally required',
              'With service providers who assist in app operations (under strict confidentiality agreements)',
            ]),
            _buildSubSectionTitle('8.4 Data Security'),
            _buildParagraph('We implement industry-standard security measures:'),
            _buildBulletList([
              'Encrypted data transmission (HTTPS/TLS)',
              'Secure authentication and session management',
              'Access controls and role-based permissions',
              'Regular security audits and updates',
              'Secure cloud storage with AWS S3',
            ]),
            _buildSubSectionTitle('8.5 Data Retention'),
            _buildBulletList([
              'Active user data is retained as long as your account is active',
              'Deleted accounts: personal data is anonymized within 90 days',
              'Legal requirements may necessitate longer retention periods',
              'Backup data is retained for disaster recovery purposes',
            ]),
            _buildSubSectionTitle('8.6 User Rights'),
            _buildParagraph('You have the right to:'),
            _buildBulletList([
              'Access your personal data',
              'Request data correction or deletion',
              'Withdraw consent for data processing',
              'Export your data in a portable format',
              'Lodge complaints with data protection authorities',
            ]),

            _buildSectionTitle('9. USER CONTENT AND DATA OWNERSHIP'),
            _buildSubSectionTitle('9.1 Your Content'),
            _buildBulletList([
              'You retain ownership of all data you input into the App (farmer data, animal data, records)',
              'You grant us a limited license to use, store, and display this content solely for providing Services',
              'You represent that you have the right to share all content you upload',
            ]),
            _buildSubSectionTitle('9.2 Farmer and Animal Data'),
            _buildBulletList([
              'Farmers retain ownership of their personal data and animal records',
              'You act as a data processor when managing farmer and animal data',
              'You must obtain farmer consent before recording their data',
              'Farmers may request access, correction, or deletion of their data',
            ]),
            _buildSubSectionTitle('9.3 Prohibited Content'),
            _buildParagraph('You must not upload or share:'),
            _buildBulletList([
              'False, misleading, or fraudulent information',
              'Content that violates intellectual property rights',
              'Malicious software or code',
              'Personal data of individuals without consent',
              'Content that violates laws or regulations',
            ]),

            _buildSectionTitle('10. IMAGE UPLOAD AND STORAGE'),
            _buildSubSectionTitle('10.1 Image Requirements'),
            _buildBulletList([
              'Supported formats: JPEG, PNG',
              'Maximum file size: 5MB per image',
              'Images must be relevant to the profile (user, farmer, or animal)',
            ]),
            _buildSubSectionTitle('10.2 Image Usage'),
            _buildBulletList([
              'Uploaded images are stored securely on AWS S3',
              'Images are used solely for identification and record-keeping purposes',
              'You must have the right to upload any images you submit',
              'Inappropriate or irrelevant images may be removed',
            ]),
            _buildSubSectionTitle('10.3 Image Retention'),
            _buildBulletList([
              'Images are retained as long as the associated profile is active',
              'Upon deletion, images are removed from active storage within 90 days',
            ]),

            _buildSectionTitle('11. FEES AND PAYMENTS'),
            _buildSubSectionTitle('11.1 Service Fees'),
            _buildBulletList([
              'The App is provided to verified professionals free of charge',
              'Service fees charged to farmers are recorded in the App for tracking purposes',
              'You are responsible for collecting fees directly from farmers',
            ]),
            _buildSubSectionTitle('11.2 Future Monetization'),
            _buildBulletList([
              'We reserve the right to introduce subscription fees or premium features',
              'You will be notified at least 30 days in advance of any pricing changes',
              'Continued use after notification constitutes acceptance of new pricing',
            ]),

            _buildSectionTitle('12. PROHIBITED ACTIVITIES'),
            _buildParagraph('You must not:'),
            _buildBulletList([
              'Provide false or misleading information during registration',
              'Share your account credentials with others',
              'Use the App for unlawful purposes',
              'Record fraudulent or fabricated data',
              'Impersonate another professional',
              'Attempt to gain unauthorized access to the App or other users\' accounts',
              'Introduce viruses, malware, or harmful code',
              'Scrape, harvest, or extract data from the App',
              'Use the App to spam, harass, or threaten farmers or other users',
              'Reverse engineer, decompile, or disassemble the App',
              'Violate any professional ethics or veterinary standards',
            ]),

            _buildSectionTitle('13. INTELLECTUAL PROPERTY'),
            _buildSubSectionTitle('13.1 Our Rights'),
            _buildBulletList([
              'The App, including its design, code, features, and content, is owned by us and protected by intellectual property laws',
              'Our trademarks, logos, and branding may not be used without written permission',
            ]),
            _buildSubSectionTitle('13.2 License to Use'),
            _buildBulletList([
              'We grant you a limited, non-exclusive, non-transferable license to use the App for professional purposes',
              'This license does not permit you to modify, distribute, or create derivative works',
            ]),

            _buildSectionTitle('14. LIABILITY AND DISCLAIMERS'),
            _buildSubSectionTitle('14.1 Professional Responsibility'),
            _buildBulletList([
              'You are solely responsible for the accuracy and quality of your professional services',
              'We do not provide veterinary or AI technical services; we only provide the software platform',
              'We are not liable for your professional decisions, diagnoses, or treatment outcomes',
            ]),
            _buildSubSectionTitle('14.2 App Availability'),
            _buildBulletList([
              'We strive for 99.9% uptime but do not guarantee uninterrupted access',
              'We may suspend the App for maintenance, updates, or security reasons',
              'We are not liable for data loss due to technical failures (regular backups recommended)',
            ]),
            _buildSubSectionTitle('14.3 Limitation of Liability'),
            _buildParagraph('TO THE MAXIMUM EXTENT PERMITTED BY LAW:'),
            _buildBulletList([
              'WE ARE NOT LIABLE FOR ANY INDIRECT, INCIDENTAL, CONSEQUENTIAL, OR PUNITIVE DAMAGES',
              'OUR TOTAL LIABILITY IS LIMITED TO THE AMOUNT YOU PAID US IN THE PAST 12 MONTHS (IF ANY)',
              'WE DO NOT WARRANT THAT THE APP IS ERROR-FREE OR MEETS YOUR SPECIFIC REQUIREMENTS',
            ]),
            _buildSubSectionTitle('14.4 Indemnification'),
            _buildParagraph('You agree to indemnify and hold us harmless from any claims, damages, or expenses arising from:'),
            _buildBulletList([
              'Your breach of these Terms',
              'Your professional services or malpractice',
              'Your violation of laws or regulations',
              'Your infringement of third-party rights',
            ]),

            _buildSectionTitle('15. TERMINATION'),
            _buildSubSectionTitle('15.1 Termination by You'),
            _buildBulletList([
              'You may delete your account at any time through the App settings',
              'Upon deletion, your personal data will be anonymized within 90 days',
              'Farmer and animal data may be retained if required by law or if shared with other professionals',
            ]),
            _buildSubSectionTitle('15.2 Termination by Us'),
            _buildParagraph('We may suspend or terminate your account if:'),
            _buildBulletList([
              'You breach these Terms',
              'You provide false or fraudulent information',
              'Your professional license or certification is revoked',
              'We receive complaints of professional misconduct',
              'You engage in prohibited activities',
              'Required by law or regulatory authorities',
            ]),
            _buildSubSectionTitle('15.3 Effect of Termination'),
            _buildBulletList([
              'You lose access to all app features and data',
              'We may retain certain data as required by law',
              'Sections of these Terms that should survive termination (e.g., liability, indemnification) remain in effect',
            ]),

            _buildSectionTitle('16. MODIFICATIONS TO TERMS'),
            _buildSubSectionTitle('16.1 Right to Modify'),
            _buildBulletList([
              'We may update these Terms at any time',
              'Changes will be effective upon posting in the App',
              'Material changes will be communicated via email or push notification at least 30 days in advance',
            ]),
            _buildSubSectionTitle('16.2 Acceptance of Changes'),
            _buildBulletList([
              'Continued use of the App after changes constitutes acceptance',
              'If you do not agree to changes, you must stop using the App and delete your account',
            ]),

            _buildSectionTitle('17. DISPUTE RESOLUTION'),
            _buildSubSectionTitle('17.1 Governing Law'),
            _buildParagraph(
              'These Terms are governed by the laws of India, without regard to conflict of law principles.',
            ),
            _buildSubSectionTitle('17.2 Arbitration'),
            _buildParagraph(
              'Any disputes arising from these Terms or your use of the App shall be resolved through binding '
              'arbitration in accordance with the Indian Arbitration and Conciliation Act, 1996.',
            ),
            _buildSubSectionTitle('17.3 Jurisdiction'),
            _buildParagraph(
              'If arbitration is not applicable, disputes shall be resolved in the courts of Tiruppur, Tamil Nadu, '
              'and you consent to exclusive jurisdiction.',
            ),
            _buildSubSectionTitle('17.4 Class Action Waiver'),
            _buildParagraph(
              'You agree to resolve disputes individually and waive the right to participate in class actions or '
              'representative proceedings.',
            ),

            _buildSectionTitle('18. MISCELLANEOUS'),
            _buildSubSectionTitle('18.1 Entire Agreement'),
            _buildParagraph(
              'These Terms constitute the entire agreement between you and us regarding the App and supersede all prior agreements.',
            ),
            _buildSubSectionTitle('18.2 Severability'),
            _buildParagraph(
              'If any provision is found to be unenforceable, the remaining provisions remain in full effect.',
            ),
            _buildSubSectionTitle('18.3 Waiver'),
            _buildParagraph(
              'Our failure to enforce any right or provision does not constitute a waiver of that right or provision.',
            ),
            _buildSubSectionTitle('18.4 Assignment'),
            _buildParagraph(
              'You may not assign or transfer your rights under these Terms. We may assign our rights without restriction.',
            ),
            _buildSubSectionTitle('18.5 Force Majeure'),
            _buildParagraph(
              'We are not liable for delays or failures due to events beyond our reasonable control (e.g., natural disasters, war, pandemics, government actions).',
            ),

            _buildSectionTitle('19. CONTACT INFORMATION'),
            _buildParagraph(
              'If you have questions, concerns, or complaints about these Terms or the App, please contact us:',
            ),
            _buildContactInfo(),

            _buildSectionTitle('20. ACKNOWLEDGMENT'),
            _buildParagraph(
              'BY CLICKING "I ACCEPT" OR BY ACCESSING OR USING THE APP, YOU ACKNOWLEDGE THAT YOU HAVE '
              'READ, UNDERSTOOD, AND AGREE TO BE BOUND BY THESE TERMS AND CONDITIONS.',
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Version: 1.0',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '\u00a9 2026 Thara Livestock Breeding Management.\nAll Rights Reserved.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLastUpdated() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB2EBF2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            'Last Updated: 23-03-2026',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF2D3748),
        ),
      ),
    );
  }

  Widget _buildSubSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF4A5568),
        ),
      ),
    );
  }

  Widget _buildBoldText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF2D3748),
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.grey.shade700,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildBulletList(List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00BCD4),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildContactRow(Icons.email_outlined, 'mail@tharanutrition.com'),
          const SizedBox(height: 10),
          _buildContactRow(Icons.phone_outlined, '+91 86083 23222'),
          const SizedBox(height: 10),
          _buildContactRow(
            Icons.location_on_outlined,
            'Dharapuram main road Koduvai, Nelali POST Kangayam TALUK, DIST, Tiruppur, Tamil Nadu 638660, India',
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF00BCD4)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
