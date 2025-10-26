import 'package:flutter/material.dart';
import 'package:my_event_planner/screens/event_list_view.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';

class EventListScreen extends StatelessWidget {
  const EventListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'My Event Planner',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
          backgroundColor: primaryColor,
          elevation: 4,
          shadowColor: primaryColor.withOpacity(0.4),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            indicator: BoxDecoration(
              color: secondaryColor.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            indicatorPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            tabs: const [
              Tab(text: 'Semua'),
              Tab(text: 'Seminar'),
              Tab(text: 'Umum'),
            ],
          ),
        ),
        body: Container(
          color: const Color(0xFFF7F4FB), // background lembut
          child: Consumer<EventProvider>(
            builder: (context, provider, child) {
              return TabBarView(
                children: [
                  EventListView(events: provider.events),
                  EventListView(
                    events: provider.getEventsByCategory('Seminar'),
                  ),
                  EventListView(
                    events: provider.getEventsByCategory('Umum'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
