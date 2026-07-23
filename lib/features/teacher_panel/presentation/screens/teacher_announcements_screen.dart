import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';

class TeacherAnnouncementsScreen extends StatefulWidget {
  final int? initialClassroomId;
  const TeacherAnnouncementsScreen({super.key, this.initialClassroomId});

  @override
  State<TeacherAnnouncementsScreen> createState() => _TeacherAnnouncementsScreenState();
}

class _TeacherAnnouncementsScreenState extends State<TeacherAnnouncementsScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<AnnouncementResponse> _announcements = [];
  List<Classroom> _classrooms = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final results = await Future.wait([
        _service.getAnnouncements().catchError((_) => <AnnouncementResponse>[]),
        _service.getClassrooms().catchError((_) => <Classroom>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _announcements = results[0] as List<AnnouncementResponse>;
        _classrooms = results[1] as List<Classroom>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text('Duyurular', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, color: Color(0xFF94A3B8), size: 64),
              const SizedBox(height: 16),
              const Text('Veriler yüklenemedi', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Duyurular', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFF1E3A8A),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sınıf Duyuruları', style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Sınıflara veya öğrencilere duyuru gönderin.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton.small(
                    heroTag: 'add_announcement',
                    backgroundColor: const Color(0xFF1E3A8A),
                    onPressed: () => _showCreateAnnouncementDialog(),
                    child: const Icon(Icons.add_rounded, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.withOpacity(0.1), const Color(0xFFFFFBEB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.campaign_rounded, color: Colors.amber, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_announcements.length} Duyuru Yayınlandı',
                            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_classrooms.length} sınıfa duyuru gönderebilirsiniz.',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Announcement List
              const Text('Geçmiş Duyurular', style: TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (_announcements.isEmpty)
                _buildEmptyCard()
              else
                ..._announcements.map((ann) => _buildAnnouncementCard(ann)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(AnnouncementResponse ann) {
    final date = '${ann.createdAt.day}.${ann.createdAt.month}.${ann.createdAt.year}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.campaign_rounded, color: Colors.amber, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ann.title,
                  style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(date, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ann.message,
            style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (ann.classroomName != null) ...[
                _buildBadge('📍 ${ann.classroomName!}', const Color(0xFF1E3A8A)),
                const SizedBox(width: 6),
              ],
              if (ann.userName != null) ...[
                _buildBadge('👤 ${ann.userName!}', Colors.teal),
                const SizedBox(width: 6),
              ],
              _buildBadge(
                ann.targetAudience == 'Parents' ? '👨‍👩‍👦 Veliler' :
                ann.targetAudience == 'Both' ? '👥 Tümü' : '🎓 Öğrenciler',
                Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.campaign_outlined, color: Color(0xFF94A3B8), size: 48),
          const SizedBox(height: 12),
          const Text('Henüz duyuru yayınlanmadı.', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showCreateAnnouncementDialog(),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            label: const Text('İlk Duyuruyu Oluştur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
          ),
        ],
      ),
    );
  }

  void _showCreateAnnouncementDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    int? selectedClassroomId = widget.initialClassroomId ?? (_classrooms.isNotEmpty ? _classrooms.first.id : null);
    String targetAudience = 'Students';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Yeni Duyuru', style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    // Classroom selector
                    if (_classrooms.isNotEmpty) ...[
                      DropdownButtonFormField<int>(
                        value: selectedClassroomId,
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecor('Hedef Sınıf', Icons.class_rounded),
                        items: _classrooms.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        )).toList(),
                        onChanged: (val) => setSheetState(() => selectedClassroomId = val),
                      ),
                      const SizedBox(height: 10),
                    ],
                    // Target audience
                    Row(
                      children: [
                        _buildAudienceChip('Öğrenciler', 'Students', targetAudience, (val) => setSheetState(() => targetAudience = val)),
                        const SizedBox(width: 6),
                        _buildAudienceChip('Veliler', 'Parents', targetAudience, (val) => setSheetState(() => targetAudience = val)),
                        const SizedBox(width: 6),
                        _buildAudienceChip('Tümü', 'Both', targetAudience, (val) => setSheetState(() => targetAudience = val)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      decoration: _inputDecor('Duyuru Başlığı', Icons.title_rounded),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: contentController,
                      maxLines: 3,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      decoration: _inputDecor('Duyuru İçeriği...', Icons.message_rounded),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (titleController.text.isEmpty || contentController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Başlık ve içerik alanlarını doldurun.'), backgroundColor: Colors.orange),
                            );
                            return;
                          }
                          Navigator.pop(ctx);
                          try {
                            await _service.createAnnouncement(CreateAnnouncementRequest(
                              classroomId: selectedClassroomId,
                              title: titleController.text.trim(),
                              content: contentController.text.trim(),
                              targetAudience: targetAudience,
                            ));
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Duyuru başarıyla yayınlandı!'), backgroundColor: Colors.green),
                            );
                            _loadData();
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                            );
                          }
                        },
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        label: const Text('Duyuruyu Yayınla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAudienceChip(String label, String value, String current, Function(String) onSelected) {
    final isSelected = current == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 12)),
      selected: isSelected,
      selectedColor: const Color(0xFFEFF6FF),
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFE2E8F0)),
      onSelected: (val) { if (val) onSelected(value); },
    );
  }

  InputDecoration _inputDecor(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E3A8A)),
      ),
    );
  }
}
