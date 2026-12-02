import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../data/dummy_items.dart';

class ItemProvider extends ChangeNotifier {
  final List<ItemModel> _items = List.from(dummyItems);
  final Set<String> _favoriteIds = {};
  final Set<String> _myReportIds = {};

  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _selectedStatus = 'Semua';

  int _nextId = 6;

  List<ItemModel> get filteredItems {
    return _items.where((item) {
      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          item.name.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;

      final matchesStatus =
          _selectedStatus == 'Semua' ||
          (_selectedStatus == 'Hilang' && item.status == ItemStatus.lost) ||
          (_selectedStatus == 'Ditemukan' && item.status == ItemStatus.found);

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  List<ItemModel> get favoriteItems {
    return _items.where((item) => _favoriteIds.contains(item.id)).toList();
  }

  List<ItemModel> get myReports {
    return _items.where((item) => _myReportIds.contains(item.id)).toList();
  }

  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;

  bool isFavorite(String id) {
    return _favoriteIds.contains(id);
  }

  bool isMyReport(String id) {
    return _myReportIds.contains(id);
  }

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }

    notifyListeners();
  }

  void addReport({
    required String name,
    required String category,
    required String location,
    required String date,
    required String description,
    required ItemStatus status,
  }) {
    final newId = (_nextId++).toString();

    final newItem = ItemModel(
      id: newId,
      name: name,
      category: category,
      location: location,
      date: date,
      description: description,
      status: status,
      reporter: 'Pengguna',
      imageUrl: '',
    );

    _items.insert(0, newItem);
    _myReportIds.add(newId);

    _searchQuery = '';
    _selectedCategory = 'Semua';
    _selectedStatus = 'Semua';

    notifyListeners();
  }

  bool updateReport({
    required String id,
    required String name,
    required String category,
    required String location,
    required String date,
    required String description,
    required ItemStatus status,
  }) {
    if (!_myReportIds.contains(id)) {
      return false;
    }

    final index = _items.indexWhere((item) => item.id == id);

    if (index == -1) {
      return false;
    }

    final oldItem = _items[index];

    _items[index] = ItemModel(
      id: oldItem.id,
      name: name,
      category: category,
      location: location,
      date: date,
      description: description,
      status: status,
      reporter: oldItem.reporter,
      imageUrl: oldItem.imageUrl,
    );

    notifyListeners();
    return true;
  }

  bool deleteReport(String id) {
    if (!_myReportIds.contains(id)) {
      return false;
    }

    _items.removeWhere((item) => item.id == id);
    _myReportIds.remove(id);
    _favoriteIds.remove(id);

    notifyListeners();
    return true;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategory(String value) {
    _selectedCategory = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _selectedStatus = value;
    notifyListeners();
  }
}
