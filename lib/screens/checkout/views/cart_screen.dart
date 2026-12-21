import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/services/cart_service.dart';
import 'package:shop/services/store_config_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<CartItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = CartService.fetch();
  }

  void _reload() => setState(() => _future = CartService.fetch());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CartItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('تعذر تحميل السلة\n${snapshot.error}',
                textAlign: TextAlign.center),
          );
        }

        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Text('السلة فارغة'));
        }

        final total = items.fold<double>(
          0,
          (sum, item) => sum + item.price * item.quantity,
        );

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(defaultPadding),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.title),
                    subtitle: Text(
                      '${StoreConfigService.current.currency} ${item.price.toStringAsFixed(2)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () async {
                            await CartService.setQuantity(
                              item.productId,
                              item.quantity - 1,
                            );
                            _reload();
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${item.quantity}'),
                        IconButton(
                          onPressed: () async {
                            await CartService.setQuantity(
                              item.productId,
                              item.quantity + 1,
                            );
                            _reload();
                          },
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'الإجمالي: ${StoreConfigService.current.currency} ${total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: defaultPadding),
                  ElevatedButton(
                    onPressed: () async {
                      try {
                        await CartService.checkout();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم إنشاء الطلب')),
                        );
                        _reload();
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString())),
                        );
                      }
                    },
                    child: const Text('إتمام الطلب'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
