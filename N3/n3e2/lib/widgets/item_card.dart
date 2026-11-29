import 'package:material_ui/material_ui.dart';
import 'package:n3e2/models/item.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.isLoading = false,
  });

  final Item item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.music_note_outlined),
            title: Text(item.name),
            subtitle: Text('${item.category} · ${item.status}'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(item.description),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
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
    );
  }
}
