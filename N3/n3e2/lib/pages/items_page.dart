import 'package:material_ui/material_ui.dart';
import 'package:n3e2/models/item.dart';
import 'package:n3e2/pages/new_item_page.dart';
import 'package:n3e2/services/item_service.dart';
import 'package:n3e2/widgets/item_card.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key, this.service});
  final ItemService? service;

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  List<Item> items = [];
  late final _itemService = widget.service ?? ItemService.instance;
  bool _isLoading = false;
  bool _isBusy = false;
  bool _isDeleting = false;
  String? _error;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _loadItems() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _itemService.loadItems();
      if (!mounted) return;
      setState(() => items = response);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = 'Não foi possível carregar as músicas do dispositivo.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openForm([Item? item]) async {
    if (_isBusy || _isLoading) return;
    setState(() => _isBusy = true);
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ItemFormPageState(
          item: item,
          isEdit: item != null,
          service: _itemService,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (saved == true) {
      await _loadItems();
      if (!mounted) return;
      _mostrarMensagem(
        item == null ? 'Música cadastrada.' : 'Música atualizada.',
      );
    }
  }

  Future<void> _deleteItem(Item item) async {
    if (_isBusy || _isLoading) return;
    setState(() => _isBusy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir música?'),
        content: Text('Deseja excluir "${item.name}" da coleção?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _isBusy = false);
      return;
    }
    try {
      setState(() => _isDeleting = true);
      await _itemService.deleteItem(item.id!);
      if (!mounted) return;
      await _loadItems();
      if (!mounted) return;
      _mostrarMensagem('Música excluída.');
    } catch (error) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível excluir a música. Tente novamente.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _isLoading || _isBusy;
    final filtered = items
        .where(
          (item) =>
              item.name.toLowerCase().contains(_search.toLowerCase().trim()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Coleção'),
        actions: [
          IconButton(
            onPressed: disabled ? null : _loadItems,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: disabled ? null : () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nova música'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading || _isDeleting) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: TextField(
                key: const Key('search'),
                enabled: !disabled,
                decoration: const InputDecoration(
                  labelText: 'Pesquisar por nome',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(_error!),
                    TextButton(
                      onPressed: disabled ? null : _loadItems,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? const SizedBox.shrink()
                  : filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          items.isEmpty
                              ? 'Nenhuma música cadastrada.\nToque em Nova música para começar.'
                              : 'Nenhuma música encontrada.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => ItemCard(
                        item: filtered[index],
                        isLoading: disabled,
                        onEdit: () => _openForm(filtered[index]),
                        onDelete: () => _deleteItem(filtered[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
