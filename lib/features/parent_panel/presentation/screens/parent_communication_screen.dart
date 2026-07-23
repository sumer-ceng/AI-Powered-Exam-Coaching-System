import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/parent_panel_models.dart';
import '../../../../providers/parent_provider.dart';
import '../widgets/announcement_card_item.dart';
import '../widgets/appointment_card_item.dart';

class ParentCommunicationScreen extends StatefulWidget {
  const ParentCommunicationScreen({super.key});

  @override
  State<ParentCommunicationScreen> createState() => _ParentCommunicationScreenState();
}

class _ParentCommunicationScreenState extends State<ParentCommunicationScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ParentProvider>(context, listen: false);
      if (provider.messages.isEmpty) {
        provider.loadMessages();
      }
      if (provider.appointments.isEmpty) {
        provider.loadAppointments();
      }
    });
  }

  Future<void> _refreshAll() async {
    final provider = Provider.of<ParentProvider>(context, listen: false);
    await Future.wait([
      provider.loadMessages(),
      provider.loadAppointments(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        title: const Text(
          'İletişim & Randevu',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.6),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Duyurular & Mesajlar'),
            Tab(text: 'Etüt & Randevular'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnnouncementsTab(),
          _buildAppointmentsTab(),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tabController,
        builder: (context, child) {
          if (_tabController.index == 1) {
            return FloatingActionButton.extended(
              onPressed: () => _openBookingBottomSheet(),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Randevu Al'),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  // Duyurular Sekmesi
  Widget _buildAnnouncementsTab() {
    final parentProvider = context.watch<ParentProvider>();
    final messages = parentProvider.messages;

    if (parentProvider.isLoading && messages.isEmpty) {
      return Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor));
    }

    if (messages.isEmpty) {
      return _buildEmptyState(
        Icons.notifications_off_outlined,
        'Duyuru Bulunmuyor',
        'Öğretmenler veya okul tarafından henüz bir duyuru paylaşılmadı.',
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshAll,
      color: Theme.of(context).primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final msg = messages[index];
          return AnnouncementCardItem(message: msg);
        },
      ),
    );
  }

  // Randevular Sekmesi
  Widget _buildAppointmentsTab() {
    final parentProvider = context.watch<ParentProvider>();
    final appointments = parentProvider.appointments;

    if (parentProvider.isLoading && appointments.isEmpty) {
      return Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor));
    }

    if (appointments.isEmpty) {
      return _buildEmptyState(
        Icons.event_busy_rounded,
        'Randevu Bulunmuyor',
        'Henüz planlanmış veya talep edilmiş bir görüşmeniz bulunmuyor. Yeni bir randevu almak için aşağıdaki butona dokunun.',
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshAll,
      color: Theme.of(context).primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final app = appointments[index];
          return AppointmentCardItem(appointment: app);
        },
      ),
    );
  }

  // Yeni Randevu Bottom Sheet
  void _openBookingBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _BookingSheet(),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Icon(icon, size: 72, color: const Color(0xFFCBD5E1)),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }
}

// Görüşme Talep Sheet
class _BookingSheet extends StatefulWidget {
  const _BookingSheet();

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  final TextEditingController _notesController = TextEditingController();

  TeacherInfo? _selectedTeacher;
  String? _selectedSlot;
  bool _isSubmitting = false;

  final List<String> _slots = [
    'Pazartesi 10:00 - 10:30',
    'Pazartesi 14:00 - 14:30',
    'Çarşamba 11:00 - 11:30',
    'Perşembe 15:30 - 16:00',
    'Cuma 09:30 - 10:00',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ParentProvider>(context, listen: false);
      if (provider.teachers.isEmpty) {
        provider.loadTeachers();
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final teachers = parentProvider.teachers;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Randevu Talebi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Öğretmen Seçin', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<TeacherInfo>(
                    decoration: InputDecoration(
                      hintText: 'Öğretmen seçin',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    value: _selectedTeacher,
                    items: teachers.map((t) {
                      return DropdownMenuItem<TeacherInfo>(
                        value: t,
                        child: Text('${t.name} (${t.subject})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedTeacher = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text('Tercih Edilen Gün/Saat (Müsait Dilimler)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      hintText: 'Saat aralığı seçin',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    value: _selectedSlot,
                    items: _slots.map((s) {
                      return DropdownMenuItem<String>(
                        value: s,
                        child: Text(s),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSlot = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text('Randevu Notu / Görüşme Amacı', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Görüşmek istediğiniz konuları kısaca yazınız...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selectedTeacher == null || _selectedSlot == null || _isSubmitting
                          ? null
                          : _submitRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Randevu Talebi Gönder', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitRequest() async {
    setState(() => _isSubmitting = true);
    try {
      final note = '${_selectedSlot!} - ${_notesController.text}';
      final provider = Provider.of<ParentProvider>(context, listen: false);

      await provider.requestNewAppointment(
        teacherId: _selectedTeacher!.id,
        notes: note,
      );

      if (!mounted) return;
      Navigator.pop(context);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 56),
              const SizedBox(height: 16),
              const Text('Talep İletildi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text(
                '${_selectedTeacher!.name} ile görüşme talebiniz başarıyla oluşturulmuştur. Durumunu Etüt & Randevular sekmesinden takip edebilirsiniz.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tamam', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata oluştu: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
