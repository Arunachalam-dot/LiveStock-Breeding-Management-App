import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import 'account_detail_screen.dart';

class AccountsApprovalScreen extends StatefulWidget {
  const AccountsApprovalScreen({super.key});

  @override
  State<AccountsApprovalScreen> createState() => _AccountsApprovalScreenState();
}

class _AccountsApprovalScreenState extends State<AccountsApprovalScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _pendingUsers = [];
  List<Map<String, dynamic>> _activeUsers = [];
  List<Map<String, dynamic>> _revokedUsers = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final adminService = AdminService();
      final pending = await adminService.getPendingApprovals();
      final active = await adminService.getActiveUsers();
      final revoked = await adminService.getRevokedUsers();
      if (mounted) {
        setState(() {
          _pendingUsers = pending;
          _activeUsers = active;
          _revokedUsers = revoked;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading accounts data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
<<<<<<< HEAD
          title: Text('Accounts', style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
=======
          title: Text('Accounts Approval', style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            labelColor: const Color(0xFF00BCD4),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF00BCD4),
            indicatorWeight: 3,
<<<<<<< HEAD
            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
            unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
            tabs: [
              _buildTabWithBadge('Pending', _pendingUsers.length, const Color(0xFFFFF3E0), const Color(0xFFE65100)),
              _buildTabWithBadge('Active', _activeUsers.length, const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
              _buildTabWithBadge('Revoked', _revokedUsers.length, const Color(0xFFFFEBEE), const Color(0xFFC62828)),
=======
            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Doctors '),
                    if (_doctors.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE0F7FA)),
                        child: Text('${_doctors.length}', style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF00BCD4), fontWeight: FontWeight.bold)),
                      )
                  ],
                ),
              ),
              Tab(
                 child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('AI Technician '),
                    if (_aiPractitioners.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE0F7FA)),
                        child: Text('${_aiPractitioners.length}', style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF00BCD4), fontWeight: FontWeight.bold)),
                      )
                  ],
                ),
              ),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4)))
            : TabBarView(
                children: [
                  _buildPendingList(),
                  _buildActiveList(),
                  _buildRevokedList(),
                ],
              ),
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildTabWithBadge(String label, int count, Color badgeBg, Color badgeColor) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(shape: BoxShape.circle, color: badgeBg),
              child: Text('$count', style: GoogleFonts.inter(fontSize: 10, color: badgeColor, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // PENDING TAB
  // =========================================================================
  Widget _buildPendingList() {
    return RefreshIndicator(
      color: const Color(0xFF00BCD4),
      onRefresh: _loadData,
      child: _pendingUsers.isEmpty
          ? _buildEmptyState('No pending approvals')
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _pendingUsers.length,
              itemBuilder: (context, index) => _buildPendingCard(_pendingUsers[index]),
            ),
    );
  }

  Widget _buildPendingCard(Map<String, dynamic> user) {
=======
  Widget _buildList(List<Map<String, dynamic>> users) {
    return RefreshIndicator(
      color: const Color(0xFF00BCD4),
      onRefresh: _loadData,
      child: users.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                Center(child: Text('No pending approvals', style: GoogleFonts.inter(color: Colors.grey, fontSize: 14))),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                return _buildUserCard(users[index]);
              },
            ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountDetailScreen(userId: user['id'], userName: user['name']),
          ),
        );
        if (result == true) _loadData();
      },
      child: Container(
<<<<<<< HEAD
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            _buildUserInfoRow(user, showRoleBadge: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handlePendingAction(user, 'approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: Text('Approve', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
=======
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 50, height: 50,
                    color: Colors.grey.shade100,
                    child: user['profile_image'] != null && user['profile_image'].toString().isNotEmpty
                        ? Image.network(
                            user['profile_image'],
                            fit: BoxFit.cover,
                            errorBuilder: (c,e,s) => Center(child: Text(user['name']?.substring(0, 1).toUpperCase() ?? '?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                          )
                        : Center(child: Text(user['name']?.substring(0, 1).toUpperCase() ?? '?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
<<<<<<< HEAD
                  child: ElevatedButton(
                    onPressed: () => _handlePendingAction(user, 'reject'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC62828),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: Text('Reject', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // ACTIVE TAB
  // =========================================================================
  Widget _buildActiveList() {
    return RefreshIndicator(
      color: const Color(0xFF00BCD4),
      onRefresh: _loadData,
      child: _activeUsers.isEmpty
          ? _buildEmptyState('No active users')
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _activeUsers.length,
              itemBuilder: (context, index) => _buildActiveCard(_activeUsers[index]),
            ),
    );
  }

  Widget _buildActiveCard(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildUserInfoRow(user, showRoleBadge: true),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleRevokeAction(user),
              icon: const Icon(Icons.block, size: 18),
              label: Text('Revoke Access', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                elevation: 0,
              ),
            ),
=======
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user['name'] ?? 'Unknown',
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (user['code'] != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F7FA),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(user['code'], style: GoogleFonts.inter(fontSize: 9, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(user['location'] ?? 'Unknown Location', style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(user['mobile'] != null ? '${user['mobile']}' : '-',
                           style: GoogleFonts.inter(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),
          // Buttons Row
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAction(user, 'approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: Text('Approve', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                   onPressed: () => _handleAction(user, 'reject'),
                   style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: Text('Reject', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
          ),
        ],
      ),
    ),
    );
  }

  // =========================================================================
  // REVOKED TAB
  // =========================================================================
  Widget _buildRevokedList() {
    return RefreshIndicator(
      color: const Color(0xFF00BCD4),
      onRefresh: _loadData,
      child: _revokedUsers.isEmpty
          ? _buildEmptyState('No revoked users')
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _revokedUsers.length,
              itemBuilder: (context, index) => _buildRevokedCard(_revokedUsers[index]),
            ),
    );
  }

  Widget _buildRevokedCard(Map<String, dynamic> user) {
    final reason = user['revocation_reason'] ?? 'No reason provided';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEF9A9A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfoRow(user, showRoleBadge: true),
          const SizedBox(height: 10),
          // Revocation reason
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFE0B2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: Color(0xFFE65100)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reason,
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF1A1C1E), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleReapproveAction(user),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: Text('Re-approve', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SHARED WIDGETS
  // =========================================================================
  Widget _buildUserInfoRow(Map<String, dynamic> user, {bool showRoleBadge = false}) {
    final name = user['name'] ?? 'Unknown';
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    final role = user['role'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 50, height: 50,
            color: Colors.grey.shade100,
            child: user['profile_image'] != null && user['profile_image'].toString().isNotEmpty
                ? Image.network(
                    user['profile_image'],
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Center(child: Text(initials, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                  )
                : Center(child: Text(initials, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (user['code'] != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7FA),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(user['code'], style: GoogleFonts.inter(fontSize: 9, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (showRoleBadge && role != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: role == 'doctor' ? const Color(0xFFE3F2FD) : const Color(0xFFF3E5F5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        role == 'doctor' ? 'Doctor' : 'AI Technician',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: role == 'doctor' ? const Color(0xFF1565C0) : const Color(0xFF7B1FA2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(user['location'] ?? 'Unknown Location', style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                user['mobile'] != null ? '${user['mobile']}' : '-',
                style: GoogleFonts.inter(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        Center(child: Text(message, style: GoogleFonts.inter(color: Colors.grey, fontSize: 14))),
      ],
    );
  }

  // =========================================================================
  // ACTIONS
  // =========================================================================
  Future<void> _handlePendingAction(Map<String, dynamic> user, String action) async {
    final isApprove = action == 'approve';
    final title = isApprove ? 'Approve User' : 'Reject User';
    final content = isApprove
        ? 'Are you sure you want to approve ${user['name']}?'
        : 'Please provide a reason for rejecting ${user['name']}.';
    final color = isApprove ? Colors.green : Colors.red;
    final icon = isApprove ? Icons.check_circle_outline : Icons.cancel_outlined;

    final name = user['name'] ?? 'Unknown';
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
<<<<<<< HEAD
                  Text(title, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
=======
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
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
<<<<<<< HEAD
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: 40, height: 40,
                        color: Colors.grey.shade200,
                        child: user['profile_image'] != null && user['profile_image'].toString().isNotEmpty
                            ? Image.network(
                                user['profile_image'],
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Center(child: Text(initials, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                              )
                            : Center(child: Text(initials, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(content, style: GoogleFonts.inter(fontSize: 14, color: Colors.black87, height: 1.5)),
                    ),
=======
                     ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          width: 40, height: 40,
                          color: Colors.grey.shade200,
                          child: user['profile_image'] != null && user['profile_image'].toString().isNotEmpty
                              ? Image.network(
                                  user['profile_image'],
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
                            if (user['code'] != null) ...[
                               // const SizedBox(height: 4),
                               // Text(user['code'], style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                            ]
                          ],
                        ),
                      )
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  ],
                )
              else
                Form(
<<<<<<< HEAD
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
=======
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
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Reason is required';
                          return null;
                        },
                      ),
                    ],
                  ),
<<<<<<< HEAD
                ),
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
              const SizedBox(height: 20),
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
<<<<<<< HEAD
                    child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600)),
=======
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600),
                    ),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (!isApprove && !formKey.currentState!.validate()) return;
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
      setState(() => _isLoading = true);
      try {
        await AdminService().approveUser(
          user['id'],
          action,
          rejectionReason: isApprove ? null : reasonController.text.trim(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User ${action}d successfully')));
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _handleRevokeAction(Map<String, dynamic> user) async {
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
                  const Icon(Icons.block, color: Color(0xFFC62828), size: 24),
                  const SizedBox(width: 8),
                  Text('Revoke Access', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFFC62828))),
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
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Are you sure you want to revoke access for ${user['name']}? They will be immediately logged out.',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.black87, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: reasonController,
                      maxLines: 3,
                      style: GoogleFonts.inter(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Enter reason for revoking access...',
                        hintStyle: GoogleFonts.inter(color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Reason is required';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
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
                    child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: const Color(0xFFC62828),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text('Revoke', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await AdminService().revokeUser(user['id'], reasonController.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User access revoked successfully')));
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _handleReapproveAction(Map<String, dynamic> user) async {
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
                  const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32), size: 24),
                  const SizedBox(width: 8),
                  Text('Re-approve User', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32))),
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
              Text(
                'Are you sure you want to restore access for ${user['name']}? They will be able to use the app again.',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.black87, height: 1.5),
              ),
              const SizedBox(height: 20),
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
                    child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text('Re-approve', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await AdminService().reapproveUser(user['id']);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User re-approved successfully')));
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}
