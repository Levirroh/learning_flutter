import 'package:flutter/material.dart';
import 'package:items_supabase/models/item.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.isLoading = false,
  });

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  final Item item;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Column(
          mainAxisSize: .min,
          children: <Widget>[
            ListTile(leading: const Icon(Icons.album), title: Text(item.name)),
            Row(
              mainAxisAlignment: .end,
              children: <Widget>[
                TextButton(
                  onPressed: isLoading ? null : onEdit,
                  child: const Text('Editar'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: isLoading ? null : onDelete,
                  child: const Text('Excluir'),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
