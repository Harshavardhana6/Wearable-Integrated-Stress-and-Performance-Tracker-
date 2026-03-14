import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:async';
import 'package:flip_panel_plus/flip_panel_plus.dart';
import 'dart:math';
import 'stress_screen.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

// add this for Study tab content
import 'study_page.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Stress App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    CalendarPage(),
    PomodoroPage(),
    StressScreen(), // <--- use the new one
    StudyPage(),
    TodoPage(),
    MotivationPage(),
  ];

  final List<String> _titles = const [
    'Calendar',
    'Pomodoro',
    'Stress',
    'Study',
    'To-Do',
    'Motivation',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: 'Pomodoro',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.self_improvement),
            label: 'Stress',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'Study',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box),
            label: 'To-Do',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Motivation',
          ),
        ],
      ),
    );
  }
}

///
///
///
///
/// 1. CALENDAR PAGE (simple for now)
///
///
///

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Color color;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.color,
  });
}

enum CalendarViewMode { month, day }

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  CalendarViewMode _viewMode = CalendarViewMode.month;

  final Map<DateTime, List<CalendarEvent>> _events = {};

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    final key = _dateOnly(day);
    final list = _events[key] ?? [];
    list.sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return list;
  }

  /// Guarantee end > start by at least 1 minute
  TimeOfDay _ensureValidEnd(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    if (endMinutes <= startMinutes) {
      final newTotal = startMinutes + 60; // default +1 hour
      final h = (newTotal ~/ 60) % 24;
      final m = newTotal % 60;
      return TimeOfDay(hour: h, minute: m);
    }
    return end;
  }

  Future<CalendarEvent?> _showEventDialog({
    CalendarEvent? existing,
    TimeOfDay? defaultStart,
  }) async {
    final editing = existing != null;

    final titleController =
    TextEditingController(text: existing?.title ?? '');
    final descriptionController =
    TextEditingController(text: existing?.description ?? '');

    TimeOfDay startTime =
        existing?.startTime ?? defaultStart ?? const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = existing?.endTime ??
        TimeOfDay(hour: (startTime.hour + 1) % 24, minute: startTime.minute);

    Color selectedColor = existing?.color ?? Colors.blue;

    Future<TimeOfDay?> pickTime(TimeOfDay initial) async {
      return showTimePicker(
        context: context,
        initialTime: initial,
      );
    }

    return showDialog<CalendarEvent>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(editing ? 'Edit Event' : 'Add Event'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Start time'),
                              TextButton(
                                onPressed: () async {
                                  final picked = await pickTime(startTime);
                                  if (picked != null) {
                                    setDialogState(() {
                                      startTime = picked;
                                      endTime = _ensureValidEnd(startTime, endTime);
                                    });
                                  }
                                },
                                child: Text(startTime.format(context)),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('End time'),
                              TextButton(
                                onPressed: () async {
                                  final picked = await pickTime(endTime);
                                  if (picked != null) {
                                    setDialogState(() {
                                      endTime = _ensureValidEnd(startTime, picked);
                                    });
                                  }
                                },
                                child: Text(endTime.format(context)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Color:'),
                        const SizedBox(width: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            Colors.blue,
                            Colors.green,
                            Colors.red,
                            Colors.purple,
                            Colors.orange,
                            Colors.teal,
                          ]
                              .map(
                                (c) => GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  selectedColor = c;
                                });
                              },
                              child: CircleAvatar(
                                backgroundColor: c,
                                child: selectedColor == c
                                    ? const Icon(Icons.check,
                                    color: Colors.white)
                                    : null,
                              ),
                            ),
                          )
                              .toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    final fixedEnd = _ensureValidEnd(startTime, endTime);
                    Navigator.of(context).pop(
                      CalendarEvent(
                        id: existing?.id ?? UniqueKey().toString(),
                        title: title,
                        description: descriptionController.text.trim(),
                        startTime: startTime,
                        endTime: fixedEnd,
                        color: selectedColor,
                      ),
                    );
                  },
                  child: Text(editing ? 'Save' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _addEventMonthView() async {
    final result = await _showEventDialog(
      defaultStart: const TimeOfDay(hour: 9, minute: 0),
    );
    if (result == null) return;

    final key = _dateOnly(_selectedDay);
    setState(() {
      _events.putIfAbsent(key, () => []);
      _events[key]!.add(result);
    });
  }

  Future<void> _addEventAtHour(int hour) async {
    final defaultStart = TimeOfDay(hour: hour, minute: 0);
    final result = await _showEventDialog(defaultStart: defaultStart);
    if (result == null) return;
    final key = _dateOnly(_selectedDay);
    setState(() {
      _events.putIfAbsent(key, () => []);
      _events[key]!.add(result);
    });
  }

  void _editEvent(CalendarEvent event) async {
    final key = _dateOnly(_selectedDay);
    final list = _events[key];
    if (list == null) return;
    final index = list.indexWhere((e) => e.id == event.id);
    if (index == -1) return;

    final updated = await _showEventDialog(existing: event);
    if (updated == null) return;

    setState(() {
      _events[key]![index] = updated;
    });
  }

  void _deleteEvent(CalendarEvent event) {
    final key = _dateOnly(_selectedDay);
    final list = _events[key];
    if (list == null) return;
    setState(() {
      list.removeWhere((e) => e.id == event.id);
      if (list.isEmpty) {
        _events.remove(key);
      }
    });
  }

  Widget _buildTopModeToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('Month'),
          selected: _viewMode == CalendarViewMode.month,
          onSelected: (val) {
            if (val) {
              setState(() {
                _viewMode = CalendarViewMode.month;
              });
            }
          },
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: const Text('Day'),
          selected: _viewMode == CalendarViewMode.day,
          onSelected: (val) {
            if (val) {
              setState(() {
                _viewMode = CalendarViewMode.day;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildMonthView() {
    final events = _getEventsForDay(_selectedDay);
    return Column(
      children: [
        _buildTopModeToggle(),
        TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2035, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) {
            return isSameDay(_selectedDay, day);
          },
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            });
          },
          calendarFormat: CalendarFormat.month,
          eventLoader: _getEventsForDay,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: events.isEmpty
              ? const Center(child: Text('No events for this day'))
              : ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: event.color,
                  ),
                  title: Text(event.title),
                  subtitle: Text(
                    '${event.startTime.format(context)} - ${event.endTime.format(context)}'
                        '\n${event.description}',
                  ),
                  isThreeLine: true,
                  onTap: () {
                    _editEvent(event);
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteEvent(event),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: _addEventMonthView,
            icon: const Icon(Icons.add),
            label: const Text('Add Event for Selected Day'),
          ),
        ),
      ],
    );
  }

  Widget _buildDaySelectorRow() {
    final start = _selectedDay.subtract(const Duration(days: 3));
    final days = List.generate(7, (i) => start.add(Duration(days: i)));

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        itemBuilder: (context, index) {
          final d = days[index];
          final isSelected = _dateOnly(d) == _dateOnly(_selectedDay);
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDay = d;
                _focusedDay = d;
              });
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                    [d.weekday % 7],
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatHour12(int hour) {
    final isPM = hour >= 12;
    int h = hour % 12;
    if (h == 0) h = 12;
    final suffix = isPM ? 'PM' : 'AM';
    return '$h $suffix';
  }

  Widget _buildDayView() {
    final events = _getEventsForDay(_selectedDay);

    String weekdayName(int w) =>
        ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'][w - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTopModeToggle(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
          child: Text(
            '${weekdayName(_selectedDay.weekday)}, '
                '${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        _buildDaySelectorRow(),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: 24, // all 24 hours, labels in 12h
            itemBuilder: (context, hour) {
              final hourEvents = events.where((e) {
                final startTotal = e.startTime.hour * 60 + e.startTime.minute;
                final endTotal = e.endTime.hour * 60 + e.endTime.minute;
                final thisStart = hour * 60;
                final thisEnd = (hour + 1) * 60;
                return startTotal < thisEnd && endTotal > thisStart;
              }).toList();
              final hourLabel = _formatHour12(hour);

              return GestureDetector(
                onTap: () => _addEventAtHour(hour),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  height: 56,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          hourLabel,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Stack(
                          children: hourEvents.map((event) {
                            return Positioned.fill(
                              child: GestureDetector(
                                onTap: () async {
                                  final action = await showModalBottomSheet<String>(
                                    context: context,
                                    builder: (ctx) {
                                      return SafeArea(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ListTile(
                                              leading: const Icon(Icons.edit),
                                              title: const Text('Edit'),
                                              onTap: () =>
                                                  Navigator.of(ctx).pop('edit'),
                                            ),
                                            ListTile(
                                              leading: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              title: const Text('Delete'),
                                              onTap: () =>
                                                  Navigator.of(ctx).pop('delete'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );

                                  if (action == 'edit') {
                                    _editEvent(event);
                                  } else if (action == 'delete') {
                                    _deleteEvent(event);
                                  }
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 2),
                                  decoration: BoxDecoration(
                                    color: event.color.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  child: Text(
                                    '${event.title} '
                                        '(${event.startTime.format(context)} - ${event.endTime.format(context)})',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_viewMode == CalendarViewMode.month) {
      return _buildMonthView();
    } else {
      return _buildDayView();
    }
  }
}

///
///
///
///
/// 2. POMODORO PAGE (placeholder)
///
///
///

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

enum PomodoroMode { pomodoro, shortBreak, longBreak }

class _PomodoroPageState extends State<PomodoroPage> {
  // CONFIG (editable via settings dialog)
  int pomodoroMinutes = 25;
  int shortBreakMinutes = 5;
  int longBreakMinutes = 15;
  int longBreakInterval = 4; // number of Pomodoro+Short pairs before long break

  PomodoroMode _currentMode = PomodoroMode.pomodoro;
  int _remainingSeconds = 0;
  bool _isRunning = false;

  // counts how many (Pomodoro + Short break) pairs finished since last long break
  int _pairsCompleted = 0;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _setMode(PomodoroMode.pomodoro, autoStart: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setMode(PomodoroMode mode, {bool autoStart = false}) {
    _timer?.cancel();
    setState(() {
      _currentMode = mode;
      _remainingSeconds = _durationForMode(mode) * 60;
      _isRunning = false;
    });
    if (autoStart) {
      _startTimer();
    }
  }

  int _durationForMode(PomodoroMode mode) {
    switch (mode) {
      case PomodoroMode.pomodoro:
        return pomodoroMinutes;
      case PomodoroMode.shortBreak:
        return shortBreakMinutes;
      case PomodoroMode.longBreak:
        return longBreakMinutes;
    }
  }

  String _modeLabel(PomodoroMode mode) {
    switch (mode) {
      case PomodoroMode.pomodoro:
        return 'Pomodoro';
      case PomodoroMode.shortBreak:
        return 'Short Break';
      case PomodoroMode.longBreak:
        return 'Long Break';
    }
  }

  void _startTimer() {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        _handleTimerFinish();
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _durationForMode(_currentMode) * 60;
    });
  }

  void _handleTimerFinish() {
    _timer?.cancel();

    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
    });

    // Special case: interval = 1 -> just one Pomodoro, then stop & reset
    if (longBreakInterval <= 1) {
      if (_currentMode == PomodoroMode.pomodoro) {
        // Pomodoro finished once: reset everything and stop
        _pairsCompleted = 0;
        _setMode(PomodoroMode.pomodoro, autoStart: false);
      } else {
        // If user manually used Short/Long, always go back to idle Pomodoro
        _pairsCompleted = 0;
        _setMode(PomodoroMode.pomodoro, autoStart: false);
      }
      return;
    }

    // Normal case: longBreakInterval >= 2
    // Flow:
    // P -> S (auto)
    // each time S ends: pairsCompleted++
    // if pairsCompleted == longBreakInterval -> L (auto), then after L -> P (auto) and reset pairs
    if (_currentMode == PomodoroMode.pomodoro) {
      // end of Pomodoro -> Short break, auto-start
      _setMode(PomodoroMode.shortBreak, autoStart: true);
    } else if (_currentMode == PomodoroMode.shortBreak) {
      // one Pomodoro+Short pair completed
      _pairsCompleted++;
      if (_pairsCompleted >= longBreakInterval) {
        // time for a long break, auto-start
        _setMode(PomodoroMode.longBreak, autoStart: true);
      } else {
        // back to Pomodoro, auto-start
        _setMode(PomodoroMode.pomodoro, autoStart: true);
      }
    } else if (_currentMode == PomodoroMode.longBreak) {
      // long break finished: reset pair count and go to Pomodoro, auto-start
      _pairsCompleted = 0;
      _setMode(PomodoroMode.pomodoro, autoStart: true);
    }
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _onManualTabSelected(PomodoroMode mode) {
    // User manually switches tab: stop timer and reset for that mode (not auto-start)
    _setMode(mode, autoStart: false);
  }

  Future<void> _openSettings() async {
    final pomodoroController =
    TextEditingController(text: pomodoroMinutes.toString());
    final shortController =
    TextEditingController(text: shortBreakMinutes.toString());
    final longController =
    TextEditingController(text: longBreakMinutes.toString());
    final intervalController =
    TextEditingController(text: longBreakInterval.toString());

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pomodoro Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pomodoroController,
                  decoration: const InputDecoration(
                    labelText: 'Pomodoro (minutes)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: shortController,
                  decoration: const InputDecoration(
                    labelText: 'Short break (minutes)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: longController,
                  decoration: const InputDecoration(
                    labelText: 'Long break (minutes)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: intervalController,
                  decoration: const InputDecoration(
                    labelText: 'Long break interval (pairs)',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final p = int.tryParse(pomodoroController.text) ?? pomodoroMinutes;
      final s = int.tryParse(shortController.text) ?? shortBreakMinutes;
      final l = int.tryParse(longController.text) ?? longBreakMinutes;
      final i = int.tryParse(intervalController.text) ?? longBreakInterval;

      setState(() {
        pomodoroMinutes = p > 0 ? p : pomodoroMinutes;
        shortBreakMinutes = s >= 0 ? s : shortBreakMinutes;
        longBreakMinutes = l > 0 ? l : longBreakMinutes;
        longBreakInterval = i > 0 ? i : longBreakInterval;
        _pairsCompleted = 0;
        _setMode(_currentMode, autoStart: false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLabel = _modeLabel(_currentMode);
    final timeText = _formatTime(_remainingSeconds);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Settings icon
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: _openSettings,
                tooltip: 'Pomodoro settings',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Mode tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Pomodoro'),
                selected: _currentMode == PomodoroMode.pomodoro,
                onSelected: (_) => _onManualTabSelected(PomodoroMode.pomodoro),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Short Break'),
                selected: _currentMode == PomodoroMode.shortBreak,
                onSelected: (_) => _onManualTabSelected(PomodoroMode.shortBreak),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Long Break'),
                selected: _currentMode == PomodoroMode.longBreak,
                onSelected: (_) => _onManualTabSelected(PomodoroMode.longBreak),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            currentLabel,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          // SIMPLE TEXT TIMER
          Text(
            timeText,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          // Start / Pause / Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _isRunning ? null : _startTimer,
                child: const Text('Start'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _isRunning ? _pauseTimer : null,
                child: const Text('Pause'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _resetTimer,
                child: const Text('Reset'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            'Pairs completed: $_pairsCompleted / $longBreakInterval',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),

          const SizedBox(height: 12),

          const Text(
            'Small, timed sessions done daily beat long, unfocused marathons.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

///
///
///
///
/// 3. STRESS SURVEY + TIPS
///
///
///

class StressPage extends StatefulWidget {
  const StressPage({super.key});

  @override
  State<StressPage> createState() => _StressPageState();
}

class StressEntry {
  final DateTime timestamp;
  final int level; // 1-5
  final String note;

  StressEntry({
    required this.timestamp,
    required this.level,
    required this.note,
  });
}

class _HistoryPoint {
  final String label;
  final double value; // 0-1

  _HistoryPoint({required this.label, required this.value});
}

class _StressPageState extends State<StressPage> {
  // ---------- MODEL / JSON-SIMULATED DATA ----------

  List<double> _last10Minutes = []; // per-minute avg, 0-1
  double _currentAvg = 0.0;
  String _currentLevel = 'Low';
  String _currentTip = 'Loading...';

  List<_HistoryPoint> _daily = [];
  List<_HistoryPoint> _weekly = [];
  List<_HistoryPoint> _monthly = [];
  String _historyRange = 'Day'; // Day | Week | Month

  // ---------- MANUAL CHECK-IN DATA ----------

  int _currentLevelSlider = 3; // 1-5
  String _currentNote = '';
  final List<StressEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadFakeModelData();
    _loadFakeHistoryData();
  }

  // Simulated “current summary” JSON (minutes + current_avg + level + tip)
  void _loadFakeModelData() {
    _last10Minutes = [
      0.10, 0.15, 0.05, 0.18, 0.11,
      0.12, 0.10, 0.13, 0.11, 0.15,
    ];
    _currentAvg = _last10Minutes.last;
    final (lvl, tip) = _levelAndTip(_currentAvg);
    _currentLevel = lvl;
    _currentTip = tip;
  }

  // Simulated history JSON (daily/weekly/monthly)
  void _loadFakeHistoryData() {
    final now = DateTime.now();

    _daily = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      final v = 0.2 + 0.3 * sin(i.toDouble());
      return _HistoryPoint(
        label: '${date.day}/${date.month}',
        value: v.clamp(0.0, 1.0),
      );
    });

    _weekly = List.generate(4, (i) {
      final v = 0.3 + 0.2 * cos(i.toDouble());
      return _HistoryPoint(
        label: 'W${i + 1}',
        value: v.clamp(0.0, 1.0),
      );
    });

    _monthly = [
      _HistoryPoint(label: 'Jul', value: 0.40),
      _HistoryPoint(label: 'Aug', value: 0.32),
      _HistoryPoint(label: 'Sep', value: 0.55),
    ];
  }

  // ---------- STRESS LEVEL + TIP (FROM CURRENT AVG) ----------

  (String, String) _levelAndTip(double avgStress) {
    if (avgStress < 0.3) {
      return (
      'Low',
      'You seem relaxed. Keep following your routine and good habits.'
      );
    } else if (avgStress < 0.7) {
      return (
      'Moderate',
      'Your stress is moderate. A short walk, stretching, or a 5-minute break could help.'
      );
    } else {
      return (
      'High',
      'High stress detected. Try deep breathing, a brief pause, or re-check your task load.'
      );
    }
  }

  Color _levelColorFromAvg(double avgStress) {
    if (avgStress < 0.3) {
      return Colors.green;
    } else if (avgStress < 0.7) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  // ---------- MANUAL CHECK-IN HELPERS ----------

  String _manualLevelLabel(int level) {
    switch (level) {
      case 1:
        return 'Very low';
      case 2:
        return 'Low';
      case 3:
        return 'Medium';
      case 4:
        return 'High';
      case 5:
        return 'Very high';
      default:
        return 'Unknown';
    }
  }

  Color _manualLevelColor(int level) {
    switch (level) {
      case 1:
        return Colors.green.shade200;
      case 2:
        return Colors.green;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _saveEntry() {
    final entry = StressEntry(
      timestamp: DateTime.now(),
      level: _currentLevelSlider,
      note: _currentNote.trim(),
    );
    setState(() {
      _entries.insert(0, entry);
      _currentNote = '';
    });
  }

  List<StressEntry> get _todayEntries {
    final now = DateTime.now();
    return _entries.where((e) {
      return e.timestamp.year == now.year &&
          e.timestamp.month == now.month &&
          e.timestamp.day == now.day;
    }).toList();
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final lastManualEntry = _entries.isNotEmpty ? _entries.first : null;
    final currentPercent = (_currentAvg * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. MODEL-BASED CURRENT STRESS
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Model-estimated stress (last minute)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _levelColorFromAvg(_currentAvg).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_currentLevel ($currentPercent%)',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _levelColorFromAvg(_currentAvg),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentTip,
                          style: TextStyle(color: Colors.grey.shade800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.self_improvement, size: 32),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 2. LAST 10 MINUTES GRAPH
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Last 10 minutes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: _last10Minutes.isEmpty
                  ? const Center(
                child: Text('No recent data'),
              )
                  : Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children:
                List.generate(_last10Minutes.length, (index) {
                  final v = _last10Minutes[index];
                  final h = v * 100; // bar height
                  return Expanded(
                    child: Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Container(
                        height: max(4, h),
                        decoration: BoxDecoration(
                          color:
                          _levelColorFromAvg(v).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 16),

            // 3. HISTORY: DAY / WEEK / MONTH
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                ToggleButtons(
                  borderRadius: BorderRadius.circular(8),
                  isSelected: [
                    _historyRange == 'Day',
                    _historyRange == 'Week',
                    _historyRange == 'Month',
                  ],
                  onPressed: (index) {
                    setState(() {
                      if (index == 0) _historyRange = 'Day';
                      if (index == 1) _historyRange = 'Week';
                      if (index == 2) _historyRange = 'Month';
                    });
                  },
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Day'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Week'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Month'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            SizedBox(
              height: 120,
              child: _buildHistoryChart(),
            ),

            const Divider(height: 32),

            // 4. MANUAL CHECK-IN
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Manual check-in',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: lastManualEntry != null
                    ? _manualLevelColor(lastManualEntry.level)
                    .withOpacity(0.15)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: lastManualEntry == null
                  ? const Text('No manual check-in yet today.')
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _manualLevelLabel(lastManualEntry.level),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _manualLevelColor(
                              lastManualEntry.level),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last logged: ' +
                            TimeOfDay.fromDateTime(
                                lastManualEntry.timestamp)
                                .format(context),
                        style: TextStyle(
                            color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _currentLevelSlider.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: _manualLevelLabel(_currentLevelSlider),
                    onChanged: (value) {
                      setState(() {
                        _currentLevelSlider = value.round();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _manualLevelLabel(_currentLevelSlider),
                  style: TextStyle(
                    color: _manualLevelColor(_currentLevelSlider),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            TextField(
              decoration: const InputDecoration(
                labelText: 'What\'s on your mind? (optional)',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: 3,
              onChanged: (text) {
                _currentNote = text;
              },
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: _saveEntry,
                child: const Text('Log stress'),
              ),
            ),

            const SizedBox(height: 8),

            // Today's entries (fixed height list inside scroll view)
            _todayEntries.isEmpty
                ? const SizedBox(
              height: 80,
              child: Center(
                child: Text(
                  'No manual check-ins yet today.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
                : SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _todayEntries.length,
                itemBuilder: (context, index) {
                  final entry = _todayEntries[index];
                  final timeText =
                  TimeOfDay.fromDateTime(entry.timestamp)
                      .format(context);
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        _manualLevelColor(entry.level),
                      ),
                      title:
                      Text(_manualLevelLabel(entry.level)),
                      subtitle: Text(
                        entry.note.isEmpty
                            ? '(no note)'
                            : entry.note,
                      ),
                      trailing: Text(timeText),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- HISTORY CHART ----------

  Widget _buildHistoryChart() {
    List<_HistoryPoint> points;
    if (_historyRange == 'Day') {
      points = _daily;
    } else if (_historyRange == 'Week') {
      points = _weekly;
    } else {
      points = _monthly;
    }

    if (points.isEmpty) {
      return const Center(child: Text('No history data'));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: points.map((p) {
        final h = p.value * 100;
        final color = _levelColorFromAvg(p.value);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: max(4, h),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.label,
                  style: const TextStyle(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

///
///
///
///
///
/// 5. TO-DO LIST
///
///
///
///
///
///

class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('To-Do list screen'),
    );
  }
}

// 6. MOTIVATION (streaks, IQ games, rewards)
class MotivationPage extends StatelessWidget {
  const MotivationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Motivation, streaks, and IQ games'),
    );
  }
}
