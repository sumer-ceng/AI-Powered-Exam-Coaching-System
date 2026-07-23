import 'package:flutter/material.dart';
import '../models/homework_model.dart';
import '../services/student_panel_service.dart';
import '../theme/app_theme.dart';

class StudentHomeworksScreen extends StatefulWidget {
  const StudentHomeworksScreen({super.key});

  @override
  State<StudentHomeworksScreen> createState() => _StudentHomeworksScreenState();
}

class _StudentHomeworksScreenState extends State<StudentHomeworksScreen> with SingleTickerProviderStateMixin {
  final StudentPanelService _service = StudentPanelService();
  late Future<List<Homework>> _homeworksFuture;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _homeworksFuture = _service.getMyHomeworks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Ödevlerim',
          style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accentGreen,
          labelColor: AppTheme.accentGreen,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
          unselectedLabelStyle: AppTheme.bodyMedium,
          tabs: const [
            Tab(text: 'Yapılacaklar'),
            Tab(text: 'Tamamlananlar'),
          ],
        ),
      ),
      body: FutureBuilder<List<Homework>>(
        future: _homeworksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildSkeletonList();
          }
          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final homeworks = snapshot.data ?? [];

          // Separate completed and uncompleted homeworks
          final pendingHomeworks = homeworks.where((h) => !h.isCompleted).toList();
          final completedHomeworks = homeworks.where((h) => h.isCompleted).toList();

          // Sort pending by due date (closest first)
          pendingHomeworks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
          // Sort completed by due date (newest first)
          completedHomeworks.sort((a, b) => b.dueDate.compareTo(a.dueDate));

          return TabBarView(
            controller: _tabController,
            children: [
              _buildHomeworkList(pendingHomeworks, isCompletedTab: false),
              _buildHomeworkList(completedHomeworks, isCompletedTab: true),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHomeworkList(List<Homework> list, {required bool isCompletedTab}) {
    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => _refresh(),
        color: AppTheme.accentGreen,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            Center(
              child: _EmptyState(
                icon: isCompletedTab ? Icons.assignment_turned_in_rounded : Icons.assignment_outlined,
                title: isCompletedTab ? 'Tamamlanmış Ödev Yok' : 'Aktif Ödeviniz Yok',
                subtitle: isCompletedTab
                    ? 'Henüz teslim ettiğiniz bir ödev bulunmamıyor.'
                    : 'Şu an yapılması gereken aktif bir ödeviniz görünmüyor.',
                color: AppTheme.accentGreen,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      color: AppTheme.accentGreen,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final h = list[index];
          return _HomeworkCard(
            homework: h,
            onComplete: h.isCompleted
                ? null
                : () async {
                    _showSubmitHomeworkSheet(context, h, () {
                      _refresh();
                    });
                  },
          );
        },
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.softShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 16, width: 200, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 12),
                Container(height: 12, width: double.infinity, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(height: 12, width: 250, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.wifi_off_rounded, color: AppTheme.error, size: 40),
            ),
            const SizedBox(height: 20),
            Text('Bağlantı Hatası', style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Ödevler yüklenemedi. Lütfen internetinizi kontrol edin.',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubmitHomeworkSheet(BuildContext context, Homework hw, VoidCallback onSubmitted) {
    final formKey = GlobalKey<FormState>();
    final notesController = TextEditingController();
    String? selectedFileName;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Ödev Teslim Et: ${hw.subject} - ${hw.topic}',
                              style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Açıklama / Çözüm Notu', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: notesController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Soruların çözümlerini bu alana yazabilir veya açıklama ekleyebilirsiniz.',
                          hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.5), fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppTheme.accentGreen)),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Lütfen bir not yazın.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text('Dosya / Fotoğraf Yükle', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          setSheetState(() {
                            selectedFileName = 'odev_cozumu_${hw.topic.toLowerCase().replaceAll(' ', '_')}.pdf';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.accentGreen.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.accentGreen.withOpacity(0.15)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(selectedFileName != null ? Icons.check_circle_rounded : Icons.cloud_upload_rounded, color: AppTheme.accentGreen, size: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  selectedFileName ?? 'Çözüm Dosyası Veya Fotoğraf Seç',
                                  style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold, fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSubmitting ? null : () async {
                            if (!formKey.currentState!.validate()) return;
                            if (selectedFileName == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Lütfen ödev çözüm dosyasını seçin.'), backgroundColor: Colors.orange),
                              );
                              return;
                            }
                            setSheetState(() => isSubmitting = true);
                            try {
                              await _service.completeHomework(
                                hw.id,
                                notes: notesController.text.trim(),
                                fileName: selectedFileName,
                              );
                              if (ctx.mounted) {
                                setSheetState(() => isSubmitting = false);
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ödev başarıyla teslim edildi!'), backgroundColor: Colors.green),
                                );
                                onSubmitted();
                              }
                            } catch (e) {
                              if (ctx.mounted) {
                                setSheetState(() => isSubmitting = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isSubmitting
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Ödevi Teslim Et', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HomeworkCard extends StatelessWidget {
  final Homework homework;
  final VoidCallback? onComplete;

  const _HomeworkCard({
    required this.homework,
    this.onComplete,
  });

  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(DateTime(now.year, now.month, now.day));
    if (diff.inDays == 0) return 'Bugün';
    if (diff.inDays == 1) return 'Yarın';
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final dueText = _formatDueDate(homework.dueDate);
    final isOverdue = !homework.isCompleted && homework.dueDate.isBefore(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: (isOverdue ? AppTheme.error : AppTheme.accentGreen).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isOverdue ? AppTheme.error.withOpacity(0.15) : AppTheme.accentGreen.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.assignment_rounded, size: 20, color: AppTheme.accentGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${homework.subject} - ${homework.topic}',
                        style: AppTheme.heading3.copyWith(
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (homework.teacherName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Öğretmen: ${homework.teacherName}',
                          style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              homework.description,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isOverdue ? AppTheme.error : AppTheme.accentGreen).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Son Tarih: $dueText',
                    style: AppTheme.caption.copyWith(
                      color: isOverdue ? AppTheme.error : AppTheme.accentGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!homework.isCompleted)
                  ElevatedButton.icon(
                    onPressed: onComplete,
                    icon: const Icon(Icons.assignment_turned_in_rounded, size: 16),
                    label: const Text('Teslim Et'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                  ),
              ],
            ),
            if (homework.isCompleted) ...[
              const SizedBox(height: 12),
              if (homework.submissionNotes != null && homework.submissionNotes!.isNotEmpty) ...[
                const Text('Çözüm Notum:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(homework.submissionNotes!, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12)),
                const SizedBox(height: 8),
              ],
              if (homework.grade != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.success.withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Ödev Puanı:', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 12)),
                          Text('${homework.grade} / 100 Puan', style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      if (homework.feedback != null && homework.feedback!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Geri Bildirim: ${homework.feedback}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, height: 1.4)),
                      ],
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.withOpacity(0.15)),
                  ),
                  child: const Text(
                    'Ödev Teslim Edildi. Değerlendirme bekleniyor.',
                    style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: color),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
