import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';
import '../widgets/homework_card_item.dart';

class ParentHomeworkScreen extends StatefulWidget {
  const ParentHomeworkScreen({super.key});

  @override
  State<ParentHomeworkScreen> createState() => _ParentHomeworkScreenState();
}

class _ParentHomeworkScreenState extends State<ParentHomeworkScreen> {
  String _selectedFilter = 'Tümü';
  final List<String> _filters = ['Tümü', 'Aktif', 'Tamamlandı', 'Gecikmiş'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ParentProvider>(context, listen: false);
      if (provider.homeworks.isEmpty) {
        provider.loadHomeworks();
      }
    });
  }

  Future<void> _refresh() async {
    await Provider.of<ParentProvider>(context, listen: false).loadHomeworks();
  }

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final allHomeworks = parentProvider.homeworks;

    final filteredHomeworks = allHomeworks.where((hw) {
      final now = DateTime.now();
      final isOverdue = hw.dueDate.isBefore(now) && !hw.isCompleted;

      if (_selectedFilter == 'Aktif') {
        return !hw.isCompleted && !isOverdue;
      } else if (_selectedFilter == 'Tamamlandı') {
        return hw.isCompleted;
      } else if (_selectedFilter == 'Gecikmiş') {
        return isOverdue;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        title: const Text(
          'Öğrenci Ödev Takibi',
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
      body: parentProvider.isLoading && allHomeworks.isEmpty
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor))
          : RefreshIndicator(
              onRefresh: _refresh,
              color: Theme.of(context).primaryColor,
              child: Column(
                children: [
                  _buildFilterBar(),
                  Expanded(
                    child: filteredHomeworks.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredHomeworks.length,
                            itemBuilder: (context, index) {
                              final hw = filteredHomeworks[index];
                              return HomeworkCardItem(homework: hw);
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ChoiceChip(
                label: Text(filter),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  }
                },
                selectedColor: const Color(0xFFEFF6FF),
                backgroundColor: const Color(0xFFF1F5F9),
                labelStyle: TextStyle(
                  color: isSelected ? Theme.of(context).primaryColor : const Color(0xFF475569),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF3B82F6) : Colors.transparent,
                    width: 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.assignment_turned_in_outlined, size: 72, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 16),
            Text(
              '$_selectedFilter ödev bulunamadı.',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Öğrencinin bu kategoride atanmış aktif ödevi bulunmamaktadır.',
              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
