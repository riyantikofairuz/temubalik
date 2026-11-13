import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/item_provider.dart';
import '../models/item_model.dart';
import '../utils/app_colors.dart';
import 'detail_screen.dart';
import 'add_report_screen.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  // Membuka halaman edit laporan.
  Future<void> _editReport(BuildContext context, ItemModel item) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddReportScreen(item: item)),
    );

    if (!context.mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil diperbarui.'),
          backgroundColor: AppColors.found,
        ),
      );
    }
  }

  // Menghapus laporan setelah konfirmasi.
  Future<void> _deleteReport(BuildContext context, ItemModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Laporan?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus laporan "${item.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lost,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    final success = context.read<ItemProvider>().deleteReport(item.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Laporan berhasil dihapus.' : 'Laporan gagal dihapus.',
        ),
        backgroundColor: success ? AppColors.found : AppColors.lost,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Laporan Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Consumer<ItemProvider>(
        builder: (context, provider, child) {
          final reports = provider.myReports;

          if (reports.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada laporan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Laporan yang kamu buat akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final item = reports[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.status == ItemStatus.lost
                        ? AppColors.lost.withValues(alpha: 0.12)
                        : AppColors.found.withValues(alpha: 0.12),
                    child: Icon(
                      item.status == ItemStatus.lost
                          ? Icons.search
                          : Icons.check_circle_outline,
                      color: item.status == ItemStatus.lost
                          ? AppColors.lost
                          : AppColors.found,
                    ),
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${item.location} • ${item.date}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit laporan',
                        onPressed: () {
                          _editReport(context, item);
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus laporan',
                        onPressed: () {
                          _deleteReport(context, item);
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.lost,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(item: item),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
