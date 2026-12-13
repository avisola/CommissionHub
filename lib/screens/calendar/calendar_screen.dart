import 'package:material_ui/material_ui.dart';

import '../../models/calendar_event.dart';
import '../../services/app_data_service.dart';
import '../../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  final AppDataService dataService;

  const CalendarScreen({super.key, required this.dataService});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _durations = [15, 30, 45, 60, 90, 120, 180, 240, 480];

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshCalendar();
    });
  }

  Future<void> _refreshCalendar() async {
    setState(() => _isLoading = true);
    try {
      await widget.dataService.refreshCalendarEvents();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Calendar could not be loaded: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showScheduleDialog() async {
    List<CalendarScheduleOption> options;
    try {
      options = await widget.dataService.getSchedulableCommissions();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Accepted commissions could not be loaded: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    if (options.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No accepted commissions yet'),
          content: const Text(
            'Scheduling is available after a client accepts a proposal. Accepted commissions for your account will appear here.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    var selectedOption = options.first;
    var selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    if (selectedDate.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      selectedDate = DateUtils.dateOnly(DateTime.now());
    }
    final now = DateTime.now();
    var selectedTime = TimeOfDay(hour: (now.hour + 1) % 24, minute: now.minute);
    var duration = 60;

    final schedule = await showDialog<(CalendarScheduleOption, DateTime, int)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Schedule an accepted commission'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButton<CalendarScheduleOption>(
                  value: selectedOption,
                  isExpanded: true,
                  items: options
                      .map(
                        (option) => DropdownMenuItem(
                          value: option,
                          child: Text(
                            option.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (option) {
                    if (option != null) {
                      setDialogState(() => selectedOption = option);
                    }
                  },
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'With ${selectedOption.partnerName}',
                    style: const TextStyle(color: AppTheme.textMedium),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate,
                      firstDate: DateUtils.dateOnly(DateTime.now()),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    '${_months[selectedDate.month - 1]} ${selectedDate.day}, ${selectedDate.year}',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: dialogContext,
                      initialTime: selectedTime,
                    );
                    if (time != null) {
                      setDialogState(() => selectedTime = time);
                    }
                  },
                  icon: const Icon(Icons.access_time),
                  label: Text(selectedTime.format(dialogContext)),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: duration,
                  decoration: const InputDecoration(labelText: 'Duration'),
                  items: _durations
                      .map(
                        (minutes) => DropdownMenuItem(
                          value: minutes,
                          child: Text(_formatDuration(minutes)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => duration = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, (
                selectedOption,
                DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                ),
                duration,
              )),
              child: const Text('Save schedule'),
            ),
          ],
        ),
      ),
    );
    if (schedule == null) return;

    try {
      await widget.dataService.scheduleCommission(
        commission: schedule.$1,
        dateTime: schedule.$2,
        durationMinutes: schedule.$3,
      );
      if (!mounted) return;
      setState(() => _selectedDate = schedule.$2);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commission schedule saved.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Schedule could not be saved: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _deleteSchedule(CalendarEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove schedule?'),
        content: const Text('This schedule will be removed for both people.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.dataService.deleteCalendarEvent(event);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Schedule could not be removed: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _changeMonth(int offset) {
    final nextMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month + offset,
      1,
    );
    setState(() {
      final lastDay = DateUtils.getDaysInMonth(nextMonth.year, nextMonth.month);
      _selectedDate = DateTime(
        nextMonth.year,
        nextMonth.month,
        _selectedDate.day.clamp(1, lastDay).toInt(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.dataService,
      builder: (context, _) {
        final allEvents = widget.dataService.calendarEvents;
        final dayEvents =
            allEvents
                .where(
                  (event) =>
                      event.dateTime.year == _selectedDate.year &&
                      event.dateTime.month == _selectedDate.month &&
                      event.dateTime.day == _selectedDate.day,
                )
                .toList()
              ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
        final daysInMonth = DateUtils.getDaysInMonth(
          _selectedDate.year,
          _selectedDate.month,
        );

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          appBar: AppBar(
            title: const Text('Calendar & Scheduling'),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.add,
                  color: AppTheme.primaryBlue,
                  size: 28,
                ),
                tooltip: 'Schedule an accepted commission',
                onPressed: _showScheduleDialog,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refreshCalendar,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.blueLight,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_months[_selectedDate.month - 1]} ${_selectedDate.year}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlueDark,
                              ),
                            ),
                            Text(
                              '${allEvents.length} scheduled commission${allEvents.length == 1 ? '' : 's'}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _showScheduleDialog,
                        icon: const Icon(Icons.event_available, size: 18),
                        label: const Text('Set Schedule'),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: daysInMonth,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        index + 1,
                      );
                      final isSelected = day.day == _selectedDate.day;
                      final hasEvents = allEvents.any(
                        (event) =>
                            event.dateTime.year == day.year &&
                            event.dateTime.month == day.month &&
                            event.dateTime.day == day.day,
                      );
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _selectedDate = day),
                        child: Container(
                          width: 58,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryBlue
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryBlue
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _weekdayName(day.weekday),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white70
                                      : AppTheme.textMedium,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Icon(
                                Icons.circle,
                                size: 4,
                                color: hasEvents
                                    ? (isSelected
                                          ? Colors.white
                                          : AppTheme.primaryBlue)
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Schedules for ${_months[_selectedDate.month - 1]} ${_selectedDate.day}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isLoading && allEvents.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (dayEvents.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_busy_outlined,
                          size: 34,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Nothing scheduled for this day',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Schedules are linked to commissions accepted by you or your client.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMedium,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _showScheduleDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Schedule a commission'),
                        ),
                      ],
                    ),
                  )
                else
                  ...dayEvents.map(
                    (event) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.blueLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.schedule,
                              color: AppTheme.primaryBlue,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'With ${event.partnerName}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMedium,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${TimeOfDay.fromDateTime(event.dateTime).format(context)} • ${_formatDuration(event.durationMinutes)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primaryBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (event.scheduledBy ==
                              widget.dataService.currentUser.id)
                            PopupMenuButton<String>(
                              tooltip: 'Schedule options',
                              onSelected: (value) {
                                if (value == 'remove') {
                                  _deleteSchedule(event);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Text('Remove schedule'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min${minutes == 1 ? '' : 's'}';
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (remainder == 0) return '$hours hr${hours == 1 ? '' : 's'}';
    return '$hours hr${hours == 1 ? '' : 's'} $remainder min';
  }

  static String _weekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}
