import 'package:flutter/material.dart';
import '../core/models/catalog_data.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import 'gallery_screen.dart';

class CategoryScreen extends StatelessWidget {
  final AppState state;
  final StickerCategory category;
  final VoidCallback onCustomize;

  const CategoryScreen({
    super.key,
    required this.state,
    required this.category,
    required this.onCustomize,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: GridView.builder(
        padding: const EdgeInsets.all(AppTokens.s16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 120,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: category.items.length,
        itemBuilder: (context, i) {
          final asset = category.items[i];
          return StickerTile(
            state: state,
            assetPath: asset,
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (ctx) => StickerPreviewSheet(
                  state: state,
                  assetPath: asset,
                  onCustomize: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                    onCustomize();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
