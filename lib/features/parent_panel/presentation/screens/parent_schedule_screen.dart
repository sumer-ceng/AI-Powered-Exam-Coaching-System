import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/parent_panel_models.dart';
import '../../../../providers/parent_provider.dart';
import '../widgets/schedule_lesson_item.dart';

class ParentScheduleScreen extends StatefulWidget {
  const ParentScheduleScreen({super.key});

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  final List<String> _shortDays = ['Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'];
  final List<String> _fullDays = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];

  int get _todayBackendDay => DateTime.now().weekday % 7; // Mon=1→1, Sun=7→0

  late int _selectedBackendDay;

  @override
  void initState() {
    super.initState();
    _selectedBackendDay = _todayBackendDay;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ParentProvider>(context, listen: false);
      if (provider.schedule.isEmpty) {
        provider.loadSchedule();
      }
    });
  }

  Future<void> _refresh() async {
    await Provider.of<ParentProvider>(context, listen: false).loadSchedule();
  }

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final weeklySchedule = parentProvider.schedule;

    final selectedDay = weeklySchedule.firstWhere(
      (d) => d.dayOfWeek == _selectedBackendDay,
      orElse: () => DailySchedule(
        dayOfWeek: _selectedBackendDay,
        dayName: _fullDays[_selectedBackendDay],
        schedules: [],
        totalMinutes: 0,
      ),
    );

    final totalLessons = weeklySchedule.fold<int>(0, (sum, day) => sum + day.schedules.length);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        title: const Text(
          'Öğrenci Ders Programı',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _refresh,
          ),
        ],
      ),
      body: parentProvider.isLoading && weeklySchedule.isEmpty
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor))
          : RefreshIndicator(
              onRefresh: _refresh,
              color: Theme.of(context).primaryColor,
              child: Column(
                children: [
                  _buildWeekStrip(weeklySchedule),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDayHeader(selectedDay, totalLessons),
                          const SizedBox(height: 16),
                          _buildLessonList(selectedDay),
                          const SizedBox(height: 24),
                          _buildInfoNote(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildWeekStrip(List<DailySchedule> weeklySchedule) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final isSelected = i == _selectedBackendDay;
          final isToday = i == _todayBackendDay;

          final dayData = weeklySchedule.firstWhere(
            (d) => d.dayOfWeek == i,
            orElse: () => DailySchedule(dayOfWeek: i, dayName: '', schedules: [], totalMinutes: 0),
          );
          final count = dayData.schedules.length;

          return GestureDetector(
            onTap: () => setState(() => _selectedBackendDay = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 42,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isToday && !isSelected
                    ? Border.all(color: Theme.of(context).primaryColor, width: 1.5)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _shortDays[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : isToday
                              ? Theme.of(context).primaryColor
                              : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (count > 0)
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.25)
                            : const Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.4)
                            : const Color(0xFFCBD5E1),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDayHeader(DailySchedule day, int totalLessons) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_fullDays[_selectedBackendDay]} Programı',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              if (totalLessons > 0)
                Text(
                  'Haftada toplam $totalLessons ders',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${day.schedules.length} ders',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLessonList(DailySchedule day) {
    final lessons = [...day.schedules]..sort((a, b) => a.startTime.compareTo(b.startTime));

    if (lessons.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.event_busy_rounded, size: 48, color: Color(0xFFCBD5E1)),
              SizedBox(height: 16),
              Text(
                'Bu güne ait planlanmış\nbir ders bulunmuyor.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: lessons.map((lesson) => ScheduleLessonItem(lesson: lesson)).toList(),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Theme.of(context).primaryColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Veli hesabından yalnızca görüntüleme yapabilirsiniz. Program değişikliği öğrenci hesabından yapılmalıdır.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).primaryColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
