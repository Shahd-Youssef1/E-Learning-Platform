import 'app_notifier.dart';

/// Centralized bilingual strings for EduFlow (Arabic & English)
class AppStrings {
  static bool get isArabic => AppNotifier.instance.isArabic;

  // --- Bottom Navigation ---
  static String get navHome => isArabic ? 'الرئيسية' : 'Home';
  static String get navCourses => isArabic ? 'الكورسات' : 'Courses';
  static String get navProgress => isArabic ? 'تقدمي' : 'Progress';
  static String get navQuizzes => isArabic ? 'الاختبارات' : 'Quizzes';
  static String get navProfile => isArabic ? 'حسابي' : 'Profile';

  // --- Common ---
  static String get back => isArabic ? 'رجوع' : 'Back';
  static String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  static String get confirm => isArabic ? 'تأكيد' : 'Confirm';
  static String get save => isArabic ? 'حفظ' : 'Save';
  static String get loading => isArabic ? 'جاري التحميل...' : 'Loading...';
  static String get error => isArabic ? 'حدث خطأ ما' : 'An error occurred';
  static String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';
  static String get viewAll => isArabic ? 'عرض الكل' : 'View All';
  static String get hours => isArabic ? 'ساعة' : 'hrs';
  static String get lessons => isArabic ? 'درس' : 'lessons';
  static String get close => isArabic ? 'إغلاق' : 'Close';

  // --- Home Screen ---
  static String get greeting => isArabic ? 'مرحباً' : 'Welcome';
  static String get userDefault => isArabic ? 'بك' : 'there';
  static String get whatToLearnToday => isArabic ? 'ماذا تريد أن تتعلم اليوم؟' : 'What would you like to learn today?';
  static String get homeSearchHint => isArabic ? 'ابحث عن كورس، مهارة أو موضوع...' : 'Search courses, skills or topics...';
  static String get liveSessionTitle => isArabic ? 'جلسة مباشرة: Clean Architecture' : 'Live: Clean Architecture';
  static String get liveSessionSub => isArabic ? 'اليوم 8:00 م · مع أحمد السيد' : 'Today 8:00 PM · with Ahmed Elsayed';
  static String get registerSession => isArabic ? 'سجّل' : 'Register';
  static String get sessionRegistered => isArabic ? 'تم التسجيل في الجلسة المباشرة بنجاح' : 'Registered for live session successfully';
  static String get categories => isArabic ? 'تصنيفات' : 'Categories';
  static String get recommendedPaths => isArabic ? 'المسارات الموصى بها' : 'Recommended Paths';
  static String get noCoursesAvailable => isArabic ? 'لا توجد كورسات متاحة حالياً' : 'No courses available currently';
  static String get studyHoursStat => isArabic ? 'ساعه تعلم' : 'Study hrs';
  static String get completedLessonsStat => isArabic ? 'درس مكتمل' : 'Lessons done';
  static String get streakDaysStat => isArabic ? 'أيام متتالية' : 'Streak days';
  static String get continueLearning => isArabic ? 'متابعة التعلم' : 'Continue Learning';

  // Categories
  static String get catProgramming => isArabic ? 'برمجة' : 'Programming';
  static String get catMarketing => isArabic ? 'تسويق' : 'Marketing';
  static String get catDesign => isArabic ? 'تصميم' : 'Design';
  static String get catData => isArabic ? 'بيانات' : 'Data';
  static String get catAll => isArabic ? 'الكل' : 'All';

  // --- Courses Screen ---
  static String get allCourses => isArabic ? 'جميع الكورسات' : 'All Courses';
  static String get searchCoursesHint => isArabic ? 'ابحث عن كورس...' : 'Search courses...';
  static String get enrollNow => isArabic ? 'اشترك الآن' : 'Enroll Now';
  static String get viewDetails => isArabic ? 'التفاصيل' : 'Details';

  // --- Course Details Screen ---
  static String get courseDetails => isArabic ? 'تفاصيل الكورس' : 'Course Details';
  static String get aboutCourse => isArabic ? 'عن الكورس' : 'About Course';
  static String get courseContent => isArabic ? 'محتوى الكورس' : 'Curriculum';
  static String get instructor => isArabic ? 'المدرب' : 'Instructor';
  static String get startLearning => isArabic ? 'ابدأ التعلم الآن' : 'Start Learning Now';

  // --- Lesson Player Screen ---
  static String get currentLesson => isArabic ? 'الدرس الحالي' : 'Current Lesson';
  static String get nextLessons => isArabic ? 'الدروس التالية' : 'Next Lessons';
  static String get myNotes => isArabic ? 'ملاحظاتي' : 'My Notes';
  static String get saveNotes => isArabic ? 'حفظ الملاحظة' : 'Save Notes';
  static String get notesSaved => isArabic ? 'تم حفظ الملاحظات بنجاح' : 'Notes saved successfully';
  static String get notesHint => isArabic ? 'اكتب ملاحظاتك وتلخيصك للدرس هنا...' : 'Write your notes and summary here...';
  static String get completeCourseBtn => isArabic ? 'إنهاء الكورس والحصول على الشهادة' : 'Complete Course & Get Certificate';
  static String get congratsTitle => isArabic ? 'مبروك إتمام الكورس!' : 'Congratulations!';
  static String congratsMsg(String courseTitle) => isArabic
      ? 'تهانينا! لقد أتممت جميع دروس كورس "$courseTitle" بنجاح. تم إصدار شهادتك الرسمية.'
      : 'Congratulations! You completed all lessons of "$courseTitle". Your official certificate is ready.';
  static String get viewCertNow => isArabic ? 'عرض الشهادة الآن' : 'View Certificate Now';

  // --- Progress Screen ---
  static String get progressTitle => isArabic ? 'تقدم التعلم' : 'Learning Progress';
  static String get progressSubtitle => isArabic ? 'أهلاً بك! ابدأ رحلتك التعليمية اليوم' : 'Welcome! Start your learning journey today';
  static String get learningHours => isArabic ? 'ساعات التعلم' : 'Learning Hours';
  static String get completedCourses => isArabic ? 'الكورسات المكتملة' : 'Completed Courses';
  static String get weeklyActivity => isArabic ? 'النشاط الأسبوعي' : 'Weekly Activity';
  static String get achievements => isArabic ? 'الإنجازات والشارات' : 'Achievements & Badges';
  static String get monthlyGoal => isArabic ? 'الهدف الشهري' : 'Monthly Goal';

  // --- Quizzes Screen ---
  static String get quizzesTitle => isArabic ? 'بنك الاختبارات' : 'Quizzes';
  static String get quizzesSubtitle => isArabic ? 'اختبر معلوماتك ومهاراتك في مختلف المسارات' : 'Test your knowledge and skills';
  static String get startQuiz => isArabic ? 'ابدأ الاختبار' : 'Start Quiz';
  static String get questionWord => isArabic ? 'سؤال' : 'Question';
  static String get ofWord => isArabic ? 'من' : 'of';
  static String get nextQuestion => isArabic ? 'السؤال التالي' : 'Next Question';
  static String get finishQuiz => isArabic ? 'إنهاء الاختبار' : 'Finish Quiz';
  static String get selectOptionFirst => isArabic ? 'يرجى اختيار إجابة أولاً' : 'Please select an answer first';

  // --- Quiz Result Screen (Screen 09) ---
  static String get quizResult => isArabic ? 'نتيجة الاختبار' : 'Quiz Result';
  static String get yourScore => isArabic ? 'نتيجتك' : 'Your Score';
  static String get greatScoreBadge => isArabic ? 'أداء رائع! حصلت على شارة المتميزين' : 'Great job! You earned the excellence badge';
  static String get goodTryScore => isArabic ? 'محاولة جيدة! واصل التعلم لتحقيق نتيجة أفضل' : 'Good effort! Keep learning to improve';
  static String get retakeQuiz => isArabic ? 'إعادة الاختبار' : 'Retake Quiz';
  static String get backHome => isArabic ? 'العودة للرئيسية' : 'Back to Home';

  // --- Certificates Screen (Screen 11) ---
  static String get myCertificates => isArabic ? 'شهاداتي' : 'My Certificates';
  static String get downloadPdf => isArabic ? 'تحميل PDF' : 'Download PDF';
  static String get shareLinkedIn => isArabic ? 'مشاركة LinkedIn' : 'Share LinkedIn';
  static String get allCertificates => isArabic ? 'كل الشهادات' : 'All Certificates';
  static String get viewCert => isArabic ? 'عرض' : 'View';
  static String get certHeadline => 'CERTIFICATE OF COMPLETION';
  static String get certCertifies => isArabic ? 'تشهد منصة EduFlow بأن' : 'EduFlow Platform certifies that';
  static String get certHasCompleted => isArabic ? 'أتم بنجاح كورس' : 'has successfully completed the course';
  static String get certVerified => isArabic ? 'موثقة' : 'Verified';
  static String get noCertificatesYet => isArabic ? 'لا توجد شهادات حتى الآن' : 'No certificates yet';
  static String get noCertificatesPrompt => isArabic
      ? 'أكمل أحد الكورسات واجتز الاختبار النهائي للحصول على شهادتك المعتمدة'
      : 'Complete a course and pass its quiz to earn your verified certificate';
  static String get certPdfDownloaded => isArabic ? 'تم تحميل الشهادة بصيغة PDF بنجاح' : 'Certificate downloaded as PDF successfully';
  static String get certLinkedInReady => isArabic ? 'تم تجهيز الشهادة للمشاركة على LinkedIn' : 'Certificate ready for LinkedIn sharing';

  // --- Profile Screen ---
  static String get profileTitle => isArabic ? 'حسابي' : 'My Profile';
  static String get myCoursesBtn => isArabic ? 'كورساتي' : 'My Courses';
  static String get favoritesBtn => isArabic ? 'المفضلة' : 'Favorites';
  static String get myCertificatesBtn => isArabic ? 'شهاداتي' : 'My Certificates';
  static String get myQuizzesBtn => isArabic ? 'الاختبارات' : 'My Quizzes';
  static String get settingsBtn => isArabic ? 'الإعدادات' : 'Settings';
  static String get logoutBtn => isArabic ? 'تسجيل الخروج' : 'Log Out';
  static String get logoutConfirmTitle => isArabic ? 'تسجيل الخروج' : 'Log Out';
  static String get logoutConfirmMsg => isArabic ? 'هل أنت متأكد من تسجيل الخروج؟' : 'Are you sure you want to log out?';
  static String get mySkills => isArabic ? 'المهارات المكتسبة' : 'Earned Skills';

  // --- Sub-screens from Profile ---
  static String get enrolledCoursesTitle => isArabic ? 'كورساتي المشترك بها' : 'My Enrolled Courses';
  static String get noEnrolledCourses => isArabic ? 'لم تشترك في أي كورس بعد' : 'No enrolled courses yet';
  static String get favoritesTitle => isArabic ? 'المفضلة' : 'Favorites';
  static String get noFavoritesYet => isArabic ? 'لا توجد كورسات في المفضلة بعد' : 'No favorite courses yet';
  static String get browseCoursesBtn => isArabic ? 'تصفح الكورسات' : 'Browse Courses';
  static String get quizzesHistoryTitle => isArabic ? 'سجل الاختبارات' : 'My Quiz Attempts';
  static String get noQuizzesHistory => isArabic ? 'لم تخض أي اختبار بعد' : 'No quiz attempts yet';
  static String get quizAttemptsCount => isArabic ? 'المحاولات' : 'Attempts';

  // --- Auth Screens ---
  static String get loginTitle => isArabic ? 'تسجيل الدخول' : 'Sign In';
  static String get loginSubtitle => isArabic ? 'أهلاً بك مجدداً في منصة EduFlow' : 'Welcome back to EduFlow';
  static String get emailLabel => isArabic ? 'البريد الإلكتروني' : 'Email Address';
  static String get passwordLabel => isArabic ? 'كلمة المرور' : 'Password';
  static String get rememberMe => isArabic ? 'تذكرني' : 'Remember me';
  static String get forgotPassword => isArabic ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  static String get signInBtn => isArabic ? 'تسجيل الدخول' : 'Sign In';
  static String get noAccountYet => isArabic ? 'ليس لديك حساب؟' : "Don't have an account?";
  static String get createAccountBtn => isArabic ? 'إنشاء حساب جديد' : 'Create new account';
  static String get signUpTitle => isArabic ? 'إنشاء حساب جديد' : 'Sign Up';
  static String get signUpSubtitle => isArabic ? 'انضم إلينا وابدأ مسيرتك التعليمية' : 'Join us and start your learning journey';
  static String get fullNameLabel => isArabic ? 'الاسم الكامل' : 'Full Name';
  static String get confirmPasswordLabel => isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password';
  static String get alreadyHaveAccount => isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';
}
