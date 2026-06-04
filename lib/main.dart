import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lecture_10_exercises/screens/login_screen.dart';
import 'package:lecture_10_exercises/screens/home_screen.dart';

// Mock authentication for web testing when Firebase is not configured
bool _useMockAuth = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Try to initialize Firebase
    await Firebase.initializeApp();
    print('Firebase initialized successfully');
  } catch (e) {
    // If Firebase initialization fails (likely on web without proper config),
    // we'll use mock authentication for UI testing
    print('Firebase initialization failed: $e');
    print('Running with mock authentication for UI testing');
    _useMockAuth = true;
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Products Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: _useMockAuth ? const MockHomeScreen() : const FirebaseHomeScreen(),
    );
  }
}

// Screen for when Firebase is properly configured
class FirebaseHomeScreen extends StatelessWidget {
  const FirebaseHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (snapshot.hasData) {
          // User is logged in, show home screen with products
          return const HomeScreen();
        }
        
        // User is not logged in, show login screen
        return const LoginScreen();
      },
    );
  }
}

// Mock screen for web testing when Firebase is not configured
class MockHomeScreen extends StatefulWidget {
  const MockHomeScreen({super.key});

  @override
  State<MockHomeScreen> createState() => _MockHomeScreenState();
}

class _MockHomeScreenState extends State<MockHomeScreen> {
  bool _isLoggedIn = false;
  final List<Map<String, dynamic>> _mockProducts = [
    {'id': '1', 'name': 'Mock Product 1', 'price': 29.99, 'imageUrl': '', 'isFavorite': false},
    {'id': '2', 'name': 'Mock Product 2', 'price': 49.99, 'imageUrl': '', 'isFavorite': false},
    {'id': '3', 'name': 'Mock Product 3', 'price': 19.99, 'imageUrl': '', 'isFavorite': true},
    {'id': '4', 'name': 'Mock Product 4', 'price': 99.99, 'imageUrl': '', 'isFavorite': false},
    {'id': '5', 'name': 'Mock Product 5', 'price': 39.99, 'imageUrl': '', 'isFavorite': false},
    {'id': '6', 'name': 'Mock Product 6', 'price': 79.99, 'imageUrl': '', 'isFavorite': true},
  ];

  void _toggleFavorite(int index) {
    setState(() {
      _mockProducts[index]['isFavorite'] = !_mockProducts[index]['isFavorite'];
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _mockProducts[index]['isFavorite'] 
            ? 'Added to favorites (mock)' 
            : 'Removed from favorites (mock)',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return MockLoginScreen(
        onLogin: () {
          setState(() {
            _isLoggedIn = true;
          });
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products (Mock Mode)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              setState(() {
                _isLoggedIn = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mock logout successful'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockProducts.length,
        itemBuilder: (context, index) {
          final product = _mockProducts[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[200],
                    ),
                    child: const Icon(
                      Icons.shopping_bag,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['name']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${product['price']}',
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ID: ${product['id']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      product['isFavorite'] ? Icons.favorite : Icons.favorite_border,
                      color: product['isFavorite'] ? Colors.red : Colors.grey,
                      size: 28,
                    ),
                    onPressed: () => _toggleFavorite(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Mock login screen for web testing
class MockLoginScreen extends StatefulWidget {
  final VoidCallback onLogin;
  
  const MockLoginScreen({super.key, required this.onLogin});

  @override
  State<MockLoginScreen> createState() => _MockLoginScreenState();
}

class _MockLoginScreenState extends State<MockLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isLogin = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // Simulate API call delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Mock successful login
        widget.onLogin();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mock login successful - using demo data'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Mock Login' : 'Mock Register'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isLogin ? 'Mock Login Demo' : 'Mock Register Demo',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Text(
                'Firebase is not configured for web.\nUsing mock authentication for UI testing.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.orange),
              ),
              const SizedBox(height: 32),
              
              // Email field
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email (any email works)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Password field
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password (any password works)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(_isLogin ? 'Mock Login' : 'Mock Register'),
              ),
              const SizedBox(height: 16),
              
              // Toggle between login and register
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _isLogin = !_isLogin;
                          _errorMessage = '';
                        });
                      },
                child: Text(
                  _isLogin
                      ? 'Don\'t have an account? Mock Register'
                      : 'Already have an account? Mock Login',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
