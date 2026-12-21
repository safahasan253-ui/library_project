<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;
use App\Models\EmailOtp;
use App\Mail\OtpMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Carbon;

class AuthController extends Controller
{
    public function register(Request $request)
{
    $validated = $request->validate([
        'name' => 'required|string|max:255',

        'phone' => 'required|string|unique:users,phone',

        'email' => 'required|email|unique:users,email',

        'password' => 'required|string|min:8|confirmed',

        'role' => 'required|in:owner,borrower',
    ]);

    $user = User::create([
        'name' => $validated['name'],
        'phone' => $validated['phone'],
        'email' => $validated['email'],
        'password' => $validated['password'],
        'role' => $validated['role'],
    
    ]);
            $code = random_int(100000, 999999);
            EmailOtp::where('user_id', $user->id)->delete();
            EmailOtp::create([
    'user_id' => $user->id,
    'code' => Hash::make($code),
    'expires_at' => Carbon::now()->addMinutes(5),
]);
Mail::to($user->email)->send(new OtpMail((string) $code));


    return response()->json([
    'status' => true,
    'message' => 'Registration successful. Please check your email for the verification code.',
], 201);
}
public function verifyEmail(Request $request)
{
    // 1. التحقق من البيانات المدخلة
    $validated = $request->validate([
        'email' => 'required|email|exists:users,email',
        'code' => 'required|digits:6',
    ]);

    // 2. البحث عن المستخدم
    $user = User::where('email', $validated['email'])->first();
    if ($user->email_verified_at !== null) {
    return response()->json([
        'status' => false,
        'message' => 'Email is already verified.',
    ], 422);
}

    // 3. البحث عن أحدث رمز تحقق خاص بالمستخدم
    $otp = EmailOtp::where('user_id', $user->id)
                    ->latest()
                    ->first();

    // 4. التأكد من وجود الرمز وأنه لم تنتهِ صلاحيته
    if (!$otp || $otp->expires_at->isPast()) {

        if ($otp) {
            $otp->delete();
        }

        return response()->json([
            'status' => false,
            'message' => 'OTP code is invalid or expired.',
        ], 422);
    }

    // 5. مقارنة الرمز المدخل بالرمز المشفر
    if (!Hash::check($validated['code'], $otp->code)) {
        return response()->json([
            'status' => false,
            'message' => 'Incorrect verification code.',
        ], 422);
    }

    // 6. تأكيد البريد الإلكتروني
    $user->email_verified_at = now();
    $user->save();

    // 7. حذف الرمز بعد نجاح التحقق
    $otp->delete();

    // 8. إرجاع رسالة النجاح
    return response()->json([
        'status' => true,
        'message' => 'Email verified successfully.',
    ], 200);
    
}
public function login(Request $request)
{
    // 1. التحقق من البيانات المدخلة
    $validated = $request->validate([
        'phone' => 'required|string',
        'password' => 'required|string',
    ]);

    // 2. البحث عن المستخدم باستخدام رقم الهاتف
    $user = User::where('phone', $validated['phone'])->first();

    // 3. التأكد من وجود المستخدم وصحة كلمة المرور
    if (!$user || !Hash::check($validated['password'], $user->password)) {
        return response()->json([
            'status' => false,
            'message' => 'Invalid phone number or password.',
        ], 401);
    }
    if (!$user->is_active) {
    return response()->json([
        'status' => false,
        'message' => 'Your account has been deactivated.',
    ], 403);
}

    // 4. التأكد من أن البريد الإلكتروني مؤكد
    if ($user->email_verified_at === null) {
        return response()->json([
            'status' => false,
            'message' => 'Please verify your email before logging in.',
        ], 403);
    }

    // 5. إنشاء Token باستخدام Sanctum
    $token = $user->createToken('auth_token')->plainTextToken;

    // 6. إرجاع بيانات تسجيل الدخول
    return response()->json([
        'status' => true,
        'message' => 'Login successful.',
        'data' => [
            'user' => $user,
            'token' => $token,
        ],
    ], 200);
}
public function logout(Request $request)
{
    $request->user()->currentAccessToken()->delete();

    return response()->json([
        'status' => true,
        'message' => 'Logout successful.',
    ], 200);
}
}
