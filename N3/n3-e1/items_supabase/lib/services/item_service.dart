import 'package:items_supabase/models/item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ItemService {
  final supabase = Supabase.instance.client;

  String get _userId {
    final user = supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('Entre novamente na sua conta.');
    }
    return user.id;
  }

  Future<List<Item>> loadItems() async {
    final response = await supabase
        .from('items')
        .select('id, name, user_id, created_at')
        .eq('user_id', _userId)
        .order('created_at', ascending: false);
    return response.map((row) => Item.fromJson(row)).toList();
  }

  Future<Item> addItem(String name) async {
    final response = await supabase
        .from('items')
        .insert({'name': name.trim(), 'user_id': _userId})
        .select()
        .single();
    return Item.fromJson(response);
  }

  Future<Item> updateItem(Item item, String name) async {
    final response = await supabase
        .from('items')
        .update({'name': name.trim()})
        .eq('id', item.id)
        .eq('user_id', _userId)
        .select()
        .single();
    return Item.fromJson(response);
  }

  Future<void> deleteItem(Item item) async {
    final response = await supabase
        .from('items')
        .delete()
        .eq('id', item.id)
        .eq('user_id', _userId)
        .select('id');
    if (response.isEmpty) {
      throw StateError('Item não encontrado ou sem permissão para excluir.');
    }
  }
}
