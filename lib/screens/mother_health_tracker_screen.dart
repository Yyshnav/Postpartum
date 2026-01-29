import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';

class MotherHealthTrackerScreen extends StatefulWidget {
  final bool showBackButton;
  const MotherHealthTrackerScreen({super.key, this.showBackButton = true});

  @override
  _MotherHealthTrackerScreenState createState() => _MotherHealthTrackerScreenState();
}

class _MotherHealthTrackerScreenState extends State<MotherHealthTrackerScreen> {
  int _waterGlasses = 5;
  final int _targetWaterGlasses = 8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MotherTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Diet & Health', style: MotherTheme.titleStyle),
        centerTitle: true,
        leading: widget.showBackButton ? IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: MotherTheme.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ) : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Daily Meal Plan Card
              const Text("Today's Meal Plan", style: MotherTheme.subtitleStyle),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: MotherTheme.cardDecoration,
                child: Column(
                  children: [
                    _buildMealItem("Breakfast", "Oatmeal with berries and nuts", "08:00 AM"),
                    const Divider(height: 32),
                    _buildMealItem("Lunch", "Grilled salmon with quinoa salad", "01:30 PM"),
                    const Divider(height: 32),
                    _buildMealItem("Dinner", "Lentil soup with whole grain bread", "07:30 PM"),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Visual Water Tracker
              const Text("Water Intake", style: MotherTheme.subtitleStyle),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: MotherTheme.cardDecoration,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("$_waterGlasses of $_targetWaterGlasses glasses", style: MotherTheme.subtitleStyle),
                            const Text("Keep staying hydrated mama!", style: MotherTheme.labelStyle),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.local_drink_rounded, color: Colors.blue, size: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(_targetWaterGlasses, (index) {
                        bool filled = index < _waterGlasses;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _waterGlasses = index + 1;
                            });
                          },
                          child: Icon(
                            Icons.water_drop,
                            color: filled ? Colors.blue : Colors.blue.withOpacity(0.2),
                            size: 30,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Supplements/Reminders
              const Text("Supplements", style: MotherTheme.subtitleStyle),
              const SizedBox(height: 16),
              _buildSupplementCard("Prenatal Vitamins", "1 Capsule daily", true),
              _buildSupplementCard("Iron Tablet", "1 Tablet nightly", false),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealItem(String meal, String description, String time) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: MotherTheme.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.restaurant, color: MotherTheme.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(meal, style: MotherTheme.subtitleStyle.copyWith(fontSize: 15)),
                  Text(time, style: MotherTheme.labelStyle),
                ],
              ),
              const SizedBox(height: 4),
              Text(description, style: MotherTheme.bodyStyle),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSupplementCard(String title, String dosage, bool isTaken) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: MotherTheme.cardDecoration,
      child: Row(
        children: [
          Icon(
            isTaken ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isTaken ? Colors.green : MotherTheme.textSecondary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: MotherTheme.subtitleStyle.copyWith(
                    fontSize: 15,
                    decoration: isTaken ? TextDecoration.lineThrough : null,
                    color: isTaken ? MotherTheme.textSecondary : MotherTheme.textPrimary,
                  ),
                ),
                Text(dosage, style: MotherTheme.labelStyle),
              ],
            ),
          ),
          const Icon(Icons.info_outline, size: 20, color: MotherTheme.textSecondary),
        ],
      ),
    );
  }
}
