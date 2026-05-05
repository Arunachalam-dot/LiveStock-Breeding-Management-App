import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const AccountDetailScreen({super.key, required this.userId, required this.userName});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final data = await AdminService().getPendingApprovalDetail(widget.userId);
      if (mounted) {
        setState(() {
          _userData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _handleAction(String action) async {
    final isApprove = action == 'approve';
    final title = isApprove ? 'Approve User' : 'Reject User';
    final content = isApprove 
        ? 'Are you sure you want to approve ${widget.userName}?' 
        : 'Please provide a reason for rejecting ${widget.userName}.';
    final color = isApprove ? Colors.green : Colors.red;
    final icon = isApprove ? Icons.check_circle_outline : Icons.cancel_outlined;

    final name = widget.userName;
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    
    final TextEditingController reasonController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                   Icon(icon, color: color, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isApprove)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          width: 40, height: 40,
                          color: Colors.grey.shade100,
                          child: _userData?['profile_image'] != null && _userData?['profile_image'].toString().isNotEmpty == true
                              ? Image.network(
                                  _userData?['profile_image'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (c,e,s) => Center(child: Text(initials, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                                )
                              : Center(child: Text(initials, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(content, style: GoogleFonts.inter(fontSize: 14, color: Colors.black87, height: 1.5)),
                            if (_userData?['registered_number'] != null) ...[
                               const SizedBox(height: 4),
                               Text(_userData!['registered_number'], style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                            ]
                          ],
                        ),
                      )
                  ],
                )
              else
                Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(content, style: GoogleFonts.inter(fontSize: 14, color: Colors.black87, height: 1.5)),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: reasonController,
                        maxLines: 3,
                        style: GoogleFonts.inter(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Enter rejection reason...',
                          hintStyle: GoogleFonts.inter(color: Colors.grey),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Reason is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (!isApprove && !formKey.currentState!.validate()) {
                        return;
                      }
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(isApprove ? 'Approve' : 'Reject', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await AdminService().approveUser(
          widget.userId, 
          action, 
          rejectionReason: isApprove ? null : reasonController.text.trim(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User ${action}d successfully')));
          Navigator.pop(context, true); 
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _viewFile(String url) async {
    if (url.isEmpty) return;
    
    // Determine type
    String ext = '';
    try {
       // Handle signed URLs with query params
       final path = Uri.parse(url).path;
       ext = path.split('.').last.toLowerCase();
    } catch (e){
       ext = '';
    }

    final isImage = ['jpg', 'jpeg', 'png', 'webp'].contains(ext);

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ),
            if (isImage)
              InteractiveViewer(
                child: Image.network(url, fit: BoxFit.contain, loadingBuilder: (c, child, p) {
                    if (p == null) return child;
                    return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
                }),
              )
            else
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Icon(Icons.insert_drive_file, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text('Cannot preview .$ext files inside the app.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                      child: const Text('Open Externally'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadFile(String url) async {
     if (url.isEmpty) return;
     try {
       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
     } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch download')));
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Account Detail', style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // Profile Header
                   Container(
                     padding: const EdgeInsets.all(12),
                     decoration: BoxDecoration(
                       border: Border.all(color: Colors.grey.shade200),
                       borderRadius: BorderRadius.circular(12),
                     ),
                     child: Row(
                       children: [
                          Container(
                            width: 60, height: 60,
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                             child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: _userData?['profile_image'] != null && _userData?['profile_image'].toString().isNotEmpty == true
                                  ? Image.network(
                                      _userData?['profile_image'],
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, o, s) => Center(child: Text(_userData?['name']?.substring(0, 1).toUpperCase() ?? '?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                                    )
                                  : Center(child: Text(_userData?['name']?.substring(0, 1).toUpperCase() ?? '?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userData?['name'] ?? '',
                                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              if (_userData?['email'] != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(4)),
                                  child: Text(_userData?['registered_number'] ?? '', style: GoogleFonts.inter(fontSize: 9, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
                                ),
                            ],
                          )
                       ],
                     ),
                   ),
                   const SizedBox(height: 24),
                   
                   _buildLabel('Mobile Number'),
                   _buildReadOnlyField(_userData?['mobile']),
                   const SizedBox(height: 16),
                   
                   Row(
                     children: [
                       Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                         _buildLabel('Date of Birth'),
                         _buildReadOnlyField(_userData?['dob'], icon: Icons.calendar_today_outlined),
                       ])),
                       const SizedBox(width: 16),
                       Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                         _buildLabel('Gender'),
                         _buildReadOnlyField(_userData?['gender']),
                       ])),
                     ],
                   ),
                   
                   const SizedBox(height: 32),
                   Text('Professional Information', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
                   const SizedBox(height: 16),
                   
                   _buildLabel('Registered Number'),
                   _buildReadOnlyField(_userData?['registered_number']),
                   const SizedBox(height: 16),
                   
                   _buildLabel('Education'),
                   _buildReadOnlyField(_userData?['education']),
                   const SizedBox(height: 16),
                   
                   _buildLabel('Veterinary Medicine Degree'),
                   _buildFileItem(_userData?['veterinary_degree_certificate']),
                   const SizedBox(height: 16),
                   
                   _buildLabel('Additional Certifiactes'), 
                   _buildFileItem(_userData?['additional_certificates']),
                   
                   const SizedBox(height: 40),
                   Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleAction('approve'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            elevation: 0,
                          ),
                          child: Text('Approve', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleAction('reject'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC62828),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            elevation: 0,
                          ),
                          child: Text('Reject', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildReadOnlyField(String? value, {IconData? icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(value ?? 'N/A', style: GoogleFonts.inter(fontSize: 14, color: Colors.black87), overflow: TextOverflow.ellipsis)),
          if (icon != null) Icon(icon, size: 18, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildFileItem(String? url) {
    // Extract filename from URL or use placeholder
    String filename = 'Document.pdf';
    if (url == null || url.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
          color: Colors.grey.shade50,
        ),
        child: Text('Not Uploaded', style: GoogleFonts.inter(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic)),
      );
    }

    try {
      filename = Uri.parse(url).path.split('/').last;
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(6),
        color: Colors.grey.shade50,
      ),
      child: Row(
        children: [
          Container(
             padding: const EdgeInsets.all(8),
             decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(4)),
             child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(filename, style: GoogleFonts.inter(fontSize: 14), overflow: TextOverflow.ellipsis)),
          
          TextButton(
            onPressed: () => _viewFile(url),
            style: TextButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text('View', style: GoogleFonts.inter(decoration: TextDecoration.underline, color: Colors.black54, fontSize: 13)),
          ),
          
          // Added Download Button as per request
          IconButton(
            onPressed: () => _downloadFile(url),
            icon: const Icon(Icons.download_rounded, color: Colors.grey, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Download',
          )
        ],
      ),
    );
  }
}
