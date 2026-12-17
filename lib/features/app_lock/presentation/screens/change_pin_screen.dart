import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_tracker/core/services/pin_service.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
 final _oldPinController = TextEditingController();
 final _newPinController = TextEditingController();
 final _confirmPinController = TextEditingController();
 final PinService _pinService = PinService();

 bool _isLoading = false;

 Future<void> _changePin()async{
   final oldPin = _oldPinController.text;
   final newPin = _newPinController.text;
   final confirmPin = _confirmPinController.text;

   if(oldPin.length != 4 ||
   newPin.length != 4 ||
       confirmPin.length != 4
   ){
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('Enter all 4-digit PINs')),
     );
     return;
   }
   if(newPin != confirmPin){
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('New PINs do not match')),
     );
     return;
   }
   if(oldPin == newPin){
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('New PIN must be different')),
     );
     return;
   }
   setState(() {
     _isLoading = true;
   });
   try{
     final isCorrect = await _pinService.verifyPin(oldPin);

   if(!mounted) return;
   if(!isCorrect){
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('Incorrect old PIN')),
     );
     return;
   }
   await _pinService.savePin(newPin);
   if(!mounted) return;

   ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(content: Text('PIN change successfully')),
   );
   Navigator.pop(context, true);
   }catch (e){
     if(!mounted) return;
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('Failed to change PIN')),
     );
   }finally{
     if(mounted){
       setState(() {
         _isLoading = false;
       });
     }
   }
 }

 @override
  void dispose() {
    // TODO: implement dispose
   _oldPinController.dispose();
   _newPinController.dispose();
   _confirmPinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Change PIN'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
         children: [
           Icon(Icons.lock_reset, size: 70,),
           SizedBox(height: 20,),
           Text('Change your 4-digit PIN',
           style: TextStyle(
             fontSize: 22,
             fontWeight: .bold,
           ),
           ),
           SizedBox(height: 25,),
           _buildPinField(_oldPinController,'Old PIN'),
           SizedBox(height: 15,),

           _buildPinField(_newPinController, 'New PIN'),
           SizedBox(height: 15,),

           _buildPinField(
             _confirmPinController,'Confirm New PIN'
           ),
           SizedBox(height: 25,),

           SizedBox(
             width: double.infinity,
             child: ElevatedButton(
                 onPressed: _isLoading ? null : _changePin
                 ,
                 child: _isLoading ? CircularProgressIndicator()
             : Text('Change PIN'),
             ),
           )
         ],
        ),
      ),
    );
  }
  Widget _buildPinField(
      TextEditingController controller,
      String label,
      ){
   return TextField(
     controller: controller,
     obscureText: true,
     keyboardType: TextInputType.number,
     maxLength: 4,
     inputFormatters: [
       FilteringTextInputFormatter.digitsOnly,
     ],
     decoration: InputDecoration(
       labelText: label,
       border: OutlineInputBorder(),
       counterText: '',
     ),
   );
  }
}















