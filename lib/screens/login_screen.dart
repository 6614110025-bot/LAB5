import 'package:flutter/material.dart';
import '../models/user_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // ✅ 1. สร้าง FocusNode เพื่อเช็คว่ากำลังพิมพ์อยู่ไหม
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  // ✅ 2. สร้างตัวแปรเช็คว่า User เคยแตะช่องนี้และกดออกไปหรือยัง
  bool _isEmailTouched = false;
  bool _isPasswordTouched = false;

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // ✅ 3. ใส่ Listener ดักจับตอนที่ Focus หลุด (User กดไปที่อื่น)
    _emailFocusNode.addListener(() {
      if (!_emailFocusNode.hasFocus) {
        setState(() {
          _isEmailTouched = true; // เริ่มตรวจสอบเมื่อกดออกจากช่อง
        });
      }
    });

    _passwordFocusNode.addListener(() {
      if (!_passwordFocusNode.hasFocus) {
        setState(() {
          _isPasswordTouched = true; // เริ่มตรวจสอบเมื่อกดออกจากช่อง
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    // ✅ อย่าลืม dispose FocusNode
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // ก่อนกดปุ่ม Login ให้ถือว่าทุกช่องถูกแตะแล้ว เพื่อให้แดงขึ้นถ้าผิด
    setState(() {
      _isEmailTouched = true;
      _isPasswordTouched = true;
    });

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      
      await Future.delayed(const Duration(seconds: 2));

      try {
        final user = User.mockUsers.firstWhere(
          (u) => u.email == _emailController.text && 
                 u.password == _passwordController.text,
        );

        setState(() {
          _isLoading = false;
        });

        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: user, 
        );

      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('อีเมลหรือรหัสผ่านไม่ถูกต้อง'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เข้าสู่ระบบ'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          // ❌ ลบ autovalidateMode: AutovalidateMode.onUserInteraction ออกจากตรงนี้
          // เราจะไปคุมที่ราย field แทน
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.account_circle,
                size: 100,
                color: Colors.indigo,
              ),
              const SizedBox(height: 32),

              // อีเมล
              TextFormField(
                controller: _emailController,
                focusNode: _emailFocusNode, // ✅ ผูก FocusNode
                keyboardType: TextInputType.emailAddress,
                // ✅ Logic การตรวจสอบ: ถ้าเคยแตะแล้วให้ตรวจ Realtime, ถ้ายังไม่แตะ(หรือกำลังพิมพ์ครั้งแรก) ปิดไว้ก่อน
                autovalidateMode: _isEmailTouched 
                    ? AutovalidateMode.onUserInteraction 
                    : AutovalidateMode.disabled,
                decoration: const InputDecoration(
                  labelText: 'อีเมล',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณากรอกอีเมล';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // รหัสผ่าน
              TextFormField(
                controller: _passwordController,
                focusNode: _passwordFocusNode, // ✅ ผูก FocusNode
                obscureText: _obscurePassword,
                // ✅ Logic การตรวจสอบแบบเดียวกัน
                autovalidateMode: _isPasswordTouched
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                decoration: InputDecoration(
                  labelText: 'รหัสผ่าน',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword 
                          ? Icons.visibility_off 
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณากรอกรหัสผ่าน';
                  }
                  return null;
                },
              ),
              
              // ... ส่วนอื่นๆ (Checkbox, ปุ่ม Login) เหมือนเดิม ...
              
              const SizedBox(height: 8),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                  ),
                  const Text('จดจำฉันไว้'),
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: const Text('ลืมรหัสผ่าน?'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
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
                    : const Text(
                        'เข้าสู่ระบบ',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('ยังไม่มีบัญชี? '),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: const Text('ลงทะเบียน'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}