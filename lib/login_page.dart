import 'package:flutter/material.dart';
import'package:supabase_flutter/supabase_flutter.dart'; 

import 'signup_page.dart';
import 'auth_service.dart';

class LoginPage extends StatefulWidget {
    const LoginPage({super.key});

    @override
    State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    bool isLoading = false;
    bool hidePassword = true;
    bool isGoogleLoading = false;

    final Color blue = const Color(0xFFB1D1D7);
    final Color green = const Color(0xFF789B4F);
    final Color orange = const Color(0xFFE49A24);

    Future<void> loginUser() async {
        final email = emailController.text.trim();
        final password = passwordController.text;

        if (email.isEmpty || password.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter your email and password.'),
                ),
            );
            return;
        }

        setState(() => isLoading = true);
        try {
            await Supabase.instance.client.auth.signInWithPassword(
                email: email,
                password: password,
            );

            // AuthGate automatically opens the home page.
        } on AuthException catch (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error.message)),
            );
        } catch (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Login failed: $error')),
            );
        } finally {
            if (mounted) {
                setState(() => isLoading = false);
            }
        }
    }

Future<void> signInWithGoogle() async {
    setState(() => isGoogleLoading = true);

    try {
        await AuthService.signInWithGoogle();

        // AuthGate automatically opens the home page.
    } on AuthException catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.message)),
        );
    } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Google sign-in failed: $error')),
        );
    } finally {
        if (mounted) {
            setState(() => isGoogleLoading = false);
        }
    }
}

    @override
    void dispose() {
        emailController.dispose();
        passwordController.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [   //WELCOME SECTION
                        Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(22, 35, 22, 30),
                            decoration: BoxDecoration(
                                color: blue,
                                borderRadius: BorderRadius.circular(25),
                            ),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    const Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 45,
                                        color: Colors.black87,
                                    ),
                                    const SizedBox(height: 35),
                                    const Text(
                                        'Welcome back !!', 
                                        style: TextStyle(
                                            fontSize: 31,
                                            fontFamily: 'Georgia',
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                        'Your favourite shoes are waiting for you.',
                                        style: TextStyle(fontSize: 14),
                                    ),
                                ],
                            ),
                        ),
                        const SizedBox(height: 35),
                        const Text(
                            'Login to your account.',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                            ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                            'Enter your details to continue shopping.',
                            style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                            'Email address',
                            style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 9),
                        TextField( 
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                                hintText: 'Enter your email',
                                prefixIcon: const Icon(Icons.email_outlined),
                                filled: true,
                                fillColor: const Color(0xFFF5F5F5),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                ),
                            ),
                        ),

                        const SizedBox(height: 22),
                        const Text(
                            'Password',
                            style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 9),
                        TextField(
                            controller: passwordController,
                            obscureText: hidePassword,
                            decoration: InputDecoration(
                                hintText: 'Enter your password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                    icon: Icon(
                                        hidePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    ),
                                    onPressed: () {
                                        setState(() {
                                            hidePassword = !hidePassword;
                                        });
                                    },
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF5F5F5),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                ),
                            ),
                        ),

                        const SizedBox(height: 30),
                        SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                                onPressed: isLoading ? null : loginUser,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                    ),
                                ),
                                child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                )
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                    ),
                                ),
                            ),
                        ),
                        const SizedBox(height: 22),

const Center(
    child: Text(
        'OR',
        style: TextStyle(color: Colors.grey),
    ),
),

const SizedBox(height: 22),

SizedBox(
    width: double.infinity,
    height: 54,
    child: OutlinedButton.icon(
        onPressed: (isLoading || isGoogleLoading)
            ? null
            : signInWithGoogle,
        icon: isGoogleLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2,
                ),
            )
            : const Icon(
                Icons.g_mobiledata,
                size: 32,
            ),
        label: const Text('Continue with Google'),
        style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black,
            side: const BorderSide(color: Colors.grey),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
            ),
        ),
    ),
),

const SizedBox(height: 22),

                        const SizedBox(height: 22),
                        Center(
                            child: Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                    const Text("Dont have an account? "),
                                    GestureDetector(
                                        onTap: () {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) => const SignupPage(),
                                                ),
                                            );
                                        },
                                        child: Text(
                                            'Sign up',
                                            style: TextStyle(
                                                color: green,
                                                fontWeight: FontWeight.bold,
                                            ),
                                        ),
                                    ),
                                ],
                            ),
                        ),

                        const SizedBox(height: 20),
                        ],
                    ),
                ),
            ),
        );
    }
}