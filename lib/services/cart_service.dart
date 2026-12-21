import 'package:supabase_flutter/supabase_flutter.dart';

class CartItem {
  final String id;
  final String productId;
  final String title;
  final String imageUrl;
  final double price;
  final int quantity;

  CartItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    final product = map['products'] as Map<String, dynamic>;
    return CartItem(
      id: map['id'].toString(),
      productId: map['product_id'].toString(),
      title: product['title'] as String,
      imageUrl: (product['image_url'] as String?) ?? '',
      price: (product['price'] as num).toDouble(),
      quantity: (map['quantity'] as num).toInt(),
    );
  }
}

class CartService {
  static SupabaseClient get _client => Supabase.instance.client;
  static String get _userId => _client.auth.currentUser!.id;

  static Future<List<CartItem>> fetch() async {
    final rows = await _client
        .from('cart_items')
        .select('id, product_id, quantity, products(title, image_url, price)')
        .eq('user_id', _userId)
        .order('created_at');
    return rows.map<CartItem>((row) => CartItem.fromMap(row)).toList();
  }

  static Future<void> setQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await _client
          .from('cart_items')
          .delete()
          .eq('user_id', _userId)
          .eq('product_id', productId);
      return;
    }

    await _client.from('cart_items').upsert(
      {
        'user_id': _userId,
        'product_id': productId,
        'quantity': quantity,
      },
      onConflict: 'user_id,product_id',
    );
  }

  static Future<void> checkout() async {
    final items = await fetch();
    if (items.isEmpty) throw Exception('السلة فارغة');

    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );

    final order = await _client
        .from('orders')
        .insert({'user_id': _userId, 'total': total, 'status': 'pending'})
        .select()
        .single();

    await _client.from('order_items').insert(
          items
              .map(
                (item) => {
                  'order_id': order['id'],
                  'product_id': item.productId,
                  'quantity': item.quantity,
                  'unit_price': item.price,
                },
              )
              .toList(),
        );

    await _client.from('cart_items').delete().eq('user_id', _userId);
  }
}
