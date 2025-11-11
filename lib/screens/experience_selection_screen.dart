import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/experience_model.dart';
import '../providers.dart';
import 'question_screen.dart';

class ExperienceSelectionScreen extends ConsumerWidget {
  const ExperienceSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final experiencesAsync = ref.watch(experiencesProvider);

    return Scaffold(
      appBar: AppBar(title: Center(child: const Text('Select Experiences'))),
      body: experiencesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Failed to load experiences: $e')),
        data: (experiences) {
          final selected = ref.watch(selectedIdsProvider);
          final text = ref.watch(selectionTextProvider);
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  "What kind of hotspots do you want to host?",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: .78,
                  ),
                  itemCount: experiences.length,
                  itemBuilder: (context, i) {
                    final e = experiences[i];
                    final isSelected = selected.contains(e.id);
                    return GestureDetector(
                      onTap: () {
                        final list = [...selected];
                        if (isSelected) {
                          list.remove(e.id);
                        } else {
                          list.add(e.id);
                        }
                        ref.read(selectedIdsProvider.notifier).state = list;
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            children: [
                              ColorFiltered(
                                colorFilter: isSelected
                                    ? const ColorFilter.mode(Colors.transparent, BlendMode.srcOver)
                                    : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
                                child: CachedNetworkImage(
                                  imageUrl: e.imageUrl,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  placeholder: (c, _) => const Center(child: CircularProgressIndicator()),
                                  errorWidget: (c, _, __) => Container(
                                    color: const Color(0xFF1B171B),
                                    child: const Center(child: Icon(Icons.broken_image, size: 36)),
                                  ),
                                ),
                              ),

                              // bottom label
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  color: Colors.black.withOpacity(0.55),
                                  child: Text(
                                    e.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                              ),

                              // Selected tick
                              if (isSelected)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.green[600],
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check, size: 18, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Description textfield
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 250,
                  decoration: const InputDecoration(
                    hintText: 'Tell us about your experience...',
                  ),
                  onChanged: (v) => ref.read(selectionTextProvider.notifier).state = v,
                ),
              ),

              // Next button
              // Padding(
              //   padding: const EdgeInsets.only(bottom: 18),
              //   child: ElevatedButton(
              //     onPressed: ref.watch(selectedIdsProvider).isEmpty
              //         ? null
              //         : () {
              //       Navigator.push(
              //         context,
              //         MaterialPageRoute(builder: (_) => const QuestionScreen()),
              //       );
              //     },
              //     style: ElevatedButton.styleFrom(
              //       padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
              //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              //       backgroundColor: Colors.deepPurpleAccent,
              //     ),
              //     child: const Text('Next'),
              //   ),
              // ),
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: GestureDetector(
                  onTap: ref.watch(selectedIdsProvider).isEmpty
                      ? null
                      : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuestionScreen()),
                    );
                  },
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: ref.watch(selectedIdsProvider).isEmpty ? 0.45 : 1,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.black, // ✅ Black button
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35), // ✅ Soft black shadow
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white, // ✅ White text
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )

            ],
          );
        },
      ),
    );
  }
}


