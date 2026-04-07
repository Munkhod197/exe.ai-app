import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// Өөрийн апп-ын зөв зам дээр анхаараарай
import 'package:exe_ai/main.dart'; 
import 'package:exe_ai/screens/chat_screen.dart';

void main() {
  group('EXE.AI UI Tests', () {
    
    testWidgets('Login Screen UI and Navigation Test', (WidgetTester tester) async {
      // 1. Апп-аа ачаална
      await tester.pumpWidget(const ExeAIApp());

      // 2. Дэлгэц дээрх үндсэн элементүүдийг шалгах
      expect(find.text('EXE.AI'), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);

      // 3. Текст оруулах
      await tester.enterText(find.widgetWithText(TextField, 'Email Address'), 'test@example.com');
      await tester.enterText(find.widgetWithText(TextField, 'Password'), 'password123');
      
      // 4. "Login" GestureDetector (товчлуур) дээр дарах
      // GestureDetector-ийг текстээр нь олж байна
      final loginButton = find.text('Login');
      expect(loginButton, findsOneWidget);
      await tester.tap(loginButton);
      
      // Анимаци болон AuthService-ийн хүлээлтийг дуусгана
      await tester.pumpAndSettle(); 

      // 5. Нэвтрэлт амжилтгүй болсон үеийн алдааны мессеж (FakeAuth ашиглаж байгаа бол)
      if (find.text('Имэйл эсвэл нууц үг буруу.').evaluate().isNotEmpty) {
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      }
    });

    testWidgets('Chat Screen Interactivity Test', (WidgetTester tester) async {
      // Чатын дэлгэцийг шууд ачаална
      await tester.pumpWidget(const MaterialApp(
        home: ChatScreen(),
      ));

      // 1. Анхны мэндчилгээ харагдаж байгааг шалгах
      expect(find.textContaining('EXE.AI-д тавтай морил'), findsOneWidget);

      // 2. Мессеж бичих (TextField-ийг hintText-ээр нь олох)
      final inputField = find.byType(TextField);
      await tester.enterText(inputField, 'Сайн уу, AI');
      
      // 3. "Send" товчийг дарна (GestureDetector доторх 'Send' текстээр олно)
      final sendButton = find.text('Send');
      await tester.tap(sendButton);
      
      // State-ийг шинэчилж, мессеж нэмэгдэхийг хүлээх
      await tester.pump();

      // 4. Бичсэн мессеж дэлгэц дээр гарсан эсэхийг шалгах
      expect(find.text('Сайн уу, AI'), findsOneWidget);
      
      // 5. AI-ийн хариу ирэхийг (Delay) хүлээх
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // AI-ийн хариу текст байгаа эсэхийг шалгах
      expect(find.textContaining('хүлээн авлаа'), findsOneWidget);
    });

    testWidgets('Drawer Interaction Test', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ChatScreen(),
      ));

      // 1. Drawer нээх товчийг дарна
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle(); // Drawer нээгдэх анимаци дуусахыг хүлээнэ

      // 2. Drawer доторх "New Chat" товчийг шалгах
      expect(find.text('New Chat'), findsOneWidget);
      
      // 3. New Chat дарж чатыг цэвэрлэх
      await tester.tap(find.text('New Chat'));
      await tester.pumpAndSettle();

      // 4. Чатын жагсаалт цэвэрлэгдэж шинэ мэндчилгээ ирсэн эсэх
      expect(find.text('Шинэ чат эхэллээ. Би юугаар туслах вэ?'), findsOneWidget);
    });
  });
}