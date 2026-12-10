import 'package:flutter/material.dart';
import '../page/homePage.dart';
import '../page/chatPage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  //controller for the Navigation bar
  late TabController _tabController;

  @override
  // Initialize the TabController in the initState method
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: 0, // Set the initial index to 0 (first tab)
    );
  }

  // Dispose of the TabController when the widget is removed from the widget tree
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //ajouter une barre en haut de l'ecran

      appBar: AppBar(
        title: const Text('Campus Connect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Handle logout action
              // You can navigate to the login screen or perform any other action here
            },
          ),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.home), text: 'Home'),
            Tab(icon: Icon(Icons.chat), text: 'Chats'),
            Tab(icon: Icon(Icons.call), text: 'Calls'),
            Tab(icon: Icon(Icons.person), text: 'Profile'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          Homepage(),
          ChatPage(), // Replace Center widget with ChatPage
          Center(child: Text('Calls Page')),
          Center(child: Text('Profile Page')),
        ],
      ),
    );
  }

  //wiping the controller when the widget is disposed to free up resources
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
