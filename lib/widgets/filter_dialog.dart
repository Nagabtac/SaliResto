import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';

class FilterDialog extends StatefulWidget {
  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late double _maxDistance;
  late String? _selectedCuisine;
  late bool _openNowOnly;

  @override
  void initState() {
    super.initState();
    final provider = context.read<RestaurantProvider>();
    _maxDistance = provider.maxDistance;
    _selectedCuisine = provider.cuisineFilter;
    _openNowOnly = provider.openNowOnly;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: EdgeInsets.all(16),
          height: 400,
          child: Column(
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
                        _maxDistance = 0; // Set to "none"
                        _selectedCuisine = null;
                        _openNowOnly = false;
                      });
                    },
                    child: Text('Clear All'),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Distance Filter
              Text(
                'Maximum Distance: ${_getDistanceLabel(_maxDistance)}',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              Slider(
                value: _maxDistance,
                min: 0,
                max: 5000,
                divisions: 10,
                onChanged: (value) {
                  setState(() {
                    _maxDistance = value;
                  });
                },
              ),
              SizedBox(height: 16),

              // Cuisine Filter
              Text(
                'Cuisine Type',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Container(
                width: double.infinity,
                child: DropdownButton<String?>(
                  value: _selectedCuisine,
                  hint: Text('All Cuisines'),
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Cuisines'),
                    ),
                    ...provider.availableCuisines.map((cuisine) {
                      return DropdownMenuItem<String>(
                        value: cuisine,
                        child: Text(cuisine),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCuisine = value;
                    });
                  },
                ),
              ),
              SizedBox(height: 16),

              // Open Now Filter
              CheckboxListTile(
                title: Text('Open Now Only'),
                value: _openNowOnly,
                onChanged: (value) {
                  setState(() {
                    _openNowOnly = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),

              Spacer(),

              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    provider.setMaxDistance(_maxDistance);
                    provider.setCuisineFilter(_selectedCuisine);
                    provider.setOpenNowFilter(_openNowOnly);
                    Navigator.pop(context);
                  },
                  child: Text('Apply Filters'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDistanceLabel(double distance) {
    if (distance == 0) {
      return 'No limit';
    }
    return '${(distance / 1000).toStringAsFixed(1)} km';
  }
}