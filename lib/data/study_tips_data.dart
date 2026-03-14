import '../models/study_tip.dart';

class StudyTipsData {
  static final List<StudyTip> allTips = [
    StudyTip(
      id: '1',
      title: 'Pomodoro Technique',
      category: 'Technique',
      description: '25 min focused study + 5 min break',
      fullContent:
      'The Pomodoro Technique breaks your study into focused intervals (usually 25 minutes) followed by short breaks. This prevents burnout and maintains concentration.',
      steps: [
        'Set timer for 25 minutes',
        'Study with complete focus (no distractions)',
        'When timer rings, take 5-minute break',
        'After 4 cycles, take 15-30 min long break',
        'Repeat',
      ],
      scientificBasis:
      'Research shows human attention span peaks at 25 minutes. Regular breaks prevent mental fatigue and improve retention by 25-30%.',
      difficulty: 1,
      duration: '25 min cycles',
    ),
    StudyTip(
      id: '2',
      title: 'Spaced Repetition',
      category: 'Memory',
      description: 'Review material at increasing intervals',
      fullContent:
      'Spaced repetition optimizes memory by reviewing material right before you\'re about to forget it. This is scientifically proven to be more effective than cramming.',
      steps: [
        'Learn new concept',
        'Review after 1 day',
        'Review after 3 days',
        'Review after 1 week',
        'Review after 1 month',
      ],
      scientificBasis:
      'Based on Ebbinghaus Forgetting Curve. Spacing repetitions increases long-term retention by 80% compared to massed practice.',
      difficulty: 2,
      duration: 'Over weeks',
    ),
    StudyTip(
      id: '3',
      title: 'Active Recall',
      category: 'Memory',
      description: 'Test yourself instead of re-reading',
      fullContent:
      'Rather than passively re-reading notes, actively retrieve information from memory by testing yourself. This strengthens neural connections.',
      steps: [
        'Read/learn material once',
        'Close the book/notes',
        'Write down everything you remember',
        'Check what you missed',
        'Review only the missed parts',
      ],
      scientificBasis:
      'Brain science shows active retrieval creates stronger memories than passive review. 50% better long-term retention with active recall.',
      difficulty: 2,
      duration: '10-15 min per session',
    ),
    StudyTip(
      id: '4',
      title: 'Feynman Technique',
      category: 'Understanding',
      description: 'Explain concepts in simple terms',
      fullContent:
      'The Feynman Technique forces deep understanding by explaining concepts in simple, everyday language. If you can\'t explain it simply, you don\'t understand it.',
      steps: [
        'Choose a concept you want to learn',
        'Explain it in simple language (as if teaching a child)',
        'Identify gaps in your explanation',
        'Go back to the source and fill those gaps',
        'Simplify your explanation further',
      ],
      scientificBasis:
      'Elaboration increases understanding and retention. Teaching others requires deeper processing than passive learning.',
      difficulty: 3,
      duration: '20-30 min',
    ),
    StudyTip(
      id: '5',
      title: 'The Loci Method (Memory Palace)',
      category: 'Memory',
      description: 'Use visualization and locations to remember',
      fullContent:
      'Associate information with specific locations in a familiar place (your home). This ancient technique is remarkably effective for memorization.',
      steps: [
        'Choose a familiar location (your home)',
        'Mentally walk through each room',
        'Associate each piece of information with a specific location',
        'When you need to recall, mentally walk through again',
      ],
      scientificBasis:
      'Visual and spatial memory are among the strongest types of memory. Studies show 65% better recall with method of loci vs. rote memorization.',
      difficulty: 3,
      duration: 'Initial setup: 15 min',
    ),
    StudyTip(
      id: '6',
      title: 'Interleaving vs Blocking',
      category: 'Technique',
      description: 'Mix up subjects instead of studying one at a time',
      fullContent:
      'Instead of studying all Math problems, then all Physics, study a mix of both. This is harder but leads to better long-term learning.',
      steps: [
        'Create a mixed problem set from multiple topics',
        'Study problems in random order',
        'Don\'t group similar problems together',
        'This forces your brain to discriminate between concepts',
      ],
      scientificBasis:
      'Interleaving increases transfer learning by 43%. Brain has to work harder, leading to better discrimination and retention.',
      difficulty: 3,
      duration: 'Ongoing strategy',
    ),
    StudyTip(
      id: '7',
      title: 'Take Handwritten Notes',
      category: 'Productivity',
      description: 'Write notes by hand, not laptop',
      fullContent:
      'Handwritten notes force you to summarize information, improving comprehension. Typing notes leads to mindless transcription.',
      steps: [
        'Use pen and paper during lectures/reading',
        'Don\'t try to write everything',
        'Summarize key points',
        'Review and reorganize after class',
      ],
      scientificBasis:
      'Handwriting activates more brain regions than typing. Students who handwrite score 23% higher on conceptual questions.',
      difficulty: 1,
      duration: 'During study sessions',
    ),
    StudyTip(
      id: '8',
      title: 'Teach Someone Else',
      category: 'Understanding',
      description: 'Explain what you learned to a friend',
      fullContent:
      'Teaching forces you to organize knowledge clearly and identify gaps. If you can teach it, you really understand it.',
      steps: [
        'Study a topic thoroughly',
        'Find a friend/study buddy',
        'Explain the topic in your own words',
        'Answer their questions',
        'Fill in knowledge gaps',
      ],
      scientificBasis:
      'Elaborative rehearsal through teaching increases retention by 90% and forces deeper processing.',
      difficulty: 2,
      duration: '20-30 min per session',
    ),
    StudyTip(
      id: '9',
      title: 'Pre-study Activation',
      category: 'Focus',
      description: 'Review what you know before learning new material',
      fullContent:
      'Before studying new material, spend 5 minutes reviewing related concepts you already know. This primes your brain for new learning.',
      steps: [
        'Before starting, review previous related topics (5 min)',
        'Make connections to what you already know',
        'Ask questions you want answered',
        'Then begin new material',
      ],
      scientificBasis:
      'Activating prior knowledge creates neural hooks for new information. 30% better retention when priming is used.',
      difficulty: 1,
      duration: '5 min prep',
    ),
    StudyTip(
      id: '10',
      title: 'Practice Problems & Testing Effect',
      category: 'Technique',
      description: 'Do practice problems instead of passive reading',
      fullContent:
      'Solving problems is far more effective than re-reading material. The struggle of problem-solving builds stronger memories.',
      steps: [
        'After learning a concept, immediately solve problems',
        'Start with guided examples',
        'Move to practice problems',
        'Attempt harder problems without solutions',
        'Review mistakes carefully',
      ],
      scientificBasis:
      'Testing effect shows retrieval practice boosts retention by 50% more than re-studying. Difficulty matters - harder practice = stronger learning.',
      difficulty: 2,
      duration: '30-60 min',
    ),
    StudyTip(
      id: '11',
      title: 'Environment Optimization',
      category: 'Productivity',
      description: 'Create a distraction-free study space',
      fullContent:
      'Your study environment dramatically affects concentration. A quiet, organized space reduces distractions and improves focus.',
      steps: [
        'Choose a quiet location',
        'Remove phone or use app blockers (Forest, Freedom)',
        'Ensure good lighting',
        'Keep temperature comfortable (18-21°C optimal)',
        'Use white noise if needed',
      ],
      scientificBasis:
      'Environmental factors affect focus. Distractions reduce learning efficiency by 40%. Cold temperatures boost alertness by 15%.',
      difficulty: 1,
      duration: 'One-time setup',
    ),
    StudyTip(
      id: '12',
      title: 'Sleep Before Exams',
      category: 'Health',
      description: 'Good sleep consolidates memories and sharpens focus',
      fullContent:
      'Sleep is when memories are consolidated and transferred to long-term storage. An all-nighter destroys performance.',
      steps: [
        'Maintain 7-9 hours sleep nightly',
        'Go to bed by 11 PM',
        'On exam day, get full 8 hours',
        'Don\'t cram the night before',
        'Light breakfast 2 hours before exam',
      ],
      scientificBasis:
      'Sleep deprivation reduces cognitive performance by 30-40%. REM sleep is crucial for memory consolidation (70-90 min cycles).',
      difficulty: 1,
      duration: 'Every night',
    ),
    StudyTip(
      id: '13',
      title: 'Exercise Boosts Learning',
      category: 'Health',
      description: 'Physical exercise improves memory and focus',
      fullContent:
      'Exercise increases blood flow to the brain, promoting neurogenesis (new brain cells) and improving cognitive function.',
      steps: [
        'Exercise 30 min daily',
        'Best timing: 1-2 hours before study session',
        'Any aerobic exercise works (running, cycling, sports)',
        'Even 10 min walk boosts focus for 2+ hours',
      ],
      scientificBasis:
      'Aerobic exercise increases BDNF (brain-derived neurotrophic factor), boosting memory by 20-30%. Timing matters - pre-study exercise is optimal.',
      difficulty: 1,
      duration: '30 min daily',
    ),
    StudyTip(
      id: '14',
      title: 'The 80/20 Rule',
      category: 'Productivity',
      description: 'Focus on 20% of material that gives 80% of results',
      fullContent:
      'Not all study material is equally important. Identify the 20% of concepts that appear in 80% of exam questions and prioritize those.',
      steps: [
        'Look at past exams or syllabus',
        'Identify recurring themes/concepts',
        'Prioritize high-impact topics',
        'Study those deeply first',
        'Cover remaining material after',
      ],
      scientificBasis:
      'Pareto principle shows that 20% of effort produces 80% of results. Strategic focus saves time and improves scores.',
      difficulty: 2,
      duration: 'Planning: 30 min',
    ),
    StudyTip(
      id: '15',
      title: 'Minimize Cognitive Load',
      category: 'Focus',
      description: 'Study one thing at a time; avoid multitasking',
      fullContent:
      'Multitasking kills learning. Each switch costs your brain time and energy to refocus. Deep focus on one thing is far more efficient.',
      steps: [
        'Choose one subject/topic',
        'Study for Pomodoro cycle (25 min)',
        'Don\'t check phone/email',
        'Close all tabs except what\'s needed',
        'One break activity (not another task)',
      ],
      scientificBasis:
      'Multitasking reduces efficiency by 40%. Task-switching takes 15+ minutes to regain full focus. Single-tasking is 2-3x more productive.',
      difficulty: 1,
      duration: 'Ongoing',
    ),
  ];

  static List<StudyTip> getTipsByCategory(String category) {
    return allTips.where((tip) => tip.category == category).toList();
  }

  static List<String> getCategories() {
    return allTips.map((tip) => tip.category).toSet().toList();
  }
}
