import 'package:flutter/material.dart';
import '../services/pref_service.dart';
import 'home.dart';
import 'register.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userC = TextEditingController();
  final passC = TextEditingController();

  @override
  void dispose() {
    userC.dispose();
    passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'Halaman Login',
          style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height, 
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, 
            children: [

              Card(
                elevation: 10, 
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "LOGIN",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.orange.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Masukan username dan password anda",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),

                      TextField(
                        controller: userC,
                        decoration: InputDecoration(
                          labelText: "Username",
                          hintText: "Username",
                          prefixIcon: Icon(Icons.person_outline, color: Colors.orange.shade700),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none, 
                          ),
                          filled: true, 
                          fillColor:  Color.fromARGB(255, 245, 242, 235), 
                          focusedBorder: OutlineInputBorder( 
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.orange, width: 2),
                          ),
                          enabledBorder: OutlineInputBorder( 
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none, 
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
                        ),
                      ),
                      const SizedBox(height: 20),

                      TextField(
                        controller: passC,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: "Password",
                          hintText: "Masukkan password Anda",
                          prefixIcon: Icon(Icons.lock_outline, color: Colors.orange),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Color.fromARGB(255, 245, 242, 235),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.orange, width: 2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
                        ),
                      ),
                      const SizedBox(height: 30),

                      ElevatedButton(
                        onPressed: () async {
                          bool success = await PrefsService.login(userC.text, passC.text);
                          if (success) {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  HomePage()));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Login Gagal! Username atau password salah."))
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 55), 
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          elevation: 5,
                        ),
                        child: const Text(
                          "Login",
                          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 25),

                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Register())),
                        child: Text(
                          "Belum punya akun? Daftar Sekarang",
                          style: TextStyle(color: Colors.orange.shade700, fontSize: 16),
                        ),
                      )
                    ],
                  ),
                ),
              ),
        ],
          
          ),
        ),
      ),
    );
  }
}