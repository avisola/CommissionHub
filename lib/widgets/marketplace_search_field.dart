import 'package:material_ui/material_ui.dart';

class MarketplaceSearchField extends StatefulWidget {
  final String query;
  final ValueChanged<String> onChanged;

  const MarketplaceSearchField({
    super.key,
    required this.query,
    required this.onChanged,
  });

  @override
  State<MarketplaceSearchField> createState() => _MarketplaceSearchFieldState();
}

class _MarketplaceSearchFieldState extends State<MarketplaceSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant MarketplaceSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && _controller.text != widget.query) {
      _controller.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: 'Search gigs, skills, or campus...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: widget.query.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                },
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
