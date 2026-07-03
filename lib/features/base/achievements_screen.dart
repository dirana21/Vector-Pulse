import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/save_system.dart';


import 'package:vector_pulse/features/base/widgets/character_tab.dart';
import 'package:vector_pulse/features/base/widgets/global_talent_tab.dart';
import 'package:vector_pulse/features/base/widgets/weapon_tab.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});
  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  double menuTime = 0.0;

  @override
  void initState() {
    super.initState();
    
    _ticker = createTicker((elapsed) {
      if (mounted) {
        setState(() {
          menuTime = elapsed.inMicroseconds / 1000000.0;
        });
      }
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(
            context.tr('database'),
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.cyanAccent),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  '${SaveSystem.globalGold} 🪙  ${SaveSystem.globalCrystals} 💎',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.tr('exchange_tooltip'),
              icon: const Icon(
                Icons.currency_exchange,
                color: Colors.purpleAccent,
              ),
              onPressed: () async {
                final success = await SaveSystem.exchangeCrystalForGold();
                if (!mounted) return;
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? context.tr('exchange_success')
                          : context.tr('exchange_fail'),
                    ),
                    backgroundColor: success ? Colors.green : Colors.redAccent,
                  ),
                );
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.cyanAccent,
            labelColor: Colors.cyanAccent,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(icon: const Icon(Icons.people), text: context.tr('mercenaries')),
              Tab(icon: const Icon(Icons.account_tree), text: context.tr('global')),
              Tab(icon: const Icon(Icons.security), text: context.tr('arsenal')),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: TabBarView(
            physics:
                const NeverScrollableScrollPhysics(), 
            children: [
              
              CharacterTab(menuTime: menuTime),
              
              const GlobalTalentTab(),
              
              const WeaponTab(),
            ],
          ),
        ),
      ),
    );
  }
}
