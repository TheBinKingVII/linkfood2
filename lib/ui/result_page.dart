import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linkfood/controller/home_controller.dart';
import 'package:linkfood/controller/image_classification_provider.dart';
import 'package:linkfood/widget/classification_item.dart';
import 'package:linkfood/ui/meal_detail_page.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Result Page'),
      ),
      body: SafeArea(child: const _ResultBody()),
    );
  }
}

class _ResultBody extends StatefulWidget {
  const _ResultBody();

  @override
  State<_ResultBody> createState() => _ResultBodyState();
}

class _ResultBodyState extends State<_ResultBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final file = context.read<HomeController>().displayImageFile;
      if (file != null) {
        context.read<ImageClassificationViewmodel>().runFileClassification(
          file,
        );
      }
      // Keep only classification; detail page will fetch MealDB when navigated
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final classifications = context
        .watch<ImageClassificationViewmodel>()
        .classifications;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Expanded(
          child: Center(
            child: controller.displayImageFile != null
                ? Image.file(
                    controller.displayImageFile as File,
                    fit: BoxFit.cover,
                  )
                : const Icon(Icons.image, size: 100),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: classifications.isEmpty
              ? const ClassificatioinItemShimmer()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Builder(
                      builder: (context) {
                        final top = classifications.entries.first;
                        return ClassificatioinItem(
                          item: top.key,
                          value: "${(top.value * 100).toStringAsFixed(2)}%",
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () {
                        final top = classifications.entries.first;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MealDetailPage(mealName: top.key),
                          ),
                        );
                      },
                      child: const Text('Lihat Detail Makanan'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
