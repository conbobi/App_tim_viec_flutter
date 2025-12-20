import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/filter_constants.dart';
import '../../../domain/jobs/models/job_filter.dart';
import '../viewmodels/seeker_job_list_viewmodel.dart';

class SeekerJobFilter extends ConsumerWidget {
  const SeekerJobFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(seekerJobListViewModelProvider.notifier);
    // Dùng watch để UI tự vẽ lại khi filter thay đổi
    final currentFilter = ref.watch(seekerJobListViewModelProvider).whenOrNull(
          data: (_) => vm.currentFilter,
          loading: () => vm.currentFilter,
          error: (_, __) => vm.currentFilter,
        ) ?? const JobFilter();

    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // 1. Filter Cố định: Địa điểm
          _buildDropdownFilter(
            context,
            label: currentFilter.location ?? "Địa điểm",
            isActive: currentFilter.location != null,
            options: FilterConstants.locations,
            onSelected: (val) => vm.updateFilter(currentFilter.copyWith(location: val)),
          ),

          // 2. Filter Cố định: Lương
          _buildDropdownFilter(
            context,
            label: currentFilter.salary ?? "Mức lương",
            isActive: currentFilter.salary != null,
            options: FilterConstants.salaries,
            onSelected: (val) => vm.updateFilter(currentFilter.copyWith(salary: val)),
          ),

          // 3. Filter Động: Ngành nghề (Hiện ra khi có dữ liệu)
          if (currentFilter.category != null)
            _buildRemovableChip(
              "Ngành: ${currentFilter.category}",
              () => vm.updateFilter(currentFilter.removeField('category')),
            ),

          // 4. Filter Động: Ngày đăng
          if (currentFilter.postedDate != null)
            _buildRemovableChip(
              "${currentFilter.postedDate}",
              () => vm.updateFilter(currentFilter.removeField('postedDate')),
            ),

          // 5. Filter Động: Phúc lợi
          if (currentFilter.benefit != null)
            _buildRemovableChip(
              "Có: ${currentFilter.benefit}",
              () => vm.updateFilter(currentFilter.removeField('benefit')),
            ),

          // 6. Nút Dấu Cộng (+) Thông minh
          IconButton(
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: Colors.blue,
              child: Icon(Icons.add, size: 20, color: Colors.white),
            ),
            onPressed: () => _showAddFilterTypeDialog(context, vm, currentFilter),
          ),

          // 7. Nút Reset
          TextButton(
            onPressed: () => vm.updateFilter(const JobFilter()),
            child: const Text("Xóa lọc", style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  // Widget Chip có nút xóa (x)
  Widget _buildRemovableChip(String label, VoidCallback onDelete) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onDeleted: onDelete,
        backgroundColor: Colors.blue[50],
        deleteIcon: const Icon(Icons.close, size: 16),
      ),
    );
  }

  // Widget Dropdown
  Widget _buildDropdownFilter(
    BuildContext context, {
    required String label,
    required bool isActive,
    required List<String> options,
    required Function(String?) onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: PopupMenuButton<String>(
        onSelected: onSelected,
        itemBuilder: (context) => options
            .map((opt) => PopupMenuItem(value: opt, child: Text(opt)))
            .toList(),
        child: Chip(
          label: Text(label),
          backgroundColor: isActive ? Colors.blue[100] : Colors.grey[200],
          avatar: isActive ? const Icon(Icons.check, size: 18) : const Icon(Icons.arrow_drop_down),
        ),
      ),
    );
  }

  // --- LOGIC HIỆN MODAL CHỌN LOẠI FILTER ---
  void _showAddFilterTypeDialog(BuildContext context, SeekerJobListViewModel vm, JobFilter filter) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Thêm bộ lọc", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          ListTile(
            leading: const Icon(Icons.work_outline, color: Colors.orange),
            title: const Text("Ngành nghề"),
            onTap: () {
              Navigator.pop(context); // Đóng modal chọn loại
              _showOptionsDialog(context, "Chọn Ngành Nghề", FilterConstants.categories, (val) {
                vm.updateFilter(filter.copyWith(category: val));
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.access_time, color: Colors.blue),
            title: const Text("Ngày đăng"),
            onTap: () {
              Navigator.pop(context);
              _showOptionsDialog(context, "Chọn Thời Gian", FilterConstants.postedDates, (val) {
                vm.updateFilter(filter.copyWith(postedDate: val));
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.card_giftcard, color: Colors.green),
            title: const Text("Phúc lợi"),
            onTap: () {
              Navigator.pop(context);
              _showOptionsDialog(context, "Chọn Phúc Lợi", FilterConstants.benefits, (val) {
                vm.updateFilter(filter.copyWith(benefit: val));
              });
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Modal con: Chọn giá trị cụ thể
  void _showOptionsDialog(BuildContext context, String title, List<String> options, Function(String) onSelect) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: 400,
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(options[index]),
                    onTap: () {
                      onSelect(options[index]);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}