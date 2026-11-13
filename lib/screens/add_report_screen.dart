import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/item_provider.dart';
import '../models/item_model.dart';
import '../utils/app_colors.dart';

class AddReportScreen extends StatefulWidget {
  final ItemModel? item;

  const AddReportScreen({super.key, this.item});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Aksesoris';
  ItemStatus _selectedStatus = ItemStatus.lost;
  DateTime _selectedDate = DateTime.now();

  final List<String> _categories = [
    'Aksesoris',
    'Elektronik',
    'Peralatan',
    'Dokumen',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.item;

    if (item != null) {
      _nameController.text = item.name;
      _locationController.text = item.location;
      _descriptionController.text = item.description;

      _selectedCategory = _categories.contains(item.category)
          ? item.category
          : 'Lainnya';

      _selectedStatus = item.status;

      // Membaca tanggal dengan format dd/MM/yyyy.
      final parts = item.date.split('/');

      if (parts.length == 3) {
        _selectedDate =
            DateTime.tryParse('${parts[2]}-${parts[1]}-${parts[0]}') ??
            DateTime.now();
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitReport() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ItemProvider>();

    bool success = true;

    if (widget.item != null) {
      success = provider.updateReport(
        id: widget.item!.id,
        name: _nameController.text.trim(),
        category: _selectedCategory,
        location: _locationController.text.trim(),
        date: _formatDate(_selectedDate),
        description: _descriptionController.text.trim(),
        status: _selectedStatus,
      );
    } else {
      provider.addReport(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        location: _locationController.text.trim(),
        date: _formatDate(_selectedDate),
        description: _descriptionController.text.trim(),
        status: _selectedStatus,
      );
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan gagal diperbarui.'),
          backgroundColor: AppColors.lost,
        ),
      );
      return;
    }

    Navigator.pop(context, true);
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.item == null ? 'Buat Laporan' : 'Edit Laporan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.item == null ? 'Laporkan Barang' : 'Perbarui Laporan',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Isi informasi barang yang hilang atau ditemukan.',
              style: TextStyle(color: AppColors.textSecondary),
            ),

            const SizedBox(height: 25),

            const Text(
              'Jenis Laporan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _statusOption(
                    title: 'Barang Hilang',
                    status: ItemStatus.lost,
                    color: AppColors.lost,
                    icon: Icons.search_off,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statusOption(
                    title: 'Ditemukan',
                    status: ItemStatus.found,
                    color: AppColors.found,
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            const Text(
              'Nama Barang',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration(
                hint: 'Contoh: Dompet hitam',
                icon: Icons.inventory_2_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama barang wajib diisi.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Kategori',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: _inputDecoration(
                hint: 'Pilih kategori',
                icon: Icons.category_outlined,
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationController,
              decoration: _inputDecoration(
                hint: 'Contoh: Perpustakaan kampus',
                icon: Icons.location_on_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Lokasi wajib diisi.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Tanggal Kejadian',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(_formatDate(_selectedDate)),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: _inputDecoration(
                hint: 'Jelaskan ciri-ciri barang...',
                icon: Icons.description_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Deskripsi wajib diisi.';
                }
                return null;
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _submitReport,
                icon: Icon(widget.item == null ? Icons.send : Icons.save),
                label: Text(
                  widget.item == null ? 'Kirim Laporan' : 'Simpan Perubahan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statusOption({
    required String title,
    required ItemStatus status,
    required Color color,
    required IconData icon,
  }) {
    final selected = _selectedStatus == status;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = status;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.10) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
