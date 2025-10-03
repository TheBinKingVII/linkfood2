import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linkfood/controller/home_controller.dart';
import 'package:linkfood/controller/image_classification_provider.dart';
import 'package:linkfood/controller/meal_controller.dart';
import 'package:linkfood/service/image_classification_service.dart';
import 'package:linkfood/service/api/api_services.dart';
import 'package:linkfood/ui/home_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => HomeController()),
        Provider(create: (context) => ImageClassificationService()),
        ChangeNotifierProvider(
          create: (context) => ImageClassificationViewmodel(
            context.read<ImageClassificationService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MealController(ApiServices()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
