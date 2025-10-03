import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linkfood/controller/meal_controller.dart';
import 'package:linkfood/models/meal_model.dart';

class MealDetailPage extends StatefulWidget {
  final String mealName;
  const MealDetailPage({super.key, required this.mealName});

  @override
  State<MealDetailPage> createState() => _MealDetailPageState();
}

class _MealDetailPageState extends State<MealDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<MealController>().fetchByName(widget.mealName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mealState = context.watch<MealController>();
    return Scaffold(
      appBar: AppBar(title: Text('Detail: ${widget.mealName}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: mealState.loading
            ? const Center(child: CircularProgressIndicator())
            : mealState.error != null
            ? Center(
                child: Text(
                  mealState.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              )
            : mealState.meal != null
            ? _MealDetail(meal: mealState.meal!)
            : const Center(child: Text('No data')),
      ),
    );
  }
}

class _MealDetail extends StatelessWidget {
  final Meal meal;
  const _MealDetail({required this.meal});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(meal.strMeal, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Image.network(meal.strMealThumb, height: 200, fit: BoxFit.cover),
          const SizedBox(height: 12),
          Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          ...meal.ingredients.entries
              .map((e) => Text('- ${e.key}: ${e.value ?? ''}'))
              .toList(),
          const SizedBox(height: 12),
          Text('Instructions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(meal.strInstructions),
        ],
      ),
    );
  }
}
