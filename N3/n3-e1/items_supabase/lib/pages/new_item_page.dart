import 'package:flutter/material.dart';
import 'package:items_supabase/models/item.dart';
import 'package:items_supabase/services/item_service.dart';

class ItemFormPageState extends StatefulWidget {
  const ItemFormPageState({super.key, this.item, required this.isEdit});

  final Item? item;
  final bool isEdit;

  @override
  State<ItemFormPageState> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPageState> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  Item? get item => widget.item;
  bool get isEdit => widget.isEdit;

  final _itemService = ItemService();

  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = item?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando || !_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      final savedItem = isEdit
          ? await _itemService.updateItem(item!, _nameController.text)
          : await _itemService.addItem(_nameController.text);
      if (!mounted) return;
      Navigator.pop(context, savedItem);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível salvar o item. Verifique a conexão e as permissões.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Editar Item' : 'Adicionar Item')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_salvando) const LinearProgressIndicator(),
                if (_salvando) const SizedBox(height: 16),
                TextFormField(
                  enabled: !_salvando,
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe o nome.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: const Icon(Icons.save),
                  label: Text(isEdit ? 'Atualizar item' : 'Salvar item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
