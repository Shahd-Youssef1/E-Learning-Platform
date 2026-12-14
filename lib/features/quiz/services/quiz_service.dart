import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/quiz_model.dart';

class QuizService {
  static final SupabaseClient _client = Supabase.instance.client;

  // In-memory store of user quiz attempts
  static final List<Map<String, dynamic>> _quizAttempts = [];

  /// Record a completed quiz attempt
  static void recordAttempt({
    required String courseName,
    required int score,
    required int total,
  }) {
    final existingIndex = _quizAttempts.indexWhere((a) => a['courseName'] == courseName);
    final percentage = total > 0 ? (score / total) * 100 : 0.0;
    final isPassed = percentage >= 50.0;

    final data = {
      'courseName': courseName,
      'score': score,
      'total': total,
      'date': DateTime.now().toIso8601String(),
      'percentage': percentage,
      'isPassed': isPassed,
    };
    if (existingIndex != -1) {
      _quizAttempts[existingIndex] = data;
    } else {
      _quizAttempts.insert(0, data);
    }
  }

  /// Check if the user has passed the quiz for a given course (score >= 50%)
  static bool isQuizPassed(String courseName) {
    final clean = courseName.trim().toLowerCase();
    final match = _quizAttempts.firstWhere(
      (a) =>
          (a['courseName']?.toString().trim().toLowerCase() ?? '') == clean ||
          (a['courseName']?.toString().toLowerCase().contains(clean) ?? false) ||
          clean.contains(a['courseName']?.toString().toLowerCase() ?? ''),
      orElse: () => {},
    );
    if (match.isNotEmpty) {
      return match['isPassed'] == true;
    }
    return false;
  }

  /// Get all recorded quiz attempts
  static List<Map<String, dynamic>> getAttempts() {
    return List.unmodifiable(_quizAttempts);
  }

  /// Fetch questions from Supabase table 'quiz_questions' by course name
  static Future<List<QuizModel>> fetchQuestionsByCourse(String courseName) async {
    try {
      final response = await _client
          .from('quiz_questions')
          .select()
          .ilike('course_name', '%${courseName.trim()}%')
          .order('id', ascending: true);

      if (response.isNotEmpty) {
        return response
            .map<QuizModel>((item) => QuizModel.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching quiz questions from Supabase: $e');
    }

    return _getFallbackQuestions(courseName);
  }

  /// High-quality fallback questions matching the UI design and tracks
  static List<QuizModel> _getFallbackQuestions(String courseName) {
    final lower = courseName.toLowerCase();

    if (lower.contains('flutter')) {
      return const [
        QuizModel(
          id: '1',
          courseName: 'Flutter Development',
          question: 'ما ال Widget الذي يتغير شكله حسب الحالة في Flutter؟',
          options: ['StatelessWidget', 'StatefulWidget', 'Container', 'Text'],
          correctIndex: 1,
          explanation: 'StatefulWidget يحتفظ بحالة قابلة للتغيير، وعند استدعاء setState يُعاد بناء الواجهة تلقائياً.',
        ),
        QuizModel(
          id: '2',
          courseName: 'Flutter Development',
          question: 'ما هي اللغة الأساسية المستخدمة لتطوير تطبيقات Flutter؟',
          options: ['Java', 'Dart', 'Kotlin', 'Swift'],
          correctIndex: 1,
          explanation: 'لغة Dart هي اللغة الرسمية والأساسية المعتمدة من Google لتطوير تطبيقات Flutter.',
        ),
        QuizModel(
          id: '3',
          courseName: 'Flutter Development',
          question: 'ما هو الملف المسؤول عن إدارة الحزم والتبعيات في المشروع؟',
          options: ['package.json', 'build.gradle', 'pubspec.yaml', 'config.xml'],
          correctIndex: 2,
          explanation: 'ملف pubspec.yaml هو الملف الأساسي لتعريف التبعيات والخطوط والصور في Flutter.',
        ),
        QuizModel(
          id: '4',
          courseName: 'Flutter Development',
          question: 'أي Widget يُستخدم لعرض العناصر عمودياً واحداً تلو الآخر؟',
          options: ['Row', 'Column', 'Stack', 'Wrap'],
          correctIndex: 1,
          explanation: 'الـ Column يُرتب العناصر رأسياً من الأعلى إلى الأسفل.',
        ),
      ];
    } else if (lower.contains('ui') || lower.contains('ux') || lower.contains('design')) {
      return const [
        QuizModel(
          id: '11',
          courseName: 'UI/UX Design',
          question: 'ما هي الأداة الأكثر استخداماً عالمياً لتصميم واجهات وتجربة المستخدم؟',
          options: ['Figma', 'Excel', 'Docker', 'Postman'],
          correctIndex: 0,
          explanation: 'Figma هي الأداة القياسية الرائدة عالمياً للتعاون وتصميم واجهات وتطبيقات الويب والموبايل.',
        ),
        QuizModel(
          id: '12',
          courseName: 'UI/UX Design',
          question: 'إلى ماذا يشير اختصار UX في مجال التصميم؟',
          options: ['User Experience', 'User Extension', 'Unified Exchange', 'Universal Xpress'],
          correctIndex: 0,
          explanation: 'UX تعني تجربة المستخدم وسهولة تفاعله مع التطبيق وتحقيق أهدافه بسلاسة.',
        ),
        QuizModel(
          id: '13',
          courseName: 'UI/UX Design',
          question: 'ما هو الـ Wireframe في عملية التصميم؟',
          options: ['مخطط هيكلي أولي للواجهة', 'التصميم النهائي الملون', 'قاعدة البيانات', 'كود البرمجة'],
          correctIndex: 0,
          explanation: 'الـ Wireframe هو رسم تخطيطي بسيط يُحدد بنية وموقع العناصر قبل البدء بالألوان والتفاصيل.',
        ),
        QuizModel(
          id: '14',
          courseName: 'UI/UX Design',
          question: 'ما هي قاعدة توزيع الألوان الشهيرة 60-30-10؟',
          options: ['60% لون أساسي، 30% لون ثانوي، 10% لون بارز للفت الانتباه', 'أحجام الخطوط', 'سرعة الحركة', 'دقة الشاشة'],
          correctIndex: 0,
          explanation: 'قاعدة 60-30-10 تضمن توازناً بصرياً مريحاً للعين وتبرز العناصر التفاعلية.',
        ),
      ];
    } else if (lower.contains('python')) {
      return const [
        QuizModel(
          id: '21',
          courseName: 'Python Programming',
          question: 'أي من الكلمات التالية تُستخدم لتعريف دالة (Function) في بايثون؟',
          options: ['function', 'def', 'fun', 'define'],
          correctIndex: 1,
          explanation: 'الكلمة المحجوزة def تُستخدم للإعلان عن الدوال في لغة بايثون.',
        ),
        QuizModel(
          id: '22',
          courseName: 'Python Programming',
          question: 'ما هو نوع البيانات الناتج عن التعبير: type(42)؟',
          options: ['float', 'int', 'str', 'bool'],
          correctIndex: 1,
          explanation: 'الرقم 42 هو عدد صحيح من نوع int.',
        ),
        QuizModel(
          id: '23',
          courseName: 'Python Programming',
          question: 'أي مكتبة هي الأساسية في بايثون للتعامل مع المصفوفات والعمليات الرياضية السريعة؟',
          options: ['NumPy', 'Django', 'Flask', 'Tkinter'],
          correctIndex: 0,
          explanation: 'NumPy تقدم مصفوفات متعددة الأبعاد وعمليات رياضية فائقة السرعة.',
        ),
        QuizModel(
          id: '24',
          courseName: 'Python Programming',
          question: 'ما هي الطريقة الصحيحة لطباعة نص في بايثون 3؟',
          options: ['print("Hello")', 'echo "Hello"', 'console.log("Hello")', 'System.out.println("Hello")'],
          correctIndex: 0,
          explanation: 'الدالة print() هي الدالة القياسية للإخراج في بايثون.',
        ),
      ];
    } else if (lower.contains('market') || lower.contains('تسويق')) {
      return const [
        QuizModel(
          id: '31',
          courseName: 'Digital Marketing',
          question: 'إلى ماذا يشير مصطلح SEO في التسويق الرقمي؟',
          options: ['Search Engine Optimization', 'Social Engine Operator', 'Sales Exchange Online', 'Simple Email Offer'],
          correctIndex: 0,
          explanation: 'SEO هو تحسين محركات البحث للظهور في النتائج الأولى مجاناً.',
        ),
        QuizModel(
          id: '32',
          courseName: 'Digital Marketing',
          question: 'ما هو مؤشر ROI في الحملات الإعلانية؟',
          options: ['Return On Investment (العائد على الاستثمار)', 'Rate Of Impressions', 'Reach Online Index', 'Regional Order Intake'],
          correctIndex: 0,
          explanation: 'ROI يقيس مدى ربحية الحملة التسويقية مقارنة بما تم إنفاقه.',
        ),
        QuizModel(
          id: '33',
          courseName: 'Digital Marketing',
          question: 'ما هو الـ CTR في الإعلانات الممولة؟',
          options: ['Click-Through Rate (نسبة النقر للظهور)', 'Cost Total Return', 'Client Tracking Rule', 'Content Target Reach'],
          correctIndex: 0,
          explanation: 'CTR يقيس نسبة الأشخاص الذين نقروا على الإعلان مقارنة بعدد من شاهدوه.',
        ),
        QuizModel(
          id: '34',
          courseName: 'Digital Marketing',
          question: 'ما هو معدل الارتداد (Bounce Rate)؟',
          options: ['نسبة الزوار الذين غادروا الموقع بعد مشاهدة صفحة واحدة فقط', 'سرعة الموقع', 'عدد المبيعات', 'تكلفة الإعلان'],
          correctIndex: 0,
          explanation: 'معدل الارتداد المرتفع يدل عادة على أن الصفحة لا تلبي توقعات الزائر.',
        ),
      ];
    } else if (lower.contains('data') || lower.contains('بيانات')) {
      return const [
        QuizModel(
          id: '41',
          courseName: 'Data Analysis',
          question: 'ما هي أشهر مكتبة بايثون للتعامل مع الجداول والـ DataFrames؟',
          options: ['Pandas', 'Matplotlib', 'Requests', 'Pygame'],
          correctIndex: 0,
          explanation: 'مكتبة Pandas هي الأداة الأساسية لمعالجة وتحليل وتنظيف البيانات الجدولية.',
        ),
        QuizModel(
          id: '42',
          courseName: 'Data Analysis',
          question: 'إلى ماذا يرمز اختصار SQL؟',
          options: ['Structured Query Language', 'Simple Question Logic', 'System Quality Level', 'Standard Query List'],
          correctIndex: 0,
          explanation: 'SQL هي اللغة القياسية للتواصل والاستعلام من قواعد البيانات العلائقية.',
        ),
        QuizModel(
          id: '43',
          courseName: 'Data Analysis',
          question: 'أي جملة في SQL تُستخدم لفلترة الصفوف بناءً على شرط معين؟',
          options: ['ORDER BY', 'GROUP BY', 'WHERE', 'SELECT'],
          correctIndex: 2,
          explanation: 'الجملة WHERE تُحدد شروط استرجاع البيانات وتصفيتها.',
        ),
        QuizModel(
          id: '44',
          courseName: 'Data Analysis',
          question: 'ما هو الرسم البياني الأنسب لتوضيح التغيرات والاتجاهات عبر الزمن (Trends)؟',
          options: ['Line Chart (الرسم الخطي)', 'Pie Chart (المخطط الدائري)', 'Scatter Plot', 'Bar Chart'],
          correctIndex: 0,
          explanation: 'الرسم الخطي هو الأفضل لعرض البيانات المتصلة والاتجاهات الزمنية.',
        ),
      ];
    } else {
      // Graphic Design
      return const [
        QuizModel(
          id: '51',
          courseName: 'Graphic Design',
          question: 'أي نظام ألوان يُستخدم للعرض على الشاشات الرقمية؟',
          options: ['CMYK', 'RGB', 'Pantone', 'Grayscale'],
          correctIndex: 1,
          explanation: 'نظام RGB (الأحمر، الأخضر، الأزرق) مخصص للشاشات الرقمية والهواتف.',
        ),
        QuizModel(
          id: '52',
          courseName: 'Graphic Design',
          question: 'أي نظام ألوان يُعتبر المعيار للطباعة الورقية الاحترافية؟',
          options: ['RGB', 'CMYK', 'HEX', 'HSL'],
          correctIndex: 1,
          explanation: 'نظام CMYK (السايان، الماجينتا، الأصفر، والأسود) مخصص للطباعة.',
        ),
        QuizModel(
          id: '53',
          courseName: 'Graphic Design',
          question: 'ما هي الميزة الأساسية لرسوم الفيكتور (Vector) مقارنة بالراستر (Raster)؟',
          options: ['إمكانية التكبير لأي حجم دون فقدان الدقة نهائياً', 'ألوانها أغمق', 'حجم الملف ضخم جداً', 'لا يمكن تعديلها'],
          correctIndex: 0,
          explanation: 'الفيكتور يعتمد على معادلات رياضية هندسية، مما يجعله يحتفظ بحدته عند أي تكبير.',
        ),
        QuizModel(
          id: '54',
          courseName: 'Graphic Design',
          question: 'ما هو البرنامج الرائد من Adobe لتصميم الشعارات والرسومات المتجهية الفيكتور؟',
          options: ['Photoshop', 'Illustrator', 'Premiere Pro', 'Audition'],
          correctIndex: 1,
          explanation: 'برنامج Adobe Illustrator هو المعيار الصناعي العالمي لرسوم الفيكتور والشعارات.',
        ),
      ];
    }
  }
}
