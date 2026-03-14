  import 'package:flutter/material.dart';
  import 'data/study_tips_data.dart';
  import 'models/study_tip.dart';

  class StudyPage extends StatefulWidget {
    const StudyPage({super.key});

    @override
    State<StudyPage> createState() => _StudyPageState();
  }

  class _StudyPageState extends State<StudyPage> {
    @override
    Widget build(BuildContext context) {
      final tips = [...StudyTipsData.allTips];
      tips.sort((a, b) {
        if (a.isFavorite == b.isFavorite) return 0;
        return a.isFavorite ? -1 : 1; // favorites first
      });


      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tips.length,
        itemBuilder: (context, index) {
          final tip = tips[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(tip.title),
              subtitle: Text(tip.description),
              trailing: IconButton(
                icon: Icon(
                  tip.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: tip.isFavorite ? Colors.red : null,
                ),
                onPressed: () {
                  setState(() {
                    tip.isFavorite = !tip.isFavorite;
                  });
                },
              ),

              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(tip.title),
                    content: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tip.fullContent),
                          const SizedBox(height: 12),
                          const Text(
                            'Steps:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          ...tip.steps.map((s) => Text('• $s')),
                          const SizedBox(height: 12),
                          const Text(
                            'Scientific basis:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(tip.scientificBasis),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      );
    }
  }
