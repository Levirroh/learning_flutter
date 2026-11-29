import 'package:material_ui/material_ui.dart';
import 'package:n3e2/models/item.dart';
import 'package:n3e2/services/item_service.dart';

class ItemFormPageState extends StatefulWidget {
  const ItemFormPageState({
    super.key,
    this.item,
    required this.isEdit,
    this.service,
  });
  final Item? item;
  final bool isEdit;
  final ItemService? service;

  @override
  State<ItemFormPageState> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPageState> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final _itemService = widget.service ?? ItemService.instance;
  String _status = Item.statuses.first;
  bool _salvando = false;
  bool get isEdit => widget.isEdit;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController.text = item?.name ?? '';
    _categoryController.text = item?.category ?? '';
    _descriptionController.text = item?.description ?? '';
    _status = item?.status ?? Item.statuses.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validarCampo(String? value) {
    if (value == null || value.trim().isEmpty) return 'Preencha este campo.';
    return null;
  }

  Future<void> _salvar() async {
    if (_salvando || !_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final item = Item(
      id: widget.item?.id,
      name: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _status,
    );
    try {
      if (isEdit) {
        await _itemService.updateItem(item);
      } else {
        await _itemService.addItem(item);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível salvar a música no dispositivo. Tente novamente.',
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
        appBar: AppBar(
          title: Text(isEdit ? 'Editar música' : 'Adicionar música'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_salvando) const LinearProgressIndicator(),
                if (_salvando) const SizedBox(height: 16),
                TextFormField(
                  key: const Key('name'),
                  controller: _nameController,
                  enabled: !_salvando,
                  validator: _validarCampo,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nome da música',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('category'),
                  controller: _categoryController,
                  enabled: !_salvando,
                  validator: _validarCampo,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    hintText: 'Rock, MPB, pop...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('description'),
                  controller: _descriptionController,
                  enabled: !_salvando,
                  validator: _validarCampo,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    hintText: 'Artista, álbum ou uma observação',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: Item.statuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: _salvando
                      ? null
                      : (value) => setState(() => _status = value!),
                  validator: (value) =>
                      value == null ? 'Selecione o status.' : null,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: const Icon(Icons.save),
                  label: Text(isEdit ? 'Atualizar música' : 'Salvar música'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
