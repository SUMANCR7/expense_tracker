import 'package:flutter/material.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/change_pin_screen.dart';

class AppLockSettingsScreen extends StatelessWidget {
  const AppLockSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('App Lock Settings'),
      ),
      body: Column(
        children: [

          ListTile(
            leading: Icon(Icons.lock_reset),
            title: Text('Change PIN'),
            subtitle: Text('Update your app PIN'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: (){
              Navigator.push(context, 
              MaterialPageRoute(builder: (_) => ChangePinScreen()),
              );
            },
          ),
          

          Divider(),
          ListTile(
            leading: Icon(Icons.lock_open),
            title: Text('Disable App Lock'),
            subtitle: Text('Turn off app protection'),
            trailing: Icon(Icons.arrow_forward_ios),
          )
        ],
      ),
    );
  }
}
