import 'package:flutter/widgets.dart';

extension AppTranslate on BuildContext {
  String get appLanguageCode => Localizations.localeOf(this).languageCode;
  String tr(String english) {
    switch (appLanguageCode) {
      case 'ta': return tamilTexts[english] ?? english;
      case 'hi': return hindiTexts[english] ?? english;
      default: return english;
    }
  }
  String trParams(String english, Map<String, String> params) {
    var value = tr(english);
    params.forEach((key, replacement) => value = value.replaceAll('{$key}', replacement));
    return value;
  }
}

const Map<String, String> tamilTexts = {
  'Home':'முகப்பு','Explore':'தேடுக','Map':'வரைபடம்','Saved':'சேமித்தவை','Profile':'சுயவிவரம்','Properties':'சொத்துகள்',
  'Settings':'அமைப்புகள்','Language':'மொழி','Choose language':'மொழியைத் தேர்ந்தெடுக்கவும்',
  'Notification Preferences':'அறிவிப்பு விருப்பங்கள்','Privacy & Security':'தனியுரிமை மற்றும் பாதுகாப்பு',
  'About App':'செயலி பற்றி','Contact Us':'எங்களைத் தொடர்புகொள்ளவும்','Version':'பதிப்பு',
  'Login to Continue':'தொடர உள்நுழையவும்','Choose how you want to sign in':'எப்படி உள்நுழைய விரும்புகிறீர்கள் என்பதைத் தேர்ந்தெடுக்கவும்',
  'Mobile Number':'கைபேசி எண்','Email address':'மின்னஞ்சல் முகவரி','Password':'கடவுச்சொல்',
  'Forgot Password?':'கடவுச்சொல்லை மறந்துவிட்டீர்களா?','Login':'உள்நுழை','or':'அல்லது',
  'Continue with Google':'Google மூலம் தொடரவும்','New user? ':'புதிய பயனரா? ','Register':'பதிவு செய்யவும்',
  'Continue as Guest':'விருந்தினராகத் தொடரவும்','Cancel':'ரத்து செய்','Save':'சேமி','Submit':'சமர்ப்பி',
  'Search':'தேடு','Next':'அடுத்து','Back':'பின்செல்','Done':'முடிந்தது','Edit':'திருத்து','Delete':'நீக்கு',
  'Retry':'மீண்டும் முயற்சி செய்','Loading...':'ஏற்றப்படுகிறது...','Sq.Ft':'சதுர அடி','Price':'விலை',
  'Location':'இடம்','Description':'விளக்கம்','Send Enquiry':'விசாரணையை அனுப்பு','Call Enquiry':'விசாரணைக்கு அழை',
  'Best Price':'சிறந்த விலை','Schedule Site Visit':'தளப் பார்வையைத் திட்டமிடு','Similar properties':'இதே போன்ற சொத்துகள்',
  'AI Market Price':'AI சந்தை விலை','Property Location':'சொத்தின் இடம்',
};
const Map<String, String> hindiTexts = {
  'Home':'होम','Explore':'खोजें','Map':'नक्शा','Saved':'सहेजे गए','Profile':'प्रोफ़ाइल','Properties':'प्रॉपर्टी',
  'Settings':'सेटिंग्स','Language':'भाषा','Choose language':'भाषा चुनें',
  'Notification Preferences':'सूचना प्राथमिकताएँ','Privacy & Security':'गोपनीयता और सुरक्षा',
  'About App':'ऐप के बारे में','Contact Us':'हमसे संपर्क करें','Version':'संस्करण',
  'Login to Continue':'जारी रखने के लिए लॉगिन करें','Choose how you want to sign in':'लॉगिन करने का तरीका चुनें',
  'Mobile Number':'मोबाइल नंबर','Email address':'ईमेल पता','Password':'पासवर्ड','Forgot Password?':'पासवर्ड भूल गए?',
  'Login':'लॉगिन','or':'या','Continue with Google':'Google से जारी रखें','New user? ':'नए उपयोगकर्ता हैं? ',
  'Register':'रजिस्टर करें','Continue as Guest':'अतिथि के रूप में जारी रखें','Cancel':'रद्द करें','Save':'सेव करें',
  'Submit':'जमा करें','Search':'खोजें','Next':'अगला','Back':'वापस','Done':'हो गया','Edit':'संपादित करें',
  'Delete':'हटाएँ','Retry':'फिर से प्रयास करें','Loading...':'लोड हो रहा है...','Sq.Ft':'वर्ग फुट',
  'Price':'कीमत','Location':'स्थान','Description':'विवरण','Send Enquiry':'पूछताछ भेजें',
  'Call Enquiry':'पूछताछ के लिए कॉल करें','Best Price':'सबसे अच्छी कीमत','Schedule Site Visit':'साइट विज़िट शेड्यूल करें',
  'Similar properties':'इसी तरह की प्रॉपर्टी','AI Market Price':'AI बाज़ार मूल्य','Property Location':'प्रॉपर्टी का स्थान',
};
