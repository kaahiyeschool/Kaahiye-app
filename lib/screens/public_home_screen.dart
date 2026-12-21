import 'package:flutter/material.dart';

import '../widgets/common.dart';
import 'announcements_screen.dart';
import 'competitions_screen.dart';

/// Dadweynaha: ogeysiisyo iyo tartamo oo public ah (login ma u baahna).
class PublicHomeScreen extends StatelessWidget {
  const PublicHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: kAppBar(
          'Kaahiye • Dadweyne',
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Ogeysiisyo'),
              Tab(text: 'Tartamo'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [AnnouncementsBody(), CompetitionsBody()],
        ),
      ),
    );
  }
}
