import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';

class FilterDialog extends StatefulWidget {
  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late String _selectedCategory;
  late String _selectedMunicipality;
  List<String> _categories = [];
  List<String> _municipalities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<RestaurantProvider>();
    _selectedCategory = provider.categoryFilter;
    _selectedMunicipality = provider.municipalityFilter;
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    final provider = context.read<RestaurantProvider>();
    final categories = await provider.getCategories();
    final municipalities = await provider.getMunicipalities();
    
    setState(() {
      _categories = categories;
      _municipalities = municipalities;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: EdgeInsets.all(16),
          height: 400,
          child: _isLoading
              ? Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filters',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = 'All';
                              _selectedMunicipality = 'All';
                            });
                          },
                          child: Text('Clear All'),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),

                    // Category Filter
                    Text(
                      'Category',
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        underline: SizedBox(),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value ?? 'All';
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 24),

                    // Municipality Filter
                    Text(
                      'Municipality',
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedMunicipality,
                        isExpanded: true,
                        underline: SizedBox(),
                        items: _municipalities.map((municipality) {
                          return DropdownMenuItem<String>(
                            value: municipality,
                            child: Text(municipality),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedMunicipality = value ?? 'All';
                          });
                        },
                      ),
                    ),

                    Spacer(),

                    // Apply Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () async {
                          await provider.setCategoryFilter(_selectedCategory);
                          await provider.setMunicipalityFilter(_selectedMunicipality);
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Apply Filters',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}