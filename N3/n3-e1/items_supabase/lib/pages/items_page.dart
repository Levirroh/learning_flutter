import 'package:flutter/material.dart';
import 'package:items_supabase/models/item.dart';
import 'package:items_supabase/pages/new_item_page.dart';
import 'package:items_supabase/services/item_service.dart';
import 'package:items_supabase/widgets/evento_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key, required this.email});
  final String email;

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  List<Item> items = [];
  final supabase = Supabase.instance.client;
  final _itemService = ItemService();
  bool _isLoading = false;
  bool _isBusy = false;
  String? _error;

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
    if (_isLoading || _isBusy) return;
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
        () => _error = 'Não foi possível carregar os itens. Verifique a conexão e as permissões.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addItem() => _openForm();
  Future<void> _editItem(Item item) => _openForm(item);

  Future<void> _openForm([Item? item]) async {
    if (_isBusy || _isLoading) return;
    setState(() => _isBusy = true);
    final savedItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute<Item>(
        builder: (_) => ItemFormPageState(item: item, isEdit: item != null),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (savedItem == null) return;
      if (item == null) {
        items.insert(0, savedItem);
      } else {
        final index = items.indexWhere((row) => row.id == savedItem.id);
        if (index != -1) items[index] = savedItem;
      }
    });
    if (savedItem != null) {
      _mostrarMensagem(
        '${savedItem.name} ${item == null ? 'cadastrado' : 'atualizado'}.',
      );
    }
  }

  Future<void> _deleteItem(Item item) async {
    if (_isBusy || _isLoading) return;
    setState(() => _isBusy = true);
    try {
      await _itemService.deleteItem(item);
      if (!mounted) return;
      setState(() => items.removeWhere((row) => row.id == item.id));
      _mostrarMensagem('${item.name} excluído.');
    } catch (error) {
      if (!mounted) return;
      _mostrarMensagem(
        'Não foi possível excluir o item. Verifique a conexão e as permissões.',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _sair() async {
    if (_isBusy || _isLoading) return;
    setState(() => _isBusy = true);
    try {
      await supabase.auth.signOut();
    } catch (error) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível sair. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _isLoading || _isBusy;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de itens'),
        actions: [
          IconButton(
            onPressed: disabled ? null : _loadItems,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
          IconButton(
            onPressed: disabled ? null : _sair,
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: disabled ? null : _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Novo item'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (disabled) const LinearProgressIndicator(),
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
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        _isLoading
                            ? 'Carregando itens...'
                            : _error == null
                            ? 'Nenhum item cadastrado.'
                            : '',
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
                      itemCount: items.length,
                      itemBuilder: (context, index) => ItemCard(
                        item: items[index],
                        isLoading: disabled,
                        onEdit: () => _editItem(items[index]),
                        onDelete: () => _deleteItem(items[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
