import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/cart/widgets/cart_bottom_banner.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/models/product_model.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  Future<void> _openSortDialog(
    BuildContext context,
    ProductViewModel viewModel,
  ) async {
    final option = await showDialog<ProductSortOption>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Ordenar produtos'),
          children: [
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(dialogContext, ProductSortOption.nameAscending),
              child: const Text('Nome (crescente)'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                dialogContext,
                ProductSortOption.nameDescending,
              ),
              child: const Text('Nome (decrescente)'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                dialogContext,
                ProductSortOption.priceAscending,
              ),
              child: const Text('Preço (crescente)'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                dialogContext,
                ProductSortOption.priceDescending,
              ),
              child: const Text('Preço (decrescente)'),
            ),
          ],
        );
      },
    );

    // Ao fechar o diálogo sem escolher uma opção, a ordem atual é mantida.
    if (option != null) {
      viewModel.applySort(option);
    }
  }

  void _addToCart(BuildContext context, CartViewModel cartViewModel, ProductModel product) {
    cartViewModel.addToCart(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} adicionado ao carrinho.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _toggleFavorite(
    BuildContext context,
    ProductViewModel productViewModel,
    ProductModel product,
  ) {
    final action = product.isFavorite
        ? 'removido dos favoritos'
        : 'adicionado aos favoritos';
    productViewModel.toggleFavorite(product.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} $action.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final productViewModel = context.watch<ProductViewModel>();
    final cartViewModel = context.read<CartViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _openSortDialog(context, productViewModel),
            tooltip: 'Ordenar produtos',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/products/form'),
            tooltip: 'Adicionar produto',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros de categoria (chips horizontais)
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              itemCount: productViewModel.categories.length,
              itemBuilder: (context, index) {
                final category = productViewModel.categories[index];
                final isSelected = productViewModel.currentCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      productViewModel.filterByCategory(category);
                    },
                  ),
                );
              },
            ),
          ),
          // Catálogo em grade
          Expanded(
            child: productViewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : productViewModel.products.isEmpty
                ? const Center(child: Text('Nenhum produto cadastrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12.0),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisExtent: 320,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: productViewModel.products.length,
                    itemBuilder: (context, index) {
                      final product = productViewModel.products[index];
                      return _ProductCard(
                        product: product,
                        onToggleFavorite: () =>
                            _toggleFavorite(context, productViewModel, product),
                        onAddToCart: () =>
                            _addToCart(context, cartViewModel, product),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CartBottomBanner(),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  const _ProductCard({
    required this.product,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFavorite = product.isFavorite;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _ProductImage(imageUrl: product.imageUrl)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 0.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  product.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  CurrencyHelper.format(product.price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: isFavorite
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : null,
                  ),
                  onPressed: onToggleFavorite,
                ),
                IconButton(
                  tooltip: 'Adicionar ao carrinho',
                  icon: Icon(
                    Icons.add_shopping_cart,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: onAddToCart,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;

  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return const _ImagePlaceholder();
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 6.0),
          Text(
            'Imagem indisponível',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
