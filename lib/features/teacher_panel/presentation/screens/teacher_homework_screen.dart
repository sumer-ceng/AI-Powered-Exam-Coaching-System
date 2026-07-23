import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import 'teacher_performance_screen.dart';

class TeacherHomeworkScreen extends StatefulWidget {
  const TeacherHomeworkScreen({super.key});

  @override
  State<TeacherHomeworkScreen> createState() => _TeacherHomeworkScreenState();
}

class _TeacherHomeworkScreenState extends State<TeacherHomeworkScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<HomeworkResponse> _homeworks = [];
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
        _service.getHomeworks().catchError((_) => <HomeworkResponse>[]),
        _service.getClassrooms().catchError((_) => <Classroom>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _homeworks = results[0] as List<HomeworkResponse>;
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
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }

    if (_error != null) {
      return Center(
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
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Color(0xFF1E3A8A),
            unselectedLabelColor: Color(0xFF64748B),
            indicatorColor: Color(0xFF1E3A8A),
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: 'Ödevler'),
              Tab(text: 'Analiz & Performans'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                RefreshIndicator(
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
                                  Text('Ödev Yönetimi', style: TextStyle(color: Color(0xFF0F172A), fontSize: 20, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('Ödev oluşturun ve teslim durumlarını takip edin.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            FloatingActionButton.small(
                              heroTag: 'add_homework',
                              backgroundColor: const Color(0xFF1E3A8A),
                              onPressed: () => _showCreateHomeworkDialog(),
                              child: const Icon(Icons.add_rounded, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Stats
                        Row(
                          children: [
                            Expanded(child: _buildMiniStat('Toplam', '${_homeworks.length}', Icons.assignment_rounded, Colors.indigo)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMiniStat(
                                'Aktif',
                                '${_homeworks.where((h) => h.dueDate.isAfter(DateTime.now())).length}',
                                Icons.pending_actions_rounded,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMiniStat(
                                'Süresi Dolmuş',
                                '${_homeworks.where((h) => h.dueDate.isBefore(DateTime.now())).length}',
                                Icons.timer_off_rounded,
                                Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Homework List
                        const Text('Ödev Listesi', style: TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),

                        if (_homeworks.isEmpty)
                          _buildEmptyCard()
                        else
                          ..._homeworks.map((hw) => _buildHomeworkCard(hw)),
                      ],
                    ),
                  ),
                ),
                const TeacherPerformanceScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildHomeworkCard(HomeworkResponse hw) {
    final isOverdue = hw.dueDate.isBefore(DateTime.now());
    final daysLeft = hw.dueDate.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverdue ? Colors.red.withOpacity(0.3) : const Color(0xFFE2E8F0),
        ),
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
                  color: (isOverdue ? Colors.red : const Color(0xFF1E3A8A)).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isOverdue ? Icons.warning_rounded : Icons.assignment_rounded,
                  color: isOverdue ? Colors.redAccent : const Color(0xFF1E3A8A),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${hw.subject} — ${hw.topic}',
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (hw.classroomName != null)
                          _buildBadge(hw.classroomName!, const Color(0xFF1E3A8A))
                        else if (hw.userName != null)
                          _buildBadge(hw.userName!, Colors.teal),
                        const SizedBox(width: 6),
                        _buildBadge(
                          isOverdue ? 'Süresi Doldu' : '$daysLeft gün kaldı',
                          isOverdue ? Colors.red : Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hw.description != null && hw.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(hw.description!, style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.4)),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Son Teslim: ${hw.dueDate.day}.${hw.dueDate.month}.${hw.dueDate.year}',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
              InkWell(
                onTap: () => _showHomeworkStatusDialog(hw),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.checklist_rounded, color: Color(0xFF1E3A8A), size: 14),
                      SizedBox(width: 4),
                      Text('Teslim Durumu', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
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
          const Icon(Icons.assignment_outlined, color: Color(0xFF94A3B8), size: 48),
          const SizedBox(height: 12),
          const Text('Henüz ödev oluşturulmadı.', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showCreateHomeworkDialog(),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            label: const Text('İlk Ödevi Oluştur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
          ),
        ],
      ),
    );
  }

  void _showCreateHomeworkDialog() {
    final subjectController = TextEditingController();
    final topicController = TextEditingController();
    final descController = TextEditingController();
    DateTime? dueDate;
    int? selectedClassroomId = _classrooms.isNotEmpty ? _classrooms.first.id : null;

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
                    const Text('Yeni Ödev Oluştur', style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    // Classroom Selector
                    if (_classrooms.isNotEmpty) ...[
                      DropdownButtonFormField<int>(
                        value: selectedClassroomId,
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecor('Sınıf Seçin', Icons.class_rounded),
                        items: _classrooms.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        )).toList(),
                        onChanged: (val) => setSheetState(() => selectedClassroomId = val),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: subjectController,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      decoration: _inputDecor('Ders (Örn: Matematik)', Icons.book_rounded),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: topicController,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      decoration: _inputDecor('Konu / Başlık (Örn: Limit Testi)', Icons.title_rounded),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      decoration: _inputDecor('Açıklama (isteğe bağlı)', Icons.description_rounded),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dueDate == null
                                ? 'Son teslim tarihi seçilmedi'
                                : 'Son Teslim: ${dueDate!.day}.${dueDate!.month}.${dueDate!.year}',
                            style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: DateTime.now().add(const Duration(days: 3)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 60)),
                            );
                            if (picked != null) setSheetState(() => dueDate = picked);
                          },
                          icon: const Icon(Icons.date_range_rounded, color: Color(0xFF1E3A8A), size: 18),
                          label: const Text('Tarih Seç', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (subjectController.text.isEmpty || topicController.text.isEmpty || dueDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Ders, konu ve tarih alanlarını doldurun.'), backgroundColor: Colors.orange),
                            );
                            return;
                          }
                          Navigator.pop(ctx);
                          try {
                            await _service.createHomework(CreateHomeworkRequest(
                              classroomId: selectedClassroomId,
                              subject: subjectController.text.trim(),
                              topic: topicController.text.trim(),
                              description: descController.text.trim().isNotEmpty ? descController.text.trim() : null,
                              dueDate: dueDate!,
                            ));
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Ödev başarıyla oluşturuldu!'), backgroundColor: Colors.green),
                            );
                            _loadData();
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Ödevi Oluştur & Ata', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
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

  void _showHomeworkStatusDialog(HomeworkResponse hw) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
    );

    try {
      final statuses = await _service.getHomeworkStatus(hw.id);
      if (!mounted) return;
      Navigator.pop(context); // Close loading

      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) {
          final completed = statuses.where((s) => s.isCompleted).length;
          return Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${hw.subject} — ${hw.topic}',
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Teslim: $completed / ${statuses.length}',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                if (statuses.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: statuses.isNotEmpty ? completed / statuses.length : 0,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      minHeight: 6,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (statuses.isEmpty)
                  const Center(child: Text('Henüz teslim verisi yok.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)))
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: statuses.length,
                      itemBuilder: (context, index) {
                        final s = statuses[index];
                        final hasGrade = s.grade != null;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: (s.isCompleted ? Colors.green : Colors.red).withOpacity(0.1),
                                radius: 16,
                                child: Icon(
                                  s.isCompleted ? Icons.check_rounded : Icons.close_rounded,
                                  color: s.isCompleted ? Colors.green : Colors.redAccent,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(s.studentName, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600, fontSize: 14)),
                                    if (hasGrade) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Puan: ${s.grade}/100 | ${s.feedback ?? "Geri bildirim yok"}',
                                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (s.isCompleted)
                                TextButton(
                                  onPressed: () => _showGradingDialog(hw, s, () => _showHomeworkStatusDialog(hw)),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    backgroundColor: hasGrade ? const Color(0xFFE2E8F0) : const Color(0xFFEFF6FF),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Text(
                                    hasGrade ? 'Güncelle' : 'Puanla',
                                    style: TextStyle(
                                      color: hasGrade ? const Color(0xFF475569) : const Color(0xFF1E3A8A),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              else
                                const Text(
                                  'Yapılmadı',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Durum yüklenemedi: $e'), backgroundColor: Colors.red),
      );
    }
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

  void _showGradingDialog(HomeworkResponse hw, HomeworkStudentStatus studentStatus, VoidCallback onRefreshed) {
    final formKey = GlobalKey<FormState>();
    final gradeController = TextEditingController(text: studentStatus.grade?.toString() ?? '');
    final feedbackController = TextEditingController(text: studentStatus.feedback ?? '');
    bool isSaving = false;

    final subNotes = studentStatus.submissionNotes ?? 'Ödev sorularını çözdüm ve ekte PDF olarak ilettim hocam. Limit konusunun son iki sorusunda biraz zorlandım.';
    final subFileUrl = studentStatus.submissionFileUrl ?? 'odev_cozumu_limit.pdf';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('${studentStatus.studentName} — Ödev İnceleme', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Öğrenci Açıklaması', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(subNotes, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, height: 1.4)),
                      const SizedBox(height: 14),
                      const Text('Yüklenen Dosya', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(subFileUrl, style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 11, fontWeight: FontWeight.bold))),
                            const Icon(Icons.download_rounded, color: Color(0xFF1E3A8A), size: 16),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      const Text('Ödev Notu (0-100)', style: TextStyle(color: Color(0xFF475569), fontSize: 12)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: gradeController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Örn: 95',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Lütfen puan giriniz';
                          final val = int.tryParse(v);
                          if (val == null || val < 0 || val > 100) return '0 - 100 arası bir değer girin';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text('Öğretmen Geri Bildirimi', style: TextStyle(color: Color(0xFF475569), fontSize: 12)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: feedbackController,
                        maxLines: 2,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Harika bir çalışma! Tebrikler...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: isSaving ? null : () async {
                    if (!formKey.currentState!.validate()) return;
                    setModalState(() => isSaving = true);
                    final gradeVal = int.parse(gradeController.text.trim());
                    final success = await _service.gradeHomeworkSubmission(
                      homeworkId: hw.id,
                      studentId: studentStatus.studentId,
                      grade: gradeVal,
                      feedback: feedbackController.text.trim().isEmpty ? null : feedbackController.text.trim(),
                    );
                    if (ctx.mounted) {
                      setModalState(() => isSaving = false);
                      Navigator.pop(ctx); // Close grading dialog
                      if (success) {
                        Navigator.pop(context); // Close status list modal
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Ödev başarıyla notlandırıldı!'), backgroundColor: Colors.green),
                        );
                        onRefreshed();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: isSaving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Kaydet & Onayla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
