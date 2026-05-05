import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService _service = ProductService();
  late Future<List<Product>> _productsFuture;
  final List<Product> _localProducts = [];
  final Set<int> _deletedProductIds = {};

  @override
  void initState() {
    super.initState();
    _productsFuture = _service.fetchProducts();
  }

  Future<void> _reloadProducts() async {
    setState(() {
      _productsFuture = _service.fetchProducts();
    });
  }

  Future<void> _openForm({Product? product}) async {
    final Product? result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );

    if (result == null) {
      return;
    }

    try {
      if (product == null) {
        final created = await _service.addProduct(result);
        setState(() {
          _deletedProductIds.remove(created.id);
          _localProducts.insert(
            0,
            created.copyWith(
              id: created.id ?? DateTime.now().millisecondsSinceEpoch,
            ),
          );
        });
      } else {
        final updated = await _service.updateProduct(result);
        setState(() {
          if (updated.id != null) {
            _deletedProductIds.remove(updated.id);
          }
          final index =
              _localProducts.indexWhere((item) => item.id == updated.id);
          if (index >= 0) {
            _localProducts[index] = updated;
          } else {
            _localProducts.insert(0, updated);
          }
        });
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            product == null
                ? 'Produto cadastrado com sucesso'
                : 'Produto atualizado com sucesso',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _deleteProduct(Product product) async {
    try {
      await _service.deleteProduct('${product.id}');

      setState(() {
        _localProducts.removeWhere((item) => item.id == product.id);
        if (product.id != null) {
          _deletedProductIds.add(product.id!);
        }
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto removido com sucesso')),
      );
      await _reloadProducts();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir produto'),
        content: Text('Deseja excluir "${product.nome}"?'),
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

    if (confirm == true) {
      await _deleteProduct(product);
    }
  }

  List<Product> _mergeProducts(List<Product> apiProducts) {
    final Map<int, Product> merged = {
      for (final product in apiProducts)
        if (product.id != null && !_deletedProductIds.contains(product.id))
          product.id!: product,
    };

    for (final product in _localProducts) {
      if (product.id != null && !_deletedProductIds.contains(product.id)) {
        merged[product.id!] = product;
      }
    }

    return merged.values.toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD de Produtos'),
        actions: [
          IconButton(
            onPressed: _reloadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Nao foi possivel carregar os produtos.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _reloadProducts,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final products = _mergeProducts(snapshot.data ?? []);

          if (products.isEmpty) {
            return const Center(child: Text('Nenhum produto encontrado.'));
          }

          return RefreshIndicator(
            onRefresh: _reloadProducts,
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                  onEdit: () => _openForm(product: product),
                  onDelete: () => _confirmDelete(product),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
