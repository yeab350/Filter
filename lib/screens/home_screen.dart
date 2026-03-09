import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/csv_service.dart';

enum FilterType { nameSearch, city, country, minFollowers, birthYear, sex }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _minBirthYear = 1990;

  final CsvService _csvService = CsvService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minFollowersController = TextEditingController();

  List<User> _allUsers = [];
  List<User> _filteredUsers = [];

  FilterType _activeFilter = FilterType.nameSearch;
  String _selectedCity = 'All';
  String _selectedCountry = 'All';
  String _selectedBirthYear = 'All';
  String _selectedSex = 'All';

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minFollowersController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _csvService.loadUsersFromAssets('assets/users.csv');
      setState(() {
        _allUsers = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _errorMessage = 'Failed to load CSV: $error';
        _isLoading = false;
      });
    }
  }

  List<String> get _cityOptions {
    final values = _allUsers
        .map((u) => u.cityTitle)
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All', ...values];
  }

  List<String> get _countryOptions {
    final values = _allUsers
        .map((u) => u.countryTitle)
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All', ...values];
  }

  List<String> get _birthYearOptions {
    final maxYear = DateTime.now().year - 18;
    if (maxYear < _minBirthYear) {
      return const ['All'];
    }

    final years = List<String>.generate(
      maxYear - _minBirthYear + 1,
      (index) => (_minBirthYear + index).toString(),
    );

    return ['All', ...years];
  }

  List<String> get _sexOptions {
    final hasMale = _allUsers.any((u) => u.sex == 1);
    final hasFemale = _allUsers.any((u) => u.sex == 2);

    final values = <String>['All'];
    if (hasMale) {
      values.add('Male');
    }
    if (hasFemale) {
      values.add('Female');
    }
    return values;
  }

  String _filterLabel(FilterType type) {
    switch (type) {
      case FilterType.nameSearch:
        return 'Name search';
      case FilterType.city:
        return 'City';
      case FilterType.country:
        return 'Country';
      case FilterType.minFollowers:
        return 'Min Followers';
      case FilterType.birthYear:
        return 'Birth Year';
      case FilterType.sex:
        return 'Sex';
    }
  }

  bool get _hasActiveFilterValue {
    switch (_activeFilter) {
      case FilterType.nameSearch:
        return _searchController.text.trim().isNotEmpty;
      case FilterType.city:
        return _selectedCity != 'All';
      case FilterType.country:
        return _selectedCountry != 'All';
      case FilterType.minFollowers:
        return _minFollowersController.text.trim().isNotEmpty;
      case FilterType.birthYear:
        return _selectedBirthYear != 'All';
      case FilterType.sex:
        return _selectedSex != 'All';
    }
  }

  void _clearAllFilterInputs() {
    _searchController.clear();
    _minFollowersController.clear();
    _selectedCity = 'All';
    _selectedCountry = 'All';
    _selectedBirthYear = 'All';
    _selectedSex = 'All';
  }

  void _onFilterTypeChanged(FilterType? value) {
    if (value == null) {
      return;
    }

    setState(() {
      _activeFilter = value;
      _clearAllFilterInputs();
    });

    _applyFilters();
  }

  void _clearFilters() {
    setState(() {
      _activeFilter = FilterType.nameSearch;
      _clearAllFilterInputs();
    });

    _applyFilters();
  }

  void _applyFilters() {
    final text = _searchController.text.trim().toLowerCase();
    final minFollowers = int.tryParse(_minFollowersController.text.trim());

    final filtered = _allUsers.where((user) {
      switch (_activeFilter) {
        case FilterType.nameSearch:
          if (text.isEmpty) {
            return true;
          }
          return user.firstName.toLowerCase().contains(text) ||
              user.lastName.toLowerCase().contains(text);
        case FilterType.city:
          return _selectedCity == 'All' || user.cityTitle == _selectedCity;
        case FilterType.country:
          return _selectedCountry == 'All' ||
              user.countryTitle == _selectedCountry;
        case FilterType.minFollowers:
          return minFollowers == null || user.followersCount >= minFollowers;
        case FilterType.birthYear:
          if (_selectedBirthYear == 'All') {
            return true;
          }

          final maxYear = DateTime.now().year - 18;
          final selectedYear = int.tryParse(_selectedBirthYear);
          final validRange = selectedYear != null &&
              selectedYear >= _minBirthYear &&
              selectedYear <= maxYear;

          return validRange && user.byear?.toString() == _selectedBirthYear;
        case FilterType.sex:
          if (_selectedSex == 'All') {
            return true;
          }
          final value = _selectedSex == 'Male' ? 1 : 2;
          return user.sex == value;
      }
    }).toList();

    setState(() {
      _filteredUsers = filtered;
    });
  }

  Widget _buildFilterInput() {
    switch (_activeFilter) {
      case FilterType.nameSearch:
        return TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Search first or last name',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _applyFilters(),
        );
      case FilterType.city:
        return DropdownButtonFormField<String>(
          initialValue: _selectedCity,
          key: ValueKey('city-$_selectedCity'),
          decoration: const InputDecoration(
            labelText: 'City',
            border: OutlineInputBorder(),
          ),
          items: _cityOptions
              .map((value) => DropdownMenuItem(value: value, child: Text(value)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedCity = value ?? 'All';
            });
            _applyFilters();
          },
        );
      case FilterType.country:
        return DropdownButtonFormField<String>(
          initialValue: _selectedCountry,
          key: ValueKey('country-$_selectedCountry'),
          decoration: const InputDecoration(
            labelText: 'Country',
            border: OutlineInputBorder(),
          ),
          items: _countryOptions
              .map((value) => DropdownMenuItem(value: value, child: Text(value)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedCountry = value ?? 'All';
            });
            _applyFilters();
          },
        );
      case FilterType.minFollowers:
        return TextField(
          controller: _minFollowersController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Minimum followers',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _applyFilters(),
        );
      case FilterType.birthYear:
        return DropdownButtonFormField<String>(
          initialValue: _selectedBirthYear,
          key: ValueKey('birth-year-$_selectedBirthYear'),
          decoration: const InputDecoration(
            labelText: 'Birth Year (1990 to 18+ only)',
            border: OutlineInputBorder(),
          ),
          items: _birthYearOptions
              .map((value) => DropdownMenuItem(value: value, child: Text(value)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedBirthYear = value ?? 'All';
            });
            _applyFilters();
          },
        );
      case FilterType.sex:
        return DropdownButtonFormField<String>(
          initialValue: _selectedSex,
          key: ValueKey('sex-$_selectedSex'),
          decoration: const InputDecoration(
            labelText: 'Sex',
            border: OutlineInputBorder(),
          ),
          items: _sexOptions
              .map((value) => DropdownMenuItem(value: value, child: Text(value)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedSex = value ?? 'All';
            });
            _applyFilters();
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Filter')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_errorMessage!),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<FilterType>(
              initialValue: _activeFilter,
              key: ValueKey('filter-type-${_activeFilter.name}'),
              decoration: const InputDecoration(
                labelText: 'Filter by',
                border: OutlineInputBorder(),
              ),
              items: FilterType.values
                  .map(
                    (type) => DropdownMenuItem<FilterType>(
                      value: type,
                      child: Text(_filterLabel(type)),
                    ),
                  )
                  .toList(),
              onChanged: _onFilterTypeChanged,
            ),
            const SizedBox(height: 10),
            _buildFilterInput(),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Results: ${_filteredUsers.length}'),
                const Spacer(),
                if (_hasActiveFilterValue)
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear filters'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _filteredUsers.isEmpty
                  ? const Center(child: Text('No users found.'))
                  : ListView.builder(
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        final fullName =
                            '${user.firstName} ${user.lastName}'.trim();

                        return Card(
                          child: ListTile(
                            title: Text(fullName.isEmpty ? '-' : fullName),
                            subtitle: Text(
                              'City: ${user.cityTitle.isEmpty ? '-' : user.cityTitle}\n'
                              'Country: ${user.countryTitle.isEmpty ? '-' : user.countryTitle}\n'
                              'Birth Year: ${user.byear?.toString() ?? '-'}',
                            ),
                            isThreeLine: true,
                            trailing: Text('F: ${user.followersCount}'),
                          ),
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
