// lib/widgets/custom_searchable_dropdown.dart
import 'package:flutter/material.dart';

// This is our custom replacement for the DropdownSearch package.
class CustomSearchableDropdown extends StatelessWidget {
  final String label;
  final List<String> items;
  final String? selectedValue;
  final ValueChanged<String?> onChanged;

  const CustomSearchableDropdown({
    super.key,
    required this.label,
    required this.items,
    this.selectedValue,
    required this.onChanged,
  });

  // This function is called when the user taps the field.
  void _showSearchableModal(BuildContext context) {
    // It opens a pop-up from the bottom of the screen.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to take up more screen height
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7, // Start at 70% of the screen height
          maxChildSize: 0.9, // Can be dragged up to 90%
          expand: false,
          builder: (_, scrollController) {
            // The content of the pop-up is our searchable list widget.
            return _SearchableList(
              title: 'Select $label',
              items: items,
              onItemSelected: (item) {
                // When an item is tapped, call the onChanged function and close the pop-up.
                onChanged(item);
                Navigator.of(context).pop();
              },
              scrollController: scrollController,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // This is the widget that looks like a text field.
    return TextFormField(
      // We use a controller to display the selected value.
      controller: TextEditingController(text: selectedValue ?? ''),
      readOnly: true, // Prevents the user from typing directly into it.
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        suffixIcon: const Icon(Icons.arrow_drop_down), // The dropdown arrow
      ),
      onTap: () {
        // When tapped, show the searchable pop-up, but only if there are items to show.
        if (items.isNotEmpty) {
          _showSearchableModal(context);
        } else {
          // If the items list is empty (e.g., for cities before a country is chosen), show a message.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a country first.')),
          );
        }
      },
    );
  }
}

// This is the private widget that contains the actual search bar and list.
class _SearchableList extends StatefulWidget {
  final String title;
  final List<String> items;
  final ValueChanged<String> onItemSelected;
  final ScrollController scrollController;

  const _SearchableList({
    required this.title,
    required this.items,
    required this.onItemSelected,
    required this.scrollController,
  });

  @override
  State<_SearchableList> createState() => _SearchableListState();
}

class _SearchableListState extends State<_SearchableList> {
  List<String> _filteredItems = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    // Add a listener to the search controller to filter the list as the user types.
    _searchController.addListener(() {
      _filterItems();
    });
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = widget.items.where((item) {
        return item.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // The search text field
          TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search...',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              // Add a clear button to the search field
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => _searchController.clear(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // The scrollable list of results
          Expanded(
            child: ListView.builder(
              controller: widget.scrollController,
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return ListTile(
                  title: Text(item),
                  onTap: () {
                    // When an item is tapped, call the callback function.
                    widget.onItemSelected(item);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}