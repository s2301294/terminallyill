import 'package:flutter/material.dart';
import 'connection_list_screen.dart';
import 'active_connections_screen.dart'; // We will create this next

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // These are the two screens our tabs will switch between.
  static final List<Widget> _widgetOptions = <Widget>[
    ConnectionListScreen(),
    ActiveConnectionsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'All Connections',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.power),
            label: 'Active Sessions',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}
