import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/seeker_applications_viewmodel.dart';
import '../widgets/application_history_card.dart'; // Sẽ tạo ở bước 4

class SeekerApplicationHistoryPage extends ConsumerWidget {
  const SeekerApplicationHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(seekerApplicationsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử ứng tuyển"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(seekerApplicationsViewModelProvider.notifier).fetchHistory(),
        child: historyState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text("Lỗi: $e")),
          data: (apps) {
            if (apps.isEmpty) {
              return const Center(child: Text("Bạn chưa ứng tuyển công việc nào."));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: apps.length,
              itemBuilder: (context, index) => ApplicationHistoryCard(app: apps[index]),
            );
          },
        ),
      ),
    );
  }
}