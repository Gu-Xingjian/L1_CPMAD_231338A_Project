import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_font_icons/flutter_font_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'firebase_options.dart' as firebase_options;



void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: firebase_options.DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _btnEnable = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() {
      setState(() {
        _btnEnable = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty;
      });
    });

    _passwordController.addListener(() {
      setState(() {
        _btnEnable = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty;
      });
    });
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      _emailController.clear();
      _passwordController.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AccountPage()),
      );
    } on FirebaseException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email.';
          break;
        case 'wrong-password':
          errorMessage = 'Wrong password provided.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid email or password.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled.';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred. Please try again.')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      body: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Spacer(flex: 2),
                Image.asset('assets/logo.png', height: 100),

                SizedBox(height: 20),
                Text(
                  'Login your Account',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE01F31),
                    fontFamily: 'Baskerville Old Face',
                  ),
                ),

                SizedBox(height: 20),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  controller: _emailController,
                ),

                SizedBox(height: 20),
                TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  controller: _passwordController,
                ),

                SizedBox(height: 20),
               
ElevatedButton(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterPage()),
                    );
                    
                    if (result != null && result is Map<String, String>) {
                      setState(() {
                        _emailController.text = result['email'] ?? '';
                      });
                    }
                  },
                  child: const Text('Do not have an account?'),
                ),
                SizedBox(height: 10),
                //
                Spacer(flex: 3),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: (_btnEnable && !_isLoading) ? _login : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 60),
                ),
                child: _isLoading 
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Login', style: TextStyle(fontSize: 20)),
              ),
            ),
          ),
          // 

        ],
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    if (_usernameController.text.isEmpty || 
        _contactController.text.isEmpty ||
        _emailController.text.isEmpty || 
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

 
      await FirebaseFirestore.instance.collection('userProfiles').doc(userCredential.user!.uid).set({
        'username': _usernameController.text.trim(),
        'contactNum': _contactController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      });

      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration successful! Please login.')),
      );

      
      Navigator.pop(context, {
        'email': _emailController.text.trim(),
      });
    } on FirebaseException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists for this email.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid.';
          break;
        default:
          errorMessage = 'Registration failed: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred. Please try again.')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Spacer(flex: 2),
            
            Image.asset('assets/logo.png', height: 100),

            SizedBox(height: 20),
            
            Text(
              'Register New Account',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE01F31),
                fontFamily: 'Baskerville Old Face',
              ),
            ),

SizedBox(height: 20),
           
            TextField(
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              controller: _usernameController,
            ),
            SizedBox(height: 20),
           
            TextField(
              decoration: InputDecoration(
                labelText: 'Contact Number',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.phone,
              controller: _contactController,
            ),
            SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
            ),
            SizedBox(height: 20),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              controller: _passwordController,
            ),
            SizedBox(height: 20),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              controller: _confirmPasswordController,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Back to Login'),
            ),
            Spacer(flex: 3),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 60), 
                  ),
                  child: _isLoading 
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Register', style: TextStyle(fontSize: 20)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountPage extends StatefulWidget {
  @override
  _AccountPageState createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;
  List<Map<String, dynamic>> _userRoutes = [];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadUserRoutes();
  }

  Future<void> _loadUserProfile() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('userProfiles')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          setState(() {
            _nameController.text = data['username'] ?? '';
            _contactController.text = data['contactNum'] ?? '';
            _emailController.text = data['email'] ?? '';
            _isLoading = false;
          });
        } else {
          setState(() {
            _emailController.text = user.email ?? '';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile')),
      );
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isSaving = true;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('userProfiles')
            .doc(user.uid)
            .set({
          'username': _nameController.text.trim(),
          'contactNum': _contactController.text.trim(),
          'email': _emailController.text.trim(),
        }, SetOptions(merge: true));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile saved successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save profile')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _loadUserRoutes() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('userRoutes')
            .where('uid', isEqualTo: user.uid)
            .get();

        setState(() {
          _userRoutes = snapshot.docs.map((doc) {
            var stationsData = doc['Stations'];
            List<Map<String, String>> stations = [];
            
            // 
            if (stationsData is List) {
              for (var item in stationsData) {
                if (item is String) {
                  stations.add({'name': item, 'type': 'mrt'});
                } else if (item is Map) {
                  stations.add({
                    'name': item['name'].toString(),
                    'type': item['type'].toString(),
                  });
                }
              }
            }
            
            return {
              'id': doc.id,
              'name': doc['name'],
              'Stations': stations,
            };
          }).toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load routes')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text('Your Account'),
        actions: [
          
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: <Widget>[
                      Image.asset('assets/default.jpg', width: 100, height: 100),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            TextField(
                              controller: _nameController,
                              decoration: InputDecoration(labelText: 'User Name'),
                            ),
                            SizedBox(height: 10),

                            
                            TextField(
                              controller: _contactController,
                              decoration: InputDecoration(labelText: 'Contact Number'),
                              keyboardType: TextInputType.phone,
                            ),
                            SizedBox(height: 10),

                            
                        TextField(
                              controller: _emailController,
                              decoration: InputDecoration(labelText: 'Email'),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: 20),

                           
                            ElevatedButton(
                              onPressed: _isSaving ? null : _saveSettings,
                              child: _isSaving
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text('Save'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(thickness: 3),
              SizedBox(height: 20), 
              Text(
                'My Route',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE01F31),
                  fontFamily: 'Baskerville Old Face',
                ),
              ),
              SizedBox(height: 10),


              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => RouteAddingPage()),
                      );
                       
                      if (result == true) {
                        _loadUserRoutes();
                      }
                    },
                    child: Text('New Route'),
                  ),
                ],
              ),
              SizedBox(height: 20),

              
              _userRoutes.isEmpty
                  ? Text('No routes saved yet', style: TextStyle(color: Colors.grey))
                  : Column(
                      children: _userRoutes.map((route) {
                        return RouteCard(
                          routeId: route['id'],
                          routeName: route['name'],
                          stations: route['Stations'] as List<Map<String, String>>,
                        );
                      }).toList(),
                    ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Footer(),
    );
  }
}

class RouteCard extends StatelessWidget {
  final String routeId;
  final String routeName;
  final List<Map<String, String>> stations;

  RouteCard({required this.routeId, required this.routeName, required this.stations});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(routeName),
        subtitle: Text('${stations.length} stations'),
        trailing: Icon(Icons.chevron_right),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RouteDetailPage(
                routeId: routeId,
                routeName: routeName,
                stations: stations,
              ),
            ),
          );
           
          if (result == true) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => AccountPage()),
            );
          }
        },
      ),
    );
  }
}

class RouteAddingPage extends StatefulWidget {
  @override
  _RouteAddingPageState createState() => _RouteAddingPageState();
}

class _RouteAddingPageState extends State<RouteAddingPage> {
  final TextEditingController _routeNameController = TextEditingController();
  final TextEditingController _stationSearchController = TextEditingController();
  final List<Map<String, String>> _selectedStations = []; 
  List<Map<String, String>> _filteredStations = []; 
  bool _isSaving = false;
  bool _showSuggestions = false;

  List<Map<String, String>> _allStations = []; 
//
  @override
  void initState() {
    super.initState();
    _loadAllStations();
    _stationSearchController.addListener(_onSearchChanged);
  }

  Future<void> _loadAllStations() async {
    try {
      List<Map<String, String>> stations = [];
      
      // 
      QuerySnapshot mrtSnapshot = await FirebaseFirestore.instance
          .collection('mrtStations')
          .get();

      for (var doc in mrtSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String name = (data['mrt_station_english'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          stations.add({'name': name, 'type': 'mrt'});
        }
      }

      QuerySnapshot busSnapshot = await FirebaseFirestore.instance
          .collection('busService')
          .get();

      for (var doc in busSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String desc = (data['description'] ?? '').toString().trim();
        if (desc.isNotEmpty) {
          stations.add({'name': desc, 'type': 'bus'});
        }
      }

      stations.sort((a, b) => a['name']!.compareTo(b['name']!));

      setState(() {
        _allStations = stations;
      });
    } catch (e) {
      //
    }
  }

  @override
  void dispose() {
    _stationSearchController.removeListener(_onSearchChanged);
    _stationSearchController.dispose();
    _routeNameController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String query = _stationSearchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _showSuggestions = false;
        _filteredStations = [];
      });
    } else {
      setState(() {
        _filteredStations = _allStations
            .where((station) => station['name']!.toLowerCase().contains(query))
            .take(10)
            .toList();
        _showSuggestions = _filteredStations.isNotEmpty;
      });
    }
  }

  void _addStation(Map<String, String> station) {
    if (!_selectedStations.any((s) => s['name'] == station['name'])) {
      setState(() {
        _selectedStations.add(station);
        _stationSearchController.clear();
        _showSuggestions = false;
      });
    }
  }

  void _removeStation(Map<String, String> station) {
    setState(() {
      _selectedStations.remove(station);
    });
  }

  Future<void> _saveRoute() async {
    if (_routeNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a route name')),
      );
      return;
    }

    if (_selectedStations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one station')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Convert stations to a format Firestore can store
        List<Map<String, dynamic>> stationsData = _selectedStations.map((station) {
          return {
            'name': station['name'],
            'type': station['type'],
          };
        }).toList();

        await FirebaseFirestore.instance.collection('userRoutes').add({
          'uid': user.uid,
          'name': _routeNameController.text.trim(),
          'Stations': stationsData,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Route saved successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save route')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text('Add New Route'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   
                  TextField(
                    controller: _routeNameController,
                    decoration: InputDecoration(
                      labelText: 'Route Name',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),

                   
                  Text(
                    'Add Station',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: _stationSearchController,
                    decoration: InputDecoration(
                      labelText: 'Search station name',
                      hintText: 'Type to search...',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: _stationSearchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear),
                              onPressed: () {
                                _stationSearchController.clear();
                              },
                            )
                          : null,
                    ),
                  ),

                   
                  if (_showSuggestions)
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _filteredStations.length,
                        itemBuilder: (context, index) {
                          final station = _filteredStations[index];
                          bool isMrt = station['type'] == 'mrt';
                          return ListTile(
                            title: Text(station['name']!),
                            leading: Icon(
                              isMrt ? Icons.train : Icons.directions_bus, 
                              color: Color(0xFFE01F31)
                            ),
                            onTap: () => _addStation(station),
                          );
                        },
                      ),
                    ),

                  SizedBox(height: 20),

                   
                  Text(
                    'Selected Stations (${_selectedStations.length})',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                   
                  if (_selectedStations.isEmpty)
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'No stations added yet.\nSearch and add stations above.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: _selectedStations.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, String> station = entry.value;
                          bool isMrt = station['type'] == 'mrt';
                          return Column(
                            children: [
                              ListTile(
                                leading: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Color(0xFFE01F31),
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      isMrt ? Icons.train : Icons.directions_bus,
                                      color: Color(0xFFE01F31),
                                    ),
                                  ],
                                ),
                                title: Text(station['name']!),
                                trailing: IconButton(
                                  icon: Icon(Icons.remove_circle, color: Colors.red),
                                  onPressed: () => _removeStation(station),
                                ),
                              ),
                              if (index < _selectedStations.length - 1)
                                Padding(
                                  padding: EdgeInsets.only(left: 28),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 2,
                                        height: 20,
                                        color: Color(0xFFE01F31),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),

           
          Container(
            padding: EdgeInsets.all(16),
            color: Color(0xFFEEECE4),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveRoute,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE01F31),
                ),
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Confirm', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Footer(),
    );
  }
}

class RouteDetailPage extends StatefulWidget {
  final String routeId;
  final String routeName;
  final List<Map<String, String>> stations;

  RouteDetailPage({required this.routeId, required this.routeName, required this.stations});

  @override
  _RouteDetailPageState createState() => _RouteDetailPageState();
}

class _RouteDetailPageState extends State<RouteDetailPage> {
  bool _isDeleting = false;

  Future<void> _deleteRoute() async {
     
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Route'),
        content: Text('Are you sure you want to delete "${widget.routeName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('userRoutes')
          .doc(widget.routeId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Route deleted successfully')),
      );
      Navigator.pop(context, true);  
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete route')),
      );
    } finally {
      setState(() {
        _isDeleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text(widget.routeName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
             
            Center(
              child: Container(
                color: Colors.black,
                padding: EdgeInsets.all(8.0),
                child: Center(
                  child: Text(
                    'Start',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.0),

            
            Expanded(
              child: ListView.separated(
                itemCount: widget.stations.length,
                separatorBuilder: (context, index) => Column(
                  children: [
                    SizedBox(height: 8),
                    Container(
                      width: 4,
                      height: 30,
                      color: Color(0xFFE01F31),
                    ),
                    SizedBox(height: 8),
                  ],
                ),
                itemBuilder: (context, index) {
                  final station = widget.stations[index];
                  final isMrt = station['type'] == 'mrt';
                  final stationName = station['name']!;
                  
                  return Center(
                    child: GestureDetector(
                      onTap: () async {
                        // Navigate to appropriate detail page
                        if (isMrt) {
                          // Find all MRT station records for this station
                          QuerySnapshot mrtSnapshot = await FirebaseFirestore.instance
                              .collection('mrtStations')
                              .where('mrt_station_english', isEqualTo: stationName)
                              .get();
                          
                          if (mrtSnapshot.docs.isNotEmpty) {
                            // Load MRT lines mapping for colors and names
                            QuerySnapshot linesSnapshot = await FirebaseFirestore.instance
                                .collection('mrtLines')
                                .get();

                            Map<String, String> nameToCode = {};
                            Map<String, String> codeToName = {};
                            Map<String, Color> lineColors = {};
                            
                            const Map<String, Color> mrtCodeColors = {
                              "NSL": Colors.red,
                              "EWL": Color(0xFF009645),
                              "NEL": Colors.purple,
                              "CCL": Colors.orange,
                              "DTL": Colors.blue,
                              "TEL": Colors.brown,
                              "BP": Colors.grey,
                              "SK": Colors.grey,
                              "PG": Colors.grey,
                            };

                            for (var doc in linesSnapshot.docs) {
                              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                              String mrtCode = (data['mrtCode'] ?? '').toString().trim();
                              String mrtName = (data['mrtName'] ?? '').toString().trim();

                              if (mrtCode.isNotEmpty && mrtName.isNotEmpty) {
                                nameToCode[mrtName] = mrtCode;
                                codeToName[mrtCode] = mrtName;
                                lineColors[mrtCode] = mrtCodeColors[mrtCode] ?? Colors.grey;
                              }
                            }

                            // Group the data properly for MrtDetailPage
                            Set<String> linesSet = {};
                            Set<String> codesSet = {};
                            
                            for (var doc in mrtSnapshot.docs) {
                              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                              String lineEnglish = (data['mrt_line_english'] ?? '').toString().trim();
                              String stnCode = data['stn_code'] ?? '';
                              
                              String lineCode = nameToCode[lineEnglish] ?? lineEnglish;
                              if (lineCode.isNotEmpty) linesSet.add(lineCode);
                              if (stnCode.isNotEmpty) codesSet.add(stnCode);
                            }
                            
                            Map<String, dynamic> stationData = {
                              'station_english': stationName,
                              'lines': linesSet.toList(),
                              'codes': codesSet.toList(),
                            };
                            
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MrtDetailPage(
                                  stationData: stationData,
                                  lineColors: lineColors,
                                  codeToName: codeToName,
                                ),
                              ),
                            );
                          }
                        } else {
                          // Find bus stop data
                          QuerySnapshot busSnapshot = await FirebaseFirestore.instance
                              .collection('busService')
                              .where('description', isEqualTo: stationName)
                              .limit(1)
                              .get();
                          
                          if (busSnapshot.docs.isNotEmpty) {
                            var doc = busSnapshot.docs.first;
                            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                            
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BusDetailPage(
                                  busStopCode: data['bus_stop_code'] ?? '',
                                  busStopName: data['description'] ?? '',
                                  roadName: data['road_name'] ?? '',
                                  buses: List<String>.from(data['services'] ?? []),
                                ),
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        color: Colors.grey[300],
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isMrt ? Icons.train : Icons.directions_bus,
                              color: Color(0xFFE01F31),
                            ),
                            SizedBox(width: 8),
                            Text(
                              stationName,
                              style: TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 16.0),
            
            Center(
              child: Container(
                color: Colors.black,
                padding: EdgeInsets.all(8.0),
                child: Center(
                  child: Text(
                    'Arrived',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),

            SizedBox(height: 16.0),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isDeleting ? null : _deleteRoute,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: _isDeleting
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Delete Route', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Footer(),
    );
  }
}

class Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFFE01F31),
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          IconButton(
            icon: Icon(FontAwesome.home, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountPage()),
              );
            },
          ),

          IconButton(
            icon: Icon(FontAwesome.train, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MrtPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(FontAwesome.bus, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BusPage()),
              );
            },
          ),

          IconButton(
            icon: Icon(FontAwesome.info_circle, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AboutPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class MrtPage extends StatefulWidget {
  @override
  _MrtPageState createState() => _MrtPageState();
}

class _MrtPageState extends State<MrtPage> {
  List<Map<String, dynamic>> _groupedStations = [];
  List<Map<String, dynamic>> _filteredStations = [];
  Set<String> _allLines = {};
  List<String> _selectedLines = [];
  TextEditingController searchController = TextEditingController();
  bool _isLoading = true;

  // Loaded from Firestore mrtLines collection
  Map<String, Color> lineColors = {};
  Map<String, String> _nameToCode = {};
  Map<String, String> _codeToName = {};
  Set<String> _favoriteMrtStations = {};

  // mrtCode -> Color mapping
  static const Map<String, Color> _mrtCodeColors = {
    "NSL": Colors.red,
    "EWL": Color(0xFF009645),
    "NEL": Colors.purple,
    "CCL": Colors.orange,
    "DTL": Colors.blue,
    "TEL": Colors.brown,
    "BP": Colors.grey,
    "SK": Colors.grey,
    "PG": Colors.grey,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadMrtLines();
    await _loadFavorites();
    await _loadStations();
  }

  Future<void> _loadFavorites() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('userFavorites')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          setState(() {
            _favoriteMrtStations = Set<String>.from(data['mrtStations'] ?? []);
          });
        }
      }
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

  Future<void> _loadMrtLines() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('mrtLines')
          .get();

      Map<String, String> nameToCode = {};
      Map<String, String> codeToName = {};
      Map<String, Color> colors = {};

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String mrtCode = (data['mrtCode'] ?? '').toString().trim();
        String mrtName = (data['mrtName'] ?? '').toString().trim();

        if (mrtCode.isNotEmpty && mrtName.isNotEmpty) {
          nameToCode[mrtName] = mrtCode;
          codeToName[mrtCode] = mrtName;
          colors[mrtCode] = _mrtCodeColors[mrtCode] ?? Colors.grey;
        }
      }

      setState(() {
        _nameToCode = nameToCode;
        _codeToName = codeToName;
        lineColors = colors;
      });
    } catch (e) {
      // Fallback: lineColors stays empty, will use grey
    }
  }

  Future<void> _loadStations() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('mrtStations')
          .get();

      Map<String, Map<String, dynamic>> grouped = {};
      Set<String> lines = {};

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String stationEnglish = data['mrt_station_english'] ?? '';
        String lineEnglish = (data['mrt_line_english'] ?? '').toString().trim();
        String stnCode = data['stn_code'] ?? '';

        // Convert line name to mrtCode using Firestore mapping
        String lineCode = _nameToCode[lineEnglish] ?? lineEnglish;

        if (lineCode.isNotEmpty) {
          lines.add(lineCode);
        }

        if (grouped.containsKey(stationEnglish)) {
          if (!grouped[stationEnglish]!['lines'].contains(lineCode)) {
            grouped[stationEnglish]!['lines'].add(lineCode);
          }
          grouped[stationEnglish]!['codes'].add(stnCode);
        } else {
          grouped[stationEnglish] = {
            'station_english': stationEnglish,
            'lines': [lineCode],
            'codes': [stnCode],
          };
        }
      }

      setState(() {
        _allLines = lines;
        _groupedStations = grouped.values.toList();
        _sortStations();
        _filteredStations = _groupedStations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load MRT stations')),
      );
    }
  }

  void _sortStations() {
    _groupedStations.sort((a, b) {
      bool aIsFav = _favoriteMrtStations.contains(a['station_english']);
      bool bIsFav = _favoriteMrtStations.contains(b['station_english']);
      
      if (aIsFav && !bIsFav) return -1;
      if (!aIsFav && bIsFav) return 1;
      return a['station_english'].compareTo(b['station_english']);
    });
  }

  void _filterStations(String query) {
    setState(() {
      _filteredStations = _groupedStations.where((station) {
        final matchesQuery = query.isEmpty ||
            station['station_english'].toLowerCase().contains(query.toLowerCase()) ||
            (station['codes'] as List).any((code) =>
                code.toString().toLowerCase().contains(query.toLowerCase()));
        final matchesLines = _selectedLines.isEmpty ||
            _selectedLines.any((line) =>
                (station['lines'] as List).contains(line));
        return matchesQuery && matchesLines;
      }).toList();
      
      // Sort to show favorites on top
      _filteredStations.sort((a, b) {
        bool aIsFav = _favoriteMrtStations.contains(a['station_english']);
        bool bIsFav = _favoriteMrtStations.contains(b['station_english']);
        
        if (aIsFav && !bIsFav) return -1;
        if (!aIsFav && bIsFav) return 1;
        return a['station_english'].compareTo(b['station_english']);
      });
    });
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<String> sortedLines = _allLines.toList()..sort();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Filter by MRT Line',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: sortedLines.map((line) {
                      String displayName = _codeToName.containsKey(line)
                          ? '$line (${_codeToName[line]})'
                          : line;
                      return CheckboxListTile(
                        title: Text(displayName),
                        activeColor: lineColors[line] ?? Colors.grey,
                        value: _selectedLines.contains(line),
                        onChanged: (bool? value) {
                          setModalState(() {
                            if (value == true) {
                              _selectedLines.add(line);
                            } else {
                              _selectedLines.remove(line);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      _filterStations(searchController.text);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFE01F31),
                    ),
                    child: Text('Apply Filters', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text('MRT'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search station name or code',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) {
                      _filterStations(value);
                    },
                  ),
                ),
                SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: () {
                    _filterStations(searchController.text);
                  },
                  child: Icon(Icons.search),
                ),
                SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: _showFilterDialog,
                  child: Text('Filter'),
                ),
              ],
            ),
          ),
          if (_selectedLines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Wrap(
                spacing: 4.0,
                children: _selectedLines.map((line) {
                  return Chip(
                    label: Text(line, style: TextStyle(color: Colors.white, fontSize: 12)),
                    backgroundColor: lineColors[line] ?? Colors.grey,
                    deleteIconColor: Colors.white,
                    onDeleted: () {
                      setState(() {
                        _selectedLines.remove(line);
                        _filterStations(searchController.text);
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _filteredStations.isEmpty
                    ? Center(child: Text('No stations found'))
                    : ListView.builder(
                itemCount: _filteredStations.length,
                itemBuilder: (context, index) {
                  final station = _filteredStations[index];
                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MrtDetailPage(
                            stationData: station,
                            lineColors: lineColors,
                            codeToName: _codeToName,
                          ),
                        ),
                      );
                      // Reload favorites after returning from detail page
                      await _loadFavorites();
                      _filterStations(searchController.text);
                    },
                    child: StationCard(
                      stationData: station,
                      lineColors: lineColors,
                      codeToName: _codeToName,
                      isFavorite: _favoriteMrtStations.contains(station['station_english']),
                    ),
                  );
                },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: Footer(),
    );
  }
}

class StationCard extends StatelessWidget {
  final Map<String, dynamic> stationData;
  final Map<String, Color> lineColors;
  final Map<String, String> codeToName;
  final bool isFavorite;

  StationCard({
    required this.stationData,
    required this.lineColors,
    required this.codeToName,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    final String stationEnglish = stationData['station_english'] ?? '';
    final List<dynamic> lines = stationData['lines'] ?? [];
    final List<dynamic> codes = stationData['codes'] ?? [];

    return Column(
      children: [
        Divider(thickness: 2),
        Card(
          margin: EdgeInsets.all(8.0),
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.train, color: Color(0xFFE01F31), size: 36),
                if (isFavorite) ...[
                  SizedBox(width: 8),
                  Icon(Icons.favorite, color: Colors.red, size: 16),
                ],
              ],
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stationEnglish,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4.0),
                Wrap(
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: codes.map((code) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        code.toString(),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 4.0),
                Wrap(
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: lines.map((line) {
                    String lineName = line.toString().trim();
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: lineColors[lineName] ?? Colors.grey,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        lineName,
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MrtDetailPage extends StatefulWidget {
  final Map<String, dynamic> stationData;
  final Map<String, Color> lineColors;
  final Map<String, String> codeToName;

  MrtDetailPage({required this.stationData, required this.lineColors, required this.codeToName});

  @override
  _MrtDetailPageState createState() => _MrtDetailPageState();
}

class _MrtDetailPageState extends State<MrtDetailPage> {
  bool isFavorite = false;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng _initialLocation = LatLng(1.3521, 103.8198); // Default Singapore location
  bool _isLoadingMap = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
    _loadStationLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadStationLocation() async {
    try {
      String stationName = widget.stationData['station_english'];
      
      // Query Firestore for the first station record to get coordinates
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('mrtStations')
          .where('mrt_station_english', isEqualTo: stationName)
          .limit(1)
          .get();
      
      double lat = 1.3521;  // Default Singapore latitude
      double lng = 103.8198;  // Default Singapore longitude
      
      if (snapshot.docs.isNotEmpty) {
        Map<String, dynamic> data = snapshot.docs.first.data() as Map<String, dynamic>;
        
        // Try GeoPoint 'location' field first
        dynamic location = data['location'];
        if (location is GeoPoint) {
          lat = location.latitude;
          lng = location.longitude;
        } else if (data['latitude'] != null && data['longitude'] != null) {
          lat = (data['latitude'] as num).toDouble();
          lng = (data['longitude'] as num).toDouble();
        }
      }
      
      LatLng stationLocation = LatLng(lat, lng);
      
      setState(() {
        _initialLocation = stationLocation;
        _markers.add(
          Marker(
            markerId: MarkerId(stationName),
            position: stationLocation,
            infoWindow: InfoWindow(
              title: stationName,
              snippet: 'MRT Station Location',
            ),
          ),
        );
        _isLoadingMap = false;
      });
    } catch (e) {
      print('Error loading station location: $e');
      setState(() {
        _isLoadingMap = false;
      });
    }
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('userFavorites')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          Set<String> favorites = Set<String>.from(data['mrtStations'] ?? []);
          setState(() {
            isFavorite = favorites.contains(widget.stationData['station_english']);
          });
        }
      }
    } catch (e) {
      print('Error loading favorite status: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      String stationName = widget.stationData['station_english'];
      DocumentReference docRef = FirebaseFirestore.instance
          .collection('userFavorites')
          .doc(user.uid);

      if (isFavorite) {
        await docRef.set({
          'mrtStations': FieldValue.arrayRemove([stationName])
        }, SetOptions(merge: true));
      } else {
        await docRef.set({
          'mrtStations': FieldValue.arrayUnion([stationName])
        }, SetOptions(merge: true));
      }

      setState(() {
        isFavorite = !isFavorite;
      });
    } catch (e) {
      print('Error toggling favorite: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update favorite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String stationEnglish = widget.stationData['station_english'] ?? '';
    final List<dynamic> lines = widget.stationData['lines'] ?? [];
    final List<dynamic> codes = widget.stationData['codes'] ?? [];

    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text(stationEnglish),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Icon(Icons.train, color: Color(0xFFE01F31), size: 64),
                    SizedBox(height: 8.0),
                    Text(
                      stationEnglish,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.0),
              // Map Section
              Text(
                'Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Divider(thickness: 2),
              _isLoadingMap
                  ? Center(child: CircularProgressIndicator())
                  : Container(
                      height: 300,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: GoogleMap(
                          onMapCreated: (GoogleMapController controller) {
                            _mapController = controller;
                          },
                          initialCameraPosition: CameraPosition(
                            target: _initialLocation,
                            zoom: 15.0,
                          ),
                          markers: _markers,
                          myLocationButtonEnabled: false,
                          myLocationEnabled: false,
                        ),
                      ),
                    ),
              SizedBox(height: 16.0),
              Text(
                'Station Codes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Divider(thickness: 2),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: codes.map((code) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    child: Text(
                      code.toString(),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.0),
              Text(
                'MRT Lines',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Divider(thickness: 2),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(lines.length, (index) {
                  String lineCode = lines[index].toString().trim();
                  String fullName = widget.codeToName.containsKey(lineCode)
                      ? '$lineCode (${widget.codeToName[lineCode]})'
                      : lineCode;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: widget.lineColors[lineCode] ?? Colors.grey,
                            shape: BoxShape.circle,
                          ),
                          
                        ),
                        SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            fullName,
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.black,
            ),
            onPressed: _toggleFavorite,
          ),
          Footer(),
        ],
      ),
    );
  }
}

class BusPage extends StatefulWidget {
  @override
  _BusPageState createState() => _BusPageState();
}

class _BusPageState extends State<BusPage> {
  List<Map<String, dynamic>> _allBusStops = [];
  List<Map<String, dynamic>> _filteredBusStops = [];
  Map<String, List<String>> _busStopBuses = {};
  Set<String> _allBusServices = {};
  List<String> selectedBuses = [];
  TextEditingController searchController = TextEditingController();
  bool _isLoading = true;
  Set<String> _favoriteBusStops = {};

  @override
  void initState() {
    super.initState();
    _loadBusData();
  }

  Future<void> _loadFavorites() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('userFavorites')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          setState(() {
            _favoriteBusStops = Set<String>.from(data['busStops'] ?? []);
          });
        }
      }
    } catch (e) {
      print('Error loading bus favorites: $e');
    }
  }

  Future<void> _loadBusData() async {
    await _loadFavorites();
    try {
      // Load from busService collection (merged data with services array)
      QuerySnapshot serviceSnapshot = await FirebaseFirestore.instance
          .collection('busService')
          .get();

      List<Map<String, dynamic>> stops = [];
      Map<String, List<String>> stopBuses = {};
      Set<String> allServices = {};

      for (var doc in serviceSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String busStopCode = (data['bus_stop_code'] ?? '').toString().trim();
        String roadName = (data['road_name'] ?? '').toString().trim();
        String description = (data['description'] ?? '').toString().trim();
        
        // Get the services array directly from the document
        List<String> services = [];
        if (data['services'] != null) {
          services = List<String>.from(data['services']);
        }

        stops.add({
          'bus_stop_code': busStopCode,
          'road_name': roadName,
          'description': description,
        });

        if (busStopCode.isNotEmpty && services.isNotEmpty) {
          // Sort the services numerically where possible
          List<String> sorted = services.toList()
            ..sort((a, b) {
              int? aNum = int.tryParse(a);
              int? bNum = int.tryParse(b);
              if (aNum != null && bNum != null) return aNum.compareTo(bNum);
              return a.compareTo(b);
            });
          stopBuses[busStopCode] = sorted;
          allServices.addAll(services);
        }
      }

      _sortBusStops(stops);

      print('Loaded ${stops.length} bus stops from busService collection');
      print('Loaded ${stopBuses.length} stop-to-bus mappings');
      print('Total bus services: ${allServices.length}');
      if (stops.isNotEmpty) {
        String sampleCode = stops.first['bus_stop_code'];
        print('Sample stop code: "$sampleCode", buses: ${stopBuses[sampleCode]}');
      }

      setState(() {
        _allBusStops = stops;
        _filteredBusStops = stops;
        _busStopBuses = stopBuses;
        _allBusServices = allServices;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading bus data: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bus data: $e')),
      );
    }
  }

  void _sortBusStops(List<Map<String, dynamic>> stops) {
    stops.sort((a, b) {
      bool aIsFav = _favoriteBusStops.contains(a['bus_stop_code']);
      bool bIsFav = _favoriteBusStops.contains(b['bus_stop_code']);
      
      if (aIsFav && !bIsFav) return -1;
      if (!aIsFav && bIsFav) return 1;
      return a['description'].toString().compareTo(b['description'].toString());
    });
  }

  void _filterBusStops(String query) {
    print('Filtering: query="$query", selectedBuses=$selectedBuses');
    print('Total bus stops: ${_allBusStops.length}, busStopBuses entries: ${_busStopBuses.length}');

    setState(() {
      _filteredBusStops = _allBusStops.where((stop) {
        String desc = stop['description'].toString().toLowerCase();
        String code = stop['bus_stop_code'].toString().trim();
        String road = stop['road_name'].toString().toLowerCase();
        String q = query.toLowerCase();

        final matchesQuery = query.isEmpty ||
            desc.contains(q) ||
            code.toLowerCase().contains(q) ||
            road.contains(q);

        final List<String> busesAtStop = (_busStopBuses[code] ?? []).cast<String>();

        final matchesBuses = selectedBuses.isEmpty ||
            selectedBuses.any((bus) => busesAtStop.contains(bus));

        return matchesQuery && matchesBuses;
      }).toList();
      
      // Sort to show favorites on top
      _sortBusStops(_filteredBusStops);
    });
    print('Filter result: ${_filteredBusStops.length} stops');
  }

  void showFilterDialog() {
    List<String> sortedServices = _allBusServices.toList()
      ..sort((a, b) {
        int? aNum = int.tryParse(a);
        int? bNum = int.tryParse(b);
        if (aNum != null && bNum != null) return aNum.compareTo(bNum);
        return a.compareTo(b);
      });

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Filter by Bus Service',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.all(16.0),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8.0,
                      crossAxisSpacing: 8.0,
                      childAspectRatio: 2,
                    ),
                    itemCount: sortedServices.length,
                    itemBuilder: (context, index) {
                      final bus = sortedServices[index];
                      final isSelected = selectedBuses.contains(bus);

                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            if (isSelected) {
                              selectedBuses.remove(bus);
                            } else {
                              selectedBuses.add(bus);
                            }
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.green : Colors.white,
                            border: Border.all(color: Colors.black),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Text(
                            bus,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      _filterBusStops(searchController.text);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFE01F31),
                    ),
                    child: Text('Apply Filters', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text('Bus'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search bus stop name or road',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) {
                      _filterBusStops(value);
                    },
                  ),
                ),
                SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: () {
                    _filterBusStops(searchController.text);
                  },
                  child: Icon(Icons.search),
                ),
                SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: showFilterDialog,
                  child: Text('Filter'),
                ),
              ],
            ),
          ),
          if (selectedBuses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Wrap(
                spacing: 4.0,
                children: selectedBuses.map((bus) {
                  return Chip(
                    label: Text(bus, style: TextStyle(color: Colors.white, fontSize: 12)),
                    backgroundColor: Colors.green,
                    deleteIconColor: Colors.white,
                    onDeleted: () {
                      setState(() {
                        selectedBuses.remove(bus);
                        _filterBusStops(searchController.text);
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _filteredBusStops.isEmpty
                    ? Center(child: Text('No bus stops found'))
                    : ListView.builder(
                  itemCount: _filteredBusStops.length,
                  itemBuilder: (context, index) {
                    final stop = _filteredBusStops[index];
                    final String busStopCode = stop['bus_stop_code'].toString().trim();
                    final String desc = stop['description'].toString();
                    final String roadName = stop['road_name'].toString();
                    final List<String> buses = _busStopBuses[busStopCode] ?? [];
                    
                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BusDetailPage(
                              busStopCode: busStopCode,
                              busStopName: desc,
                              roadName: roadName,
                              buses: buses,
                            ),
                          ),
                        );
                        // Reload favorites after returning
                        await _loadFavorites();
                        _filterBusStops(searchController.text);
                      },
                      child: BusStopCard(
                        busStopCode: busStopCode,
                        busStopName: desc,
                        roadName: roadName,
                        buses: buses,
                        isFavorite: _favoriteBusStops.contains(busStopCode),
                      ),
                    );
                  },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: Footer(),
    );
  }
}

class BusStopCard extends StatelessWidget {
  final String busStopCode;
  final String busStopName;
  final String roadName;
  final List<String> buses;
  final bool isFavorite;

  BusStopCard({
    required this.busStopCode,
    required this.busStopName,
    required this.roadName,
    required this.buses,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(thickness: 2),
        Card(
          margin: EdgeInsets.all(8.0),
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.directions_bus, color: Color(0xFFE01F31), size: 36),
                if (isFavorite) ...[
                  SizedBox(width: 8),
                  Icon(Icons.favorite, color: Colors.red, size: 16),
                ],
              ],
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  busStopName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  roadName,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                SizedBox(height: 4.0),
                Wrap(
                  spacing: 4.0,
                  runSpacing: 4.0,
                  children: buses.take(10).map((bus) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        bus,
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    );
                  }).toList()
                  ..addAll(buses.length > 10
                      ? [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: Text(
                              '+${buses.length - 10}',
                              style: TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          )
                        ]
                      : []),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class BusDetailPage extends StatefulWidget {
  final String busStopCode;
  final String busStopName;
  final String roadName;
  final List<String> buses;

  BusDetailPage({
    required this.busStopCode,
    required this.busStopName,
    required this.roadName,
    required this.buses,
  });

  @override
  _BusDetailPageState createState() => _BusDetailPageState();
}

class _BusDetailPageState extends State<BusDetailPage> {
  bool isFavorite = false;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng _initialLocation = LatLng(1.3521, 103.8198); // Default Singapore location
  bool _isLoadingMap = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
    _loadBusStopLocation();
  }

  Future<void> _loadBusStopLocation() async {
    try {
      // Query Firestore for the bus stop to get coordinates
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('busService')
          .where('bus_stop_code', isEqualTo: widget.busStopCode)
          .limit(1)
          .get();
      
      double lat = 1.3521;
      double lng = 103.8198;
      
      if (snapshot.docs.isNotEmpty) {
        Map<String, dynamic> data = snapshot.docs.first.data() as Map<String, dynamic>;
        
        // Get location from Firestore (GeoPoint)
        dynamic location = data['location'];
        if (location is GeoPoint) {
          lat = location.latitude;
          lng = location.longitude;
        }
      }
      
      LatLng busStopLocation = LatLng(lat, lng);
      
      setState(() {
        _initialLocation = busStopLocation;
        _markers.add(
          Marker(
            markerId: MarkerId(widget.busStopCode),
            position: busStopLocation,
            infoWindow: InfoWindow(
              title: widget.busStopName,
              snippet: 'Bus Stop Location',
            ),
          ),
        );
        _isLoadingMap = false;
      });
    } catch (e) {
      print('Error loading bus stop location: $e');
      setState(() {
        _isLoadingMap = false;
      });
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('userFavorites')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          Set<String> favorites = Set<String>.from(data['busStops'] ?? []);
          setState(() {
            isFavorite = favorites.contains(widget.busStopCode);
          });
        }
      }
    } catch (e) {
      print('Error loading bus favorite status: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      String busStopCode = widget.busStopCode;
      DocumentReference docRef = FirebaseFirestore.instance
          .collection('userFavorites')
          .doc(user.uid);

      if (isFavorite) {
        await docRef.set({
          'busStops': FieldValue.arrayRemove([busStopCode])
        }, SetOptions(merge: true));
      } else {
        await docRef.set({
          'busStops': FieldValue.arrayUnion([busStopCode])
        }, SetOptions(merge: true));
      }

      setState(() {
        isFavorite = !isFavorite;
      });
    } catch (e) {
      print('Error toggling bus favorite: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update favorite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text(widget.busStopName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Icon(Icons.directions_bus, color: Color(0xFFE01F31), size: 64),
                    SizedBox(height: 8.0),
                    Text(
                      widget.busStopName,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.roadName,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.0),
              // Map Section
              Text(
                'Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Divider(thickness: 2),
              _isLoadingMap
                  ? Center(child: CircularProgressIndicator())
                  : Container(
                      height: 300,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: GoogleMap(
                          onMapCreated: (GoogleMapController controller) {
                            _mapController = controller;
                          },
                          initialCameraPosition: CameraPosition(
                            target: _initialLocation,
                            zoom: 15.0,
                          ),
                          markers: _markers,
                          myLocationButtonEnabled: false,
                          myLocationEnabled: false,
                        ),
                      ),
                    ),
              SizedBox(height: 16.0),
              Text(
                'Bus Services',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Divider(thickness: 2),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: widget.buses.map((bus) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    child: Text(
                      bus,
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.black,
            ),
            onPressed: _toggleFavorite,
          ),
          Footer(),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEECE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFE01F31),
        title: Text('About Us'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              SizedBox(
                width: 100, 
                height: 100, 
                child: Image.asset('assets/logo.png'),
              ),
              SizedBox(height: 20),

              Text(
                'Application Info',
                style: TextStyle( fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'TransitEase, an application made to provide you the realtime transport information, authorized by the Singapore government. Hope you have a pleasant journey!',
                  textAlign: TextAlign.left,
                ),
              ),
              SizedBox(height: 20),

              Text(
                'Company Info',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Water Bridge Information Technic, located at 23 Jurong East St 15, Singapore. We dedicate to share the information to everyone.',
                  textAlign: TextAlign.left,
                ),
              ),
              SizedBox(height: 20),

              Text(
                'Developer Info',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Developed by a passionate team of software engineers dedicated to improving public transportation experiences.',
                  textAlign: TextAlign.left,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Contact',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Email button
                    ElevatedButton.icon(
                      onPressed: () async {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: 'Transitease@outlook.com',
                          query: 'subject=TransitEase Feedback',
                        );
                        if (await canLaunchUrl(emailUri)) {
                          await launchUrl(emailUri);
                        }
                      },
                      icon: Icon(Icons.email, color: Colors.white),
                      label: Text('Email: Transitease@outlook.com', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFE01F31),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    SizedBox(height: 12),
                    // Phone button
                    ElevatedButton.icon(
                      onPressed: () async {
                        final Uri phoneUri = Uri(scheme: 'tel', path: '+6590276012');
                        if (await canLaunchUrl(phoneUri)) {
                          await launchUrl(phoneUri);
                        }
                      },
                      icon: Icon(Icons.phone, color: Colors.white),
                      label: Text('Call: 9027 6012', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFE01F31),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    SizedBox(height: 12),
                    // Address text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, color: Color(0xFFE01F31)),
                        SizedBox(width: 8),
                        Text(
                          '14 Woodlands St 12 Dr 405',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Footer(),
    );
  }
}
