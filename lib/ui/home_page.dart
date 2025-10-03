import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linkfood/ui/camera_stream_page.dart';
import 'package:linkfood/controller/home_controller.dart';
import 'package:linkfood/controller/image_classification_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Food Recognizer App'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: const _HomeBody(),
        ),
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  late final readViewModel = context.read<ImageClassificationViewmodel>();

  @override
  void dispose() {
    Future.microtask(() async => await readViewModel.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (controller.displayImageFile != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      controller.displayImageFile!,
                      width: 240,
                      height: 240,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  const Icon(Icons.image, size: 100),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: () => controller.pickFromGallery(),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Pick Gallery'),
                    ),
                    FilledButton.icon(
                      onPressed: () => controller.pickFromCamera(),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Use Camera'),
                    ),
                    FilledButton.icon(
                      onPressed: controller.pickedImage != null
                          ? () => controller.cropPickedImage()
                          : null,
                      icon: const Icon(Icons.crop),
                      label: const Text('Crop'),
                    ),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CameraStreamPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.videocam),
                      label: const Text('Camera Stream'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        FilledButton.tonal(
          onPressed: () {
            context.read<HomeController>().goToResultPage(context);
          },
          child: const Text("Analyze"),
        ),
      ],
    );
  }
}
