import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/task_service.dart';
import '../models/task.dart';

class MotherTaskScreen extends StatefulWidget {
  final bool showBackButton;
  const MotherTaskScreen({super.key, this.showBackButton = true});

  @override
  State<MotherTaskScreen> createState() => _MotherTaskScreenState();
}

class _MotherTaskScreenState extends State<MotherTaskScreen> {
  final TaskService _taskService = TaskService();
  List<Task> _tasks = [];
  bool _isLoading = true;
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final result = await _taskService.getTasks();
    if (mounted) {
      setState(() {
        if (result['success'] == true) {
          _tasks = result['tasks'] ?? [];
        }
        _isLoading = false;
      });
    }
  }

  // ----------------------------------------------------
  // FORMATTERS & HELPERS
  // ----------------------------------------------------

  // Convert TimeOfDay to "HH:mm"
  String _timeOfDayTo24(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // Convert "HH:mm" -> "h:mm AM/PM"
  String _formatTime(String hhmm) {
    try {
      final parts = hhmm.split(':');
      int h = int.parse(parts[0]);
      int m = int.parse(parts[1]);

      final suffix = h >= 12 ? "PM" : "AM";
      if (h == 0) h = 12;
      if (h > 12) h -= 12;

      return "$h:${m.toString().padLeft(2, '0')} $suffix";
    } catch (_) {
      return hhmm;
    }
  }

  // format for table timestamp (Today • 2:30 PM or Mon 12 • 2:30 PM)
  String _formatTimestampString(DateTime dt) {
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final time = _formatTime('$hh:$mm');

    if (sameDay) return 'Today • $time';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day} • $time';
  }

  Color _statusColor(String s) {
    if (s.toLowerCase() == "completed") return Colors.green;
    if (s.toLowerCase() == "pending") return Colors.orange;
    return Colors.redAccent;
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case "medication":
        return Icons.medication;
      case "daily":
        return Icons.repeat;
      default:
        return Icons.task;
    }
  }

  Future<void> _removeTask(String id) async {
    final result = await _taskService.deleteTask(id);
    if (result['success'] == true) {
      _loadTasks();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task removed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: widget.showBackButton, // ⬅ conditionally enables back button
        iconTheme: const IconThemeData(color: Colors.white), // white back arrow
        title: const Text(
          "Mother Tasks",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _headerSummary(),
              const SizedBox(height: 16),
              _quickActionRow(),
              const SizedBox(height: 18),
              if (_tasks.where((t) => t.type == "daily").isNotEmpty)
                _tableSection("Daily Tasks", _tasks.where((t) => t.type == "daily").toList()),
              if (_tasks.where((t) => t.type == "one-time").isNotEmpty)
                _tableSection("One-Time Tasks", _tasks.where((t) => t.type == "one-time").toList()),
              if (_tasks.where((t) => t.type == "medication").isNotEmpty)
                _tableSection("Medication Tasks", _tasks.where((t) => t.type == "medication").toList()),
              if (_tasks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text('No tasks yet', style: TextStyle(color: AppColors.textSecondary))),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // HEADER SUMMARY
  // ----------------------------------------------------
  Widget _headerSummary() {
    final total = _tasks.length;
    final pending = _tasks.where((t) => t.status.toLowerCase() == "pending").length;
    final missed = _tasks.where((t) => t.status.toLowerCase() == "missed").length;

    return Row(
      children: [
        _summaryBox("Total", total.toString(), AppColors.primary),
        const SizedBox(width: 12),
        _summaryBox("Pending", pending.toString(), Colors.orange),
        const SizedBox(width: 12),
        _summaryBox("Missed", missed.toString(), Colors.redAccent),
      ],
    );
  }

  Widget _summaryBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: AppColors.shadowLight, blurRadius: 6)],
        ),
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: AppColors.textSecondary)),
              Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ]),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // QUICK ACTION BUTTONS (wired to create modal)
  // ----------------------------------------------------
  Widget _quickActionRow() {
    return Row(
      children: [
        Expanded(child: _quickActionButton(Icons.repeat, "Daily", () => _openCreateTaskModal(type: "daily"))),
        const SizedBox(width: 12),
        Expanded(child: _quickActionButton(Icons.add_task, "One-Time", () => _openCreateTaskModal(type: "one-time"))),
        const SizedBox(width: 12),
        Expanded(child: _quickActionButton(Icons.medication, "Medication", () => _openCreateTaskModal(type: "medication"))),
      ],
    );
  }

  Widget _quickActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: AppColors.shadowLight, blurRadius: 4)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // TABLE SECTION
  // ----------------------------------------------------
  Widget _tableSection(String title, List<Task> sectionTasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: AppColors.shadowLight, blurRadius: 6)],
          ),
          child: Column(
            children: sectionTasks.map((t) => _tableRow(t)).toList(),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ----------------------------------------------------
  // TABLE ROW + HYBRID EXPAND
  // ----------------------------------------------------
  Widget _tableRow(Task t) {
    final id = t.id;
    final isExpanded = _expanded.contains(id);

    String due = 'Due: ';
    if (t.type == 'medication') {
      due += t.times.isNotEmpty ? _formatTime(t.times.first) : '--';
    } else {
      if (t.dueDate != null) {
        due += _formatTime("${t.dueDate!.hour}:${t.dueDate!.minute.toString().padLeft(2, '0')}");
      } else {
        due += '--';
      }
    }

    return InkWell(
      onTap: () => setState(() => isExpanded ? _expanded.remove(id) : _expanded.add(id)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Icon(_typeIcon(t.type), color: AppColors.primary, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text("$due • ${t.category}", style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: _statusColor(t.status).withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Text(t.status, style: TextStyle(color: _statusColor(t.status), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          firstChild: const SizedBox.shrink(),
          secondChild: _expandedCard(t),
          crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        ),
      ]),
    );
  }

  Widget _expandedCard(Task t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.description ?? '', style: const TextStyle(color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        if (t.type == 'medication') ...[
          Text('Medication Times:', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, children: t.times.map((time) => Chip(label: Text(_formatTime(time)))).toList()),
          const SizedBox(height: 8),
          Text('Duration: ${t.durationDays} days', style: const TextStyle(color: AppColors.textSecondary)),
          Text('Start Date: ${t.startDate ?? '--'}', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
        ],
        Row(children: [
          OutlinedButton.icon(icon: const Icon(Icons.delete, size: 16), label: const Text('Delete'), style: OutlinedButton.styleFrom(foregroundColor: Colors.red), onPressed: () => _removeTask(t.id)),
        ]),
      ]),
    );
  }

  // ----------------------------------------------------
  // CREATE TASK MODAL (full functionality)
  // ----------------------------------------------------
  void _openCreateTaskModal({required String type}) {
    final titleCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    String category = type == 'medication' ? 'Medication' : (type == 'daily' ? 'Daily' : 'General');
    String? due24; // for non-med tasks
    int medFrequency = 1;
    List<String> medTimes = [];
    int medDuration = 7;
    String? medStart;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 18, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: StatefulBuilder(builder: (context, setModalState) {
            Future<void> _pickDueTime() async {
              final now = TimeOfDay.now();
              final picked = await showTimePicker(context: context, initialTime: now);
              if (picked != null) setModalState(() => due24 = _timeOfDayTo24(picked));
            }

            Future<void> _addMedTime() async {
              if (medTimes.length >= medFrequency) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reached times limit')));
                return;
              }
              final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (picked != null) setModalState(() => medTimes.add(_timeOfDayTo24(picked)));
            }

            Future<void> _pickStartDate() async {
              final today = DateTime.now();
              final picked = await showDatePicker(context: context, initialDate: today, firstDate: DateTime(today.year - 2), lastDate: DateTime(today.year + 5));
              if (picked != null) setModalState(() => medStart = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
            }

            return Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(child: Text(type == 'medication' ? 'Create Medication Task' : 'Create Task', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ]),
              const SizedBox(height: 12),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: detailsCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Details', border: OutlineInputBorder())),
              const SizedBox(height: 12),

              if (type == 'medication') ...[
                DropdownButtonFormField<int>(
                  value: medFrequency,
                  decoration: const InputDecoration(labelText: 'Frequency (times/day)', border: OutlineInputBorder()),
                  items: [1, 2, 3].map((n) => DropdownMenuItem(value: n, child: Text('$n times/day'))).toList(),
                  onChanged: (v) => setModalState(() {
                    medFrequency = v ?? medFrequency;
                    if (medTimes.length > medFrequency) medTimes = medTimes.sublist(0, medFrequency);
                  }),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Times (add exactly frequency count)', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 6, children: medTimes.map((t) => Chip(label: Text(_formatTime(t)), onDeleted: () => setModalState(() => medTimes.remove(t)))).toList()),
                      if (medTimes.isEmpty) Text('No times yet', style: TextStyle(color: AppColors.textSecondary)),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Column(children: [
                    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.black), icon: const Icon(Icons.add), label: const Text('Add Time'), onPressed: () => _addMedTime()),
                    const SizedBox(height: 8),
                    Text('Needed: $medFrequency', style: const TextStyle(color: AppColors.textSecondary)),
                  ])
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Duration (days)', border: const OutlineInputBorder(), hintText: medDuration.toString()), onChanged: (v) => setModalState(() => medDuration = int.tryParse(v) ?? medDuration))),
                  const SizedBox(width: 12),
                  Expanded(child: GestureDetector(onTap: () => _pickStartDate(), child: AbsorbPointer(child: TextField(decoration: InputDecoration(labelText: medStart == null ? 'Start date' : 'Start: $medStart', border: const OutlineInputBorder(), suffixIcon: const Icon(Icons.calendar_month)))))),
                ]),
                const SizedBox(height: 12),
              ] else ...[
                GestureDetector(onTap: () => _pickDueTime(), child: AbsorbPointer(child: TextField(decoration: InputDecoration(labelText: due24 == null ? 'Pick Due Time (tap)' : 'Due: ${_formatTime(due24!)}', border: const OutlineInputBorder(), suffixIcon: const Icon(Icons.access_time))))),
                const SizedBox(height: 12),
              ],

              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title required')));
                        return;
                      }
                      if (type == 'medication') {
                        if (medTimes.length != medFrequency) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please add exactly $medFrequency time(s).')));
                          return;
                        }
                        if (medStart == null) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please pick a start date.')));
                          return;
                        }
                      } else {
                        if (due24 == null) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please pick a due time.')));
                          return;
                        }
                      }

                      DateTime? dueDate;
                      if (due24 != null) {
                        final now = DateTime.now();
                        final parts = due24!.split(':');
                        dueDate = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
                      }

                      final result = await _taskService.createTask(
                        title: title,
                        description: detailsCtrl.text.trim(),
                        category: category,
                        type: type,
                        dueDate: dueDate,
                        frequency: medFrequency,
                        times: medTimes,
                        durationDays: medDuration,
                        startDate: medStart,
                      );

                      if (result['success'] == true) {
                        _loadTasks();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Failed')));
                      }
                    },
                    child: const Text('Create Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
            ]);
          }),
        );
      },
    );
  }

  // ----------------------------------------------------
  // EDIT TASK MODAL
  // ----------------------------------------------------
  void _openEditTaskModal(Task t) {
    // For now, we will just show a message that editing is not fully implemented
    // or we can implement a basic edit.
    // Given the complexity of syncing all fields back to the UI state and backend,
    // we'll implement a basic title/description edit for now.

    final titleCtrl = TextEditingController(text: t.title);
    final detailsCtrl = TextEditingController(text: t.description);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 18, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Expanded(child: Text('Edit Task', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: detailsCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Details', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () async {
                     final result = await _taskService.updateTask(
                        taskId: t.id,
                        title: titleCtrl.text,
                        description: detailsCtrl.text,
                      );
                      if (result['success'] == true) {
                        _loadTasks();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Failed')));
                      }
                  }, 
                  child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                ),
              ),
            ]),
            const SizedBox(height: 12),
          ]),
        );
      },
    );
  }
}
