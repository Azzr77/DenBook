import 'package:flutter/material.dart';

import '../../../core/services/setup_service.dart';
import '../../../models/business.dart';
import '../../auth/screens/login_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _businessFormKey = GlobalKey<FormState>();
  final _adminFormKey = GlobalKey<FormState>();

  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final _adminNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _currency = 'KES';
  int _step = 0;

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _adminNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_businessFormKey.currentState!.validate()) {
      setState(() => _step = 1);
    }
  }

  void _previousStep() => setState(() => _step = 0);

  Future<void> _finishSetup() async {
    if (!_adminFormKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }

    final business = Business(
      businessName: _businessNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      currency: _currency,
      logo: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: SizedBox(
          height: 80,
          child: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(child: Text('Setting up DenBook...\nPlease wait...')),
            ],
          ),
        ),
      ),
    );

    try {
      await SetupService.instance.completeSetup(
        business: business,
        adminName: _adminNameController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.pop(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e, stackTrace) {
  debugPrint('SETUP ERROR: $e');
  debugPrintStack(stackTrace: stackTrace);

  if (!mounted) return;

  Navigator.pop(context);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Setup failed.\n$e'),
    ),
  );
}
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business Setup')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _step == 0 ? _businessStep() : _adminStep(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _businessStep() => Form(
    key: _businessFormKey,
    child: ListView(shrinkWrap:true, children:[
      Text('Business Information',style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:25),
      TextFormField(controller:_businessNameController,decoration:const InputDecoration(labelText:'Business Name'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_ownerNameController,decoration:const InputDecoration(labelText:'Owner Name'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_phoneController,decoration:const InputDecoration(labelText:'Phone Number'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_addressController,decoration:const InputDecoration(labelText:'Business Address (Optional)')),
      const SizedBox(height:15),
      DropdownButtonFormField<String>(
        initialValue:_currency,
        decoration:const InputDecoration(labelText:'Currency'),
        items:const[
          DropdownMenuItem(value:'KES',child:Text('KES')),
          DropdownMenuItem(value:'USD',child:Text('USD')),
          DropdownMenuItem(value:'EUR',child:Text('EUR')),
        ],
        onChanged:(v){ if(v!=null) setState(()=>_currency=v);},
      ),
      const SizedBox(height:30),
      Align(alignment:Alignment.centerRight,child:ElevatedButton(onPressed:_nextStep,child:const Text('Continue')))
    ]),
  );

  Widget _adminStep()=>Form(
    key:_adminFormKey,
    child:ListView(shrinkWrap:true,children:[
      Text('Administrator Account',style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:25),
      TextFormField(controller:_adminNameController,decoration:const InputDecoration(labelText:'Full Name'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_usernameController,decoration:const InputDecoration(labelText:'Username'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_passwordController,obscureText:true,decoration:const InputDecoration(labelText:'Password'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:15),
      TextFormField(controller:_confirmPasswordController,obscureText:true,decoration:const InputDecoration(labelText:'Confirm Password'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:30),
      Row(children:[
        OutlinedButton(onPressed:_previousStep,child:const Text('Back')),
        const Spacer(),
        ElevatedButton(onPressed:_finishSetup,child:const Text('Finish Setup'))
      ])
    ]),
  );
}
