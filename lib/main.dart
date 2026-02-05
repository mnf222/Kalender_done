import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(
  MaterialApp(home: CalendarPage(), debugShowCheckedModeBanner: false),
);

class CalendarPage extends StatefulWidget {
  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<String>> _events = {};
  final TextEditingController _eventController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  _loadEvents() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonEvents = prefs.getString('events');
    if (jsonEvents != null) {
      Map<String, dynamic> decoded = json.decode(jsonEvents);
      setState(() {
        _events = decoded.map(
          (key, value) =>
              MapEntry(DateTime.parse(key), List<String>.from(value)),
        );
      });
    }
  }

  _saveEvents() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, dynamic> encoded = _events.map(
      (key, value) => MapEntry(key.toIso8601String(), value),
    );
    prefs.setString('events', json.encode(encoded));
  }

  void _addEvent() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Booking"),
        content: TextField(
          controller: _eventController,
          decoration: const InputDecoration(hintText: "Nama Acara/Booking"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              if (_eventController.text.isEmpty) return;
              setState(() {
                if (_events[_selectedDay] != null) {
                  _events[_selectedDay!]!.add(_eventController.text);
                } else {
                  _events[_selectedDay!] = [_eventController.text];
                }
              });
              _saveEvents();
              _eventController.clear();
              Navigator.pop(context);
            },
            child: const Text("Simpan Permanen"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar Planner (Saved)'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: (day) => _events[day] ?? [],
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(child: EventList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEvent,
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget EventList() {
    List<String> currentEvents = _events[_selectedDay] ?? [];
    return ListView.builder(
      itemCount: currentEvents.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            leading: const Icon(
              Icons.event_available,
              color: Colors.deepPurple,
            ),
            title: Text(currentEvents[index]),
          ),
        );
      },
    );
  }
}
