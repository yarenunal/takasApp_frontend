import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/complaint.dart';
import '../services/complaint_service.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Complaint> _complaints = [];
  bool _isLoadingComplaints = false;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() {
      _isLoadingComplaints = true;
    });

    try {
      final complaints = await ComplaintService.getUserComplaints();
      setState(() {
        _complaints = complaints;
        _isLoadingComplaints = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingComplaints = false;
      });
      print('❌ Şikayetler yüklenirken hata: $e');
      
      // Hata mesajını kullanıcıya göster
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Şikayetler yüklenemedi: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (auth.currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = auth.currentUser!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profil Başlığı
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue.shade100,
                        child: user.avatarUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  user.avatarUrl!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.blue.shade600,
                                    );
                                  },
                                ),
                              )
                            : Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.blue.shade600,
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${user.firstName} ${user.lastName}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (user.location != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          user.location!,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Profil Bilgileri
                _buildProfileSection(
                  title: 'Kişisel Bilgiler',
                  children: [
                                         _buildProfileItem(
                       icon: Icons.phone,
                       label: 'Telefon',
                       value: user.phone ?? 'Belirtilmemiş',
                     ),
                    _buildProfileItem(
                      icon: Icons.location_on,
                      label: 'Konum',
                      value: user.location ?? 'Belirtilmemiş',
                    ),
                    _buildProfileItem(
                      icon: Icons.email,
                      label: 'E-posta',
                      value: user.email ?? 'Belirtilmemiş',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Hesap Ayarları
                _buildProfileSection(
                  title: 'Hesap Ayarları',
                  children: [
                    _buildProfileAction(
                      icon: Icons.edit,
                      label: 'Profili Düzenle',
                      onTap: () => _editProfile(context),
                    ),
                    _buildProfileAction(
                      icon: Icons.notifications,
                      label: 'Bildirimler',
                      onTap: () => _notificationSettings(context),
                    ),
                    _buildProfileAction(
                      icon: Icons.security,
                      label: 'Güvenlik',
                      onTap: () => _securitySettings(context),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Şikayetlerim Bölümü
                Row(
                  children: [
                    Expanded(
                      child: _buildProfileSection(
                        title: 'Şikayetlerim',
                        children: [
                          if (_isLoadingComplaints)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (_complaints.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      size: 48,
                                      color: Colors.green.shade600,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Henüz şikayetiniz yok',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Şikayet ettiğiniz ürünler burada listelenecek',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            ..._complaints.map((complaint) => _buildComplaintItem(complaint)),
                        ],
                      ),
                    ),
                    // Refresh butonu
                    IconButton(
                      onPressed: _isLoadingComplaints ? null : _loadComplaints,
                      icon: Icon(
                        _isLoadingComplaints ? Icons.hourglass_empty : Icons.refresh,
                        color: _isLoadingComplaints ? Colors.grey : Colors.blue,
                      ),
                      tooltip: 'Şikayetleri yenile',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Uygulama Bilgileri
                _buildProfileSection(
                  title: 'Uygulama',
                  children: [
                    _buildProfileAction(
                      icon: Icons.info,
                      label: 'Hakkında',
                      onTap: () => _aboutApp(context),
                    ),
                    _buildProfileAction(
                      icon: Icons.help,
                      label: 'Yardım',
                      onTap: () => _helpSupport(context),
                    ),
                    _buildProfileAction(
                      icon: Icons.privacy_tip,
                      label: 'Gizlilik Politikası',
                      onTap: () => _privacyPolicy(context),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.blue.shade600,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintItem(Complaint complaint) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getComplaintStatusIcon(complaint.status),
                color: _getComplaintStatusColor(complaint.status),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  complaint.reason,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getComplaintStatusColor(complaint.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getComplaintStatusText(complaint.status),
                  style: TextStyle(
                    color: _getComplaintStatusColor(complaint.status),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            complaint.description,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 4),
              Text(
                '${complaint.createdAt.day}/${complaint.createdAt.month}/${complaint.createdAt.year}',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getComplaintStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending;
      case 'resolved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  Color _getComplaintStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getComplaintStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Beklemede';
      case 'resolved':
        return 'Çözüldü';
      case 'rejected':
        return 'Reddedildi';
      default:
        return 'Bilinmiyor';
    }
  }

  Widget _buildProfileAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              color: Colors.blue.shade600,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Hesabınızdan çıkış yapmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context) {
    // TODO: Profil düzenleme ekranına yönlendir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil düzenleme özelliği yakında eklenecek')),
    );
  }

  void _notificationSettings(BuildContext context) {
    // TODO: Bildirim ayarları ekranına yönlendir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bildirim ayarları yakında eklenecek')),
    );
  }

  void _securitySettings(BuildContext context) {
    // TODO: Güvenlik ayarları ekranına yönlendir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Güvenlik ayarları yakında eklenecek')),
    );
  }

  void _aboutApp(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Takas Uygulaması',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.swap_horiz, size: 48),
      children: const [
        Text('İkinci el ürünlerinizi satın veya takas edin.'),
      ],
    );
  }

  void _helpSupport(BuildContext context) {
    // TODO: Yardım ve destek ekranına yönlendir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Yardım ve destek yakında eklenecek')),
    );
  }

  void _privacyPolicy(BuildContext context) {
    // TODO: Gizlilik politikası ekranına yönlendir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gizlilik politikası yakında eklenecek')),
    );
  }
}
