import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';

import '../../provider/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>{

  bool showPass = false;

  final emailController = TextEditingController();
  final passController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: GestureDetector(
        onTap: (){
          FocusScope.of(context).unfocus();
        },
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                  color: Colors.black,
                  image: DecorationImage(
                    image: AssetImage('assets/wallpapers/login1.jpeg'),
                    fit: BoxFit.cover,
                  )
              ),
            ),
            Container(
              width: double.maxFinite,
              height: double.maxFinite,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black26.withAlpha(1),
                      Colors.black87, Colors.black, Colors.black, Colors.black
                    ],
                  )
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Welcome Back', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize:Adaptive.sp(23)),),
                  Text('Sign in to Continue with your fitness Journey', style: TextStyle(color: Colors.white54, fontSize:Adaptive.sp(16)),),
                  SizedBox(height: 5.h,),
                  TextField(
                    controller: emailController,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp
                    ),
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined, color: Colors.white38, size: 18.sp,),
                      labelStyle: TextStyle(color: Colors.white38, fontSize: 17.sp),
                      filled: true,
                      fillColor: Colors.grey.shade900,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                        borderSide: BorderSide(color: Colors.grey.shade800),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                        borderSide: BorderSide(color: Colors.white60),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h,),
                  TextField(
                    controller: passController,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp
                    ),
                    obscureText: !showPass,
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: Icon(Icons.lock_outline, color: Colors.white38, size: 18.sp,),
                      suffixIcon: GestureDetector(
                        onTap: (){
                          setState(() {
                            showPass = !showPass;
                          });
                        },
                        child: showPass ?  Icon(Icons.visibility_off, color: Colors.white38, size: 18.sp,) : Icon(Icons.visibility, color: Colors.white38, size: 18.sp,),
                      ),
                      labelStyle: TextStyle(color: Colors.white38, fontSize: 17.sp),
                      filled: true,
                      fillColor: Colors.grey.shade900,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                        borderSide: BorderSide(color: Colors.grey.shade800),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                        borderSide: BorderSide(color: Colors.white60),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h,),
                  SizedBox(
                    width: double.maxFinite,
                    child: GestureDetector(
                      onTap: () {

                      },
                      child: Text('Forgot Password?',textAlign: TextAlign.end ,style: TextStyle(color: Colors.white60),),),
                  ),
                  SizedBox(height: 2.h,),
                  GestureDetector(
                    onTap: () {
                      bool success = ref
                          .read(authProvider.notifier)
                          .login(emailController.text, passController.text);

                      if (success) {
                        context.go('/home');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          snackBarAnimationStyle: AnimationStyle(
                            // reverseCurve: Curves.easeOut,
                            // reverseDuration: Duration(milliseconds: 2000),
                            curve: Curves.fastEaseInToSlowEaseOut,
                            duration: Duration(milliseconds: 800),
                          ),
                          SnackBar(
                            content: BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.all(Radius.circular(15.w)),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(Radius.circular(15.w))
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Icon(Icons.info_outline, color: Colors.red.shade300,),
                                      SizedBox(width: 10,),
                                      const Text("Invalid Credentials", style: TextStyle(color: Colors.white),),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            padding: EdgeInsets.zero,
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.transparent,
                            margin:  EdgeInsets.only(
                              bottom: MediaQuery.of(context).size.height - 140,
                              left: 10,
                              right: 10,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                      ),
                      child: Center(child: Text('Login', style: TextStyle(fontSize: 17.sp ,color: Colors.white, fontWeight: FontWeight.w600),)),
                    ),
                  ),
                  SizedBox(height: 4.h,),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white38,
                          thickness: 0.5,
                          endIndent: 5.w,
                        ),
                      ),
                      Text('or continue with', style: TextStyle(color: Colors.white38),),
                      Expanded(
                        child: Divider(
                          color: Colors.white38,
                          thickness: 0.5,
                          indent: 5.w,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: (){
                          context.go('/responsive');
                        },
                        child: Container(
                          width: 30.w,
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          decoration: BoxDecoration(
                              color: Colors.grey.shade900,
                              borderRadius: BorderRadius.all(Radius.circular(5.w)),
                              border: Border.all(
                                  color: Colors.grey.shade800,
                                  width: 0.5
                              )
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FontAwesomeIcons.google, color: Colors.white, size: 16.sp,),
                              SizedBox(width: 2.w,),
                              Text('Google', style: TextStyle(fontSize: 16.sp ,color: Colors.white, fontWeight: FontWeight.w900),)
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: (){},
                        child: Container(
                          width: 30.w,
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          decoration: BoxDecoration(
                              color: Colors.grey.shade900,
                              borderRadius: BorderRadius.all(Radius.circular(5.w)),
                              border: Border.all(
                                  color: Colors.grey.shade800,
                                  width: 0.5
                              )
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FontAwesomeIcons.apple, color: Colors.white, size: 16.sp,),
                              SizedBox(width: 2.w,),
                              Text('Apple', style: TextStyle(fontSize: 16.sp ,color: Colors.white, fontWeight: FontWeight.w900),)
                            ],
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
            Positioned(
              bottom: 1.h,
              child: Container(
                width: 100.w,
                padding: EdgeInsets.only(bottom: 2.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 16.sp,
                      ),
                    ),
                    GestureDetector(
                      onTap: (){},
                      child: Text(
                        'Sign up',
                        style: TextStyle(
                            color: Colors.deepPurple,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400
                        ),
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }
}

  