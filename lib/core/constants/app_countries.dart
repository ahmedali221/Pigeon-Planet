import '../locale/locale_service.dart';

class AppCountry {
  final String code; // ISO 3166-1 alpha-2 — what the backend expects
  final String name;
  final String nameEn;
  final String dialCode;
  final String flag;

  const AppCountry({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.dialCode,
    required this.flag,
  });

  String get displayName => LocaleService.isArabic ? name : nameEn;
}

class AppCountries {
  AppCountries._();

  /// Full ISO 3166-1 alpha-2 country list (minus Antarctica), mirroring
  /// `CountryOptions` in `PPW/apps/users/constants.py` and the codes used by
  /// `assets/data/pedigree_ring_countries.json`. Keep all three in sync.
  static const List<AppCountry> _raw = [
    AppCountry(code: 'AF', name: 'أفغانستان', nameEn: 'Afghanistan', dialCode: '+93', flag: '🇦🇫'),
    AppCountry(code: 'AX', name: 'جزر أولاند', nameEn: 'Åland Islands', dialCode: '+358', flag: '🇦🇽'),
    AppCountry(code: 'AL', name: 'ألبانيا', nameEn: 'Albania', dialCode: '+355', flag: '🇦🇱'),
    AppCountry(code: 'DZ', name: 'الجزائر', nameEn: 'Algeria', dialCode: '+213', flag: '🇩🇿'),
    AppCountry(code: 'AS', name: 'ساموا الأمريكية', nameEn: 'American Samoa', dialCode: '+1684', flag: '🇦🇸'),
    AppCountry(code: 'AD', name: 'أندورا', nameEn: 'Andorra', dialCode: '+376', flag: '🇦🇩'),
    AppCountry(code: 'AO', name: 'أنغولا', nameEn: 'Angola', dialCode: '+244', flag: '🇦🇴'),
    AppCountry(code: 'AI', name: 'أنغويلا', nameEn: 'Anguilla', dialCode: '+1264', flag: '🇦🇮'),
    AppCountry(code: 'AG', name: 'أنتيغوا وباربودا', nameEn: 'Antigua and Barbuda', dialCode: '+1268', flag: '🇦🇬'),
    AppCountry(code: 'AR', name: 'الأرجنتين', nameEn: 'Argentina', dialCode: '+54', flag: '🇦🇷'),
    AppCountry(code: 'AM', name: 'أرمينيا', nameEn: 'Armenia', dialCode: '+374', flag: '🇦🇲'),
    AppCountry(code: 'AW', name: 'أروبا', nameEn: 'Aruba', dialCode: '+297', flag: '🇦🇼'),
    AppCountry(code: 'AU', name: 'أستراليا', nameEn: 'Australia', dialCode: '+61', flag: '🇦🇺'),
    AppCountry(code: 'AT', name: 'النمسا', nameEn: 'Austria', dialCode: '+43', flag: '🇦🇹'),
    AppCountry(code: 'AZ', name: 'أذربيجان', nameEn: 'Azerbaijan', dialCode: '+994', flag: '🇦🇿'),
    AppCountry(code: 'BS', name: 'جزر البهاما', nameEn: 'Bahamas', dialCode: '+1242', flag: '🇧🇸'),
    AppCountry(code: 'BH', name: 'البحرين', nameEn: 'Bahrain', dialCode: '+973', flag: '🇧🇭'),
    AppCountry(code: 'BD', name: 'بنغلاديش', nameEn: 'Bangladesh', dialCode: '+880', flag: '🇧🇩'),
    AppCountry(code: 'BB', name: 'باربادوس', nameEn: 'Barbados', dialCode: '+1246', flag: '🇧🇧'),
    AppCountry(code: 'BY', name: 'بيلاروس', nameEn: 'Belarus', dialCode: '+375', flag: '🇧🇾'),
    AppCountry(code: 'BE', name: 'بلجيكا', nameEn: 'Belgium', dialCode: '+32', flag: '🇧🇪'),
    AppCountry(code: 'BZ', name: 'بليز', nameEn: 'Belize', dialCode: '+501', flag: '🇧🇿'),
    AppCountry(code: 'BJ', name: 'بنين', nameEn: 'Benin', dialCode: '+229', flag: '🇧🇯'),
    AppCountry(code: 'BM', name: 'برمودا', nameEn: 'Bermuda', dialCode: '+1441', flag: '🇧🇲'),
    AppCountry(code: 'BT', name: 'بوتان', nameEn: 'Bhutan', dialCode: '+975', flag: '🇧🇹'),
    AppCountry(code: 'BO', name: 'بوليفيا', nameEn: 'Bolivia', dialCode: '+591', flag: '🇧🇴'),
    AppCountry(code: 'BA', name: 'البوسنة والهرسك', nameEn: 'Bosnia and Herzegovina', dialCode: '+387', flag: '🇧🇦'),
    AppCountry(code: 'BW', name: 'بوتسوانا', nameEn: 'Botswana', dialCode: '+267', flag: '🇧🇼'),
    AppCountry(code: 'BR', name: 'البرازيل', nameEn: 'Brazil', dialCode: '+55', flag: '🇧🇷'),
    AppCountry(code: 'IO', name: 'إقليم المحيط الهندي البريطاني', nameEn: 'British Indian Ocean Territory', dialCode: '+246', flag: '🇮🇴'),
    AppCountry(code: 'VG', name: 'جزر فيرجن البريطانية', nameEn: 'British Virgin Islands', dialCode: '+1284', flag: '🇻🇬'),
    AppCountry(code: 'BN', name: 'بروناي', nameEn: 'Brunei', dialCode: '+673', flag: '🇧🇳'),
    AppCountry(code: 'BG', name: 'بلغاريا', nameEn: 'Bulgaria', dialCode: '+359', flag: '🇧🇬'),
    AppCountry(code: 'BF', name: 'بوركينا فاسو', nameEn: 'Burkina Faso', dialCode: '+226', flag: '🇧🇫'),
    AppCountry(code: 'BI', name: 'بوروندي', nameEn: 'Burundi', dialCode: '+257', flag: '🇧🇮'),
    AppCountry(code: 'KH', name: 'كمبوديا', nameEn: 'Cambodia', dialCode: '+855', flag: '🇰🇭'),
    AppCountry(code: 'CM', name: 'الكاميرون', nameEn: 'Cameroon', dialCode: '+237', flag: '🇨🇲'),
    AppCountry(code: 'CA', name: 'كندا', nameEn: 'Canada', dialCode: '+1', flag: '🇨🇦'),
    AppCountry(code: 'CV', name: 'الرأس الأخضر', nameEn: 'Cape Verde', dialCode: '+238', flag: '🇨🇻'),
    AppCountry(code: 'KY', name: 'جزر كايمان', nameEn: 'Cayman Islands', dialCode: '+1345', flag: '🇰🇾'),
    AppCountry(code: 'CF', name: 'جمهورية أفريقيا الوسطى', nameEn: 'Central African Republic', dialCode: '+236', flag: '🇨🇫'),
    AppCountry(code: 'TD', name: 'تشاد', nameEn: 'Chad', dialCode: '+235', flag: '🇹🇩'),
    AppCountry(code: 'CL', name: 'تشيلي', nameEn: 'Chile', dialCode: '+56', flag: '🇨🇱'),
    AppCountry(code: 'CN', name: 'الصين', nameEn: 'China', dialCode: '+86', flag: '🇨🇳'),
    AppCountry(code: 'CX', name: 'جزيرة كريسماس', nameEn: 'Christmas Island', dialCode: '+61', flag: '🇨🇽'),
    AppCountry(code: 'CC', name: 'جزر كوكوس', nameEn: 'Cocos Islands', dialCode: '+61', flag: '🇨🇨'),
    AppCountry(code: 'CO', name: 'كولومبيا', nameEn: 'Colombia', dialCode: '+57', flag: '🇨🇴'),
    AppCountry(code: 'KM', name: 'جزر القمر', nameEn: 'Comoros', dialCode: '+269', flag: '🇰🇲'),
    AppCountry(code: 'CG', name: 'جمهورية الكونغو', nameEn: 'Congo', dialCode: '+242', flag: '🇨🇬'),
    AppCountry(code: 'CD', name: 'جمهورية الكونغو الديمقراطية', nameEn: 'DR Congo', dialCode: '+243', flag: '🇨🇩'),
    AppCountry(code: 'CK', name: 'جزر كوك', nameEn: 'Cook Islands', dialCode: '+682', flag: '🇨🇰'),
    AppCountry(code: 'CR', name: 'كوستاريكا', nameEn: 'Costa Rica', dialCode: '+506', flag: '🇨🇷'),
    AppCountry(code: 'CI', name: 'ساحل العاج', nameEn: "Côte d'Ivoire", dialCode: '+225', flag: '🇨🇮'),
    AppCountry(code: 'HR', name: 'كرواتيا', nameEn: 'Croatia', dialCode: '+385', flag: '🇭🇷'),
    AppCountry(code: 'CU', name: 'كوبا', nameEn: 'Cuba', dialCode: '+53', flag: '🇨🇺'),
    AppCountry(code: 'CY', name: 'قبرص', nameEn: 'Cyprus', dialCode: '+357', flag: '🇨🇾'),
    AppCountry(code: 'CZ', name: 'التشيك', nameEn: 'Czechia', dialCode: '+420', flag: '🇨🇿'),
    AppCountry(code: 'DK', name: 'الدنمارك', nameEn: 'Denmark', dialCode: '+45', flag: '🇩🇰'),
    AppCountry(code: 'DJ', name: 'جيبوتي', nameEn: 'Djibouti', dialCode: '+253', flag: '🇩🇯'),
    AppCountry(code: 'DM', name: 'دومينيكا', nameEn: 'Dominica', dialCode: '+1767', flag: '🇩🇲'),
    AppCountry(code: 'DO', name: 'جمهورية الدومينيكان', nameEn: 'Dominican Republic', dialCode: '+1809', flag: '🇩🇴'),
    AppCountry(code: 'EC', name: 'الإكوادور', nameEn: 'Ecuador', dialCode: '+593', flag: '🇪🇨'),
    AppCountry(code: 'EG', name: 'مصر', nameEn: 'Egypt', dialCode: '+20', flag: '🇪🇬'),
    AppCountry(code: 'SV', name: 'السلفادور', nameEn: 'El Salvador', dialCode: '+503', flag: '🇸🇻'),
    AppCountry(code: 'GQ', name: 'غينيا الاستوائية', nameEn: 'Equatorial Guinea', dialCode: '+240', flag: '🇬🇶'),
    AppCountry(code: 'ER', name: 'إريتريا', nameEn: 'Eritrea', dialCode: '+291', flag: '🇪🇷'),
    AppCountry(code: 'EE', name: 'إستونيا', nameEn: 'Estonia', dialCode: '+372', flag: '🇪🇪'),
    AppCountry(code: 'SZ', name: 'إسواتيني', nameEn: 'Eswatini', dialCode: '+268', flag: '🇸🇿'),
    AppCountry(code: 'ET', name: 'إثيوبيا', nameEn: 'Ethiopia', dialCode: '+251', flag: '🇪🇹'),
    AppCountry(code: 'FK', name: 'جزر فوكلاند', nameEn: 'Falkland Islands', dialCode: '+500', flag: '🇫🇰'),
    AppCountry(code: 'FO', name: 'جزر فارو', nameEn: 'Faroe Islands', dialCode: '+298', flag: '🇫🇴'),
    AppCountry(code: 'FJ', name: 'فيجي', nameEn: 'Fiji', dialCode: '+679', flag: '🇫🇯'),
    AppCountry(code: 'FI', name: 'فنلندا', nameEn: 'Finland', dialCode: '+358', flag: '🇫🇮'),
    AppCountry(code: 'FR', name: 'فرنسا', nameEn: 'France', dialCode: '+33', flag: '🇫🇷'),
    AppCountry(code: 'GF', name: 'غويانا الفرنسية', nameEn: 'French Guiana', dialCode: '+594', flag: '🇬🇫'),
    AppCountry(code: 'PF', name: 'بولينيزيا الفرنسية', nameEn: 'French Polynesia', dialCode: '+689', flag: '🇵🇫'),
    AppCountry(code: 'GA', name: 'الغابون', nameEn: 'Gabon', dialCode: '+241', flag: '🇬🇦'),
    AppCountry(code: 'GM', name: 'غامبيا', nameEn: 'Gambia', dialCode: '+220', flag: '🇬🇲'),
    AppCountry(code: 'GE', name: 'جورجيا', nameEn: 'Georgia', dialCode: '+995', flag: '🇬🇪'),
    AppCountry(code: 'DE', name: 'ألمانيا', nameEn: 'Germany', dialCode: '+49', flag: '🇩🇪'),
    AppCountry(code: 'GH', name: 'غانا', nameEn: 'Ghana', dialCode: '+233', flag: '🇬🇭'),
    AppCountry(code: 'GI', name: 'جبل طارق', nameEn: 'Gibraltar', dialCode: '+350', flag: '🇬🇮'),
    AppCountry(code: 'GR', name: 'اليونان', nameEn: 'Greece', dialCode: '+30', flag: '🇬🇷'),
    AppCountry(code: 'GL', name: 'غرينلاند', nameEn: 'Greenland', dialCode: '+299', flag: '🇬🇱'),
    AppCountry(code: 'GD', name: 'غرينادا', nameEn: 'Grenada', dialCode: '+1473', flag: '🇬🇩'),
    AppCountry(code: 'GP', name: 'غوادلوب', nameEn: 'Guadeloupe', dialCode: '+590', flag: '🇬🇵'),
    AppCountry(code: 'GU', name: 'غوام', nameEn: 'Guam', dialCode: '+1671', flag: '🇬🇺'),
    AppCountry(code: 'GT', name: 'غواتيمالا', nameEn: 'Guatemala', dialCode: '+502', flag: '🇬🇹'),
    AppCountry(code: 'GG', name: 'غيرنزي', nameEn: 'Guernsey', dialCode: '+44', flag: '🇬🇬'),
    AppCountry(code: 'GN', name: 'غينيا', nameEn: 'Guinea', dialCode: '+224', flag: '🇬🇳'),
    AppCountry(code: 'GW', name: 'غينيا بيساو', nameEn: 'Guinea-Bissau', dialCode: '+245', flag: '🇬🇼'),
    AppCountry(code: 'GY', name: 'غيانا', nameEn: 'Guyana', dialCode: '+592', flag: '🇬🇾'),
    AppCountry(code: 'HT', name: 'هايتي', nameEn: 'Haiti', dialCode: '+509', flag: '🇭🇹'),
    AppCountry(code: 'HN', name: 'هندوراس', nameEn: 'Honduras', dialCode: '+504', flag: '🇭🇳'),
    AppCountry(code: 'HK', name: 'هونغ كونغ', nameEn: 'Hong Kong', dialCode: '+852', flag: '🇭🇰'),
    AppCountry(code: 'HU', name: 'المجر', nameEn: 'Hungary', dialCode: '+36', flag: '🇭🇺'),
    AppCountry(code: 'IS', name: 'آيسلندا', nameEn: 'Iceland', dialCode: '+354', flag: '🇮🇸'),
    AppCountry(code: 'IN', name: 'الهند', nameEn: 'India', dialCode: '+91', flag: '🇮🇳'),
    AppCountry(code: 'ID', name: 'إندونيسيا', nameEn: 'Indonesia', dialCode: '+62', flag: '🇮🇩'),
    AppCountry(code: 'IR', name: 'إيران', nameEn: 'Iran', dialCode: '+98', flag: '🇮🇷'),
    AppCountry(code: 'IQ', name: 'العراق', nameEn: 'Iraq', dialCode: '+964', flag: '🇮🇶'),
    AppCountry(code: 'IE', name: 'أيرلندا', nameEn: 'Ireland', dialCode: '+353', flag: '🇮🇪'),
    AppCountry(code: 'IM', name: 'جزيرة مان', nameEn: 'Isle of Man', dialCode: '+44', flag: '🇮🇲'),
    AppCountry(code: 'IL', name: 'إسرائيل', nameEn: 'Israel', dialCode: '+972', flag: '🇮🇱'),
    AppCountry(code: 'IT', name: 'إيطاليا', nameEn: 'Italy', dialCode: '+39', flag: '🇮🇹'),
    AppCountry(code: 'JM', name: 'جامايكا', nameEn: 'Jamaica', dialCode: '+1876', flag: '🇯🇲'),
    AppCountry(code: 'JP', name: 'اليابان', nameEn: 'Japan', dialCode: '+81', flag: '🇯🇵'),
    AppCountry(code: 'JE', name: 'جيرسي', nameEn: 'Jersey', dialCode: '+44', flag: '🇯🇪'),
    AppCountry(code: 'JO', name: 'الأردن', nameEn: 'Jordan', dialCode: '+962', flag: '🇯🇴'),
    AppCountry(code: 'KZ', name: 'كازاخستان', nameEn: 'Kazakhstan', dialCode: '+7', flag: '🇰🇿'),
    AppCountry(code: 'KE', name: 'كينيا', nameEn: 'Kenya', dialCode: '+254', flag: '🇰🇪'),
    AppCountry(code: 'KI', name: 'كيريباتي', nameEn: 'Kiribati', dialCode: '+686', flag: '🇰🇮'),
    AppCountry(code: 'KP', name: 'كوريا الشمالية', nameEn: 'North Korea', dialCode: '+850', flag: '🇰🇵'),
    AppCountry(code: 'KR', name: 'كوريا الجنوبية', nameEn: 'South Korea', dialCode: '+82', flag: '🇰🇷'),
    AppCountry(code: 'KW', name: 'الكويت', nameEn: 'Kuwait', dialCode: '+965', flag: '🇰🇼'),
    AppCountry(code: 'KG', name: 'قيرغيزستان', nameEn: 'Kyrgyzstan', dialCode: '+996', flag: '🇰🇬'),
    AppCountry(code: 'LA', name: 'لاوس', nameEn: 'Laos', dialCode: '+856', flag: '🇱🇦'),
    AppCountry(code: 'LV', name: 'لاتفيا', nameEn: 'Latvia', dialCode: '+371', flag: '🇱🇻'),
    AppCountry(code: 'LB', name: 'لبنان', nameEn: 'Lebanon', dialCode: '+961', flag: '🇱🇧'),
    AppCountry(code: 'LS', name: 'ليسوتو', nameEn: 'Lesotho', dialCode: '+266', flag: '🇱🇸'),
    AppCountry(code: 'LR', name: 'ليبيريا', nameEn: 'Liberia', dialCode: '+231', flag: '🇱🇷'),
    AppCountry(code: 'LY', name: 'ليبيا', nameEn: 'Libya', dialCode: '+218', flag: '🇱🇾'),
    AppCountry(code: 'LI', name: 'ليختنشتاين', nameEn: 'Liechtenstein', dialCode: '+423', flag: '🇱🇮'),
    AppCountry(code: 'LT', name: 'ليتوانيا', nameEn: 'Lithuania', dialCode: '+370', flag: '🇱🇹'),
    AppCountry(code: 'LU', name: 'لوكسمبورغ', nameEn: 'Luxembourg', dialCode: '+352', flag: '🇱🇺'),
    AppCountry(code: 'MO', name: 'ماكاو', nameEn: 'Macau', dialCode: '+853', flag: '🇲🇴'),
    AppCountry(code: 'MG', name: 'مدغشقر', nameEn: 'Madagascar', dialCode: '+261', flag: '🇲🇬'),
    AppCountry(code: 'MW', name: 'مالاوي', nameEn: 'Malawi', dialCode: '+265', flag: '🇲🇼'),
    AppCountry(code: 'MY', name: 'ماليزيا', nameEn: 'Malaysia', dialCode: '+60', flag: '🇲🇾'),
    AppCountry(code: 'MV', name: 'المالديف', nameEn: 'Maldives', dialCode: '+960', flag: '🇲🇻'),
    AppCountry(code: 'ML', name: 'مالي', nameEn: 'Mali', dialCode: '+223', flag: '🇲🇱'),
    AppCountry(code: 'MT', name: 'مالطا', nameEn: 'Malta', dialCode: '+356', flag: '🇲🇹'),
    AppCountry(code: 'MH', name: 'جزر مارشال', nameEn: 'Marshall Islands', dialCode: '+692', flag: '🇲🇭'),
    AppCountry(code: 'MQ', name: 'مارتينيك', nameEn: 'Martinique', dialCode: '+596', flag: '🇲🇶'),
    AppCountry(code: 'MR', name: 'موريتانيا', nameEn: 'Mauritania', dialCode: '+222', flag: '🇲🇷'),
    AppCountry(code: 'MU', name: 'موريشيوس', nameEn: 'Mauritius', dialCode: '+230', flag: '🇲🇺'),
    AppCountry(code: 'YT', name: 'مايوت', nameEn: 'Mayotte', dialCode: '+262', flag: '🇾🇹'),
    AppCountry(code: 'MX', name: 'المكسيك', nameEn: 'Mexico', dialCode: '+52', flag: '🇲🇽'),
    AppCountry(code: 'FM', name: 'ميكرونيزيا', nameEn: 'Micronesia', dialCode: '+691', flag: '🇫🇲'),
    AppCountry(code: 'MD', name: 'مولدوفا', nameEn: 'Moldova', dialCode: '+373', flag: '🇲🇩'),
    AppCountry(code: 'MC', name: 'موناكو', nameEn: 'Monaco', dialCode: '+377', flag: '🇲🇨'),
    AppCountry(code: 'MN', name: 'منغوليا', nameEn: 'Mongolia', dialCode: '+976', flag: '🇲🇳'),
    AppCountry(code: 'ME', name: 'الجبل الأسود', nameEn: 'Montenegro', dialCode: '+382', flag: '🇲🇪'),
    AppCountry(code: 'MS', name: 'مونتسرات', nameEn: 'Montserrat', dialCode: '+1664', flag: '🇲🇸'),
    AppCountry(code: 'MA', name: 'المغرب', nameEn: 'Morocco', dialCode: '+212', flag: '🇲🇦'),
    AppCountry(code: 'MZ', name: 'موزمبيق', nameEn: 'Mozambique', dialCode: '+258', flag: '🇲🇿'),
    AppCountry(code: 'MM', name: 'ميانمار', nameEn: 'Myanmar', dialCode: '+95', flag: '🇲🇲'),
    AppCountry(code: 'NA', name: 'ناميبيا', nameEn: 'Namibia', dialCode: '+264', flag: '🇳🇦'),
    AppCountry(code: 'NR', name: 'ناورو', nameEn: 'Nauru', dialCode: '+674', flag: '🇳🇷'),
    AppCountry(code: 'NP', name: 'نيبال', nameEn: 'Nepal', dialCode: '+977', flag: '🇳🇵'),
    AppCountry(code: 'NL', name: 'هولندا', nameEn: 'Netherlands', dialCode: '+31', flag: '🇳🇱'),
    AppCountry(code: 'NC', name: 'كاليدونيا الجديدة', nameEn: 'New Caledonia', dialCode: '+687', flag: '🇳🇨'),
    AppCountry(code: 'NZ', name: 'نيوزيلندا', nameEn: 'New Zealand', dialCode: '+64', flag: '🇳🇿'),
    AppCountry(code: 'NI', name: 'نيكاراغوا', nameEn: 'Nicaragua', dialCode: '+505', flag: '🇳🇮'),
    AppCountry(code: 'NE', name: 'النيجر', nameEn: 'Niger', dialCode: '+227', flag: '🇳🇪'),
    AppCountry(code: 'NG', name: 'نيجيريا', nameEn: 'Nigeria', dialCode: '+234', flag: '🇳🇬'),
    AppCountry(code: 'NU', name: 'نيوي', nameEn: 'Niue', dialCode: '+683', flag: '🇳🇺'),
    AppCountry(code: 'MK', name: 'مقدونيا الشمالية', nameEn: 'North Macedonia', dialCode: '+389', flag: '🇲🇰'),
    AppCountry(code: 'NO', name: 'النرويج', nameEn: 'Norway', dialCode: '+47', flag: '🇳🇴'),
    AppCountry(code: 'OM', name: 'عمان', nameEn: 'Oman', dialCode: '+968', flag: '🇴🇲'),
    AppCountry(code: 'PK', name: 'باكستان', nameEn: 'Pakistan', dialCode: '+92', flag: '🇵🇰'),
    AppCountry(code: 'PW', name: 'بالاو', nameEn: 'Palau', dialCode: '+680', flag: '🇵🇼'),
    AppCountry(code: 'PS', name: 'فلسطين', nameEn: 'Palestine', dialCode: '+970', flag: '🇵🇸'),
    AppCountry(code: 'PA', name: 'بنما', nameEn: 'Panama', dialCode: '+507', flag: '🇵🇦'),
    AppCountry(code: 'PG', name: 'بابوا غينيا الجديدة', nameEn: 'Papua New Guinea', dialCode: '+675', flag: '🇵🇬'),
    AppCountry(code: 'PY', name: 'باراغواي', nameEn: 'Paraguay', dialCode: '+595', flag: '🇵🇾'),
    AppCountry(code: 'PE', name: 'بيرو', nameEn: 'Peru', dialCode: '+51', flag: '🇵🇪'),
    AppCountry(code: 'PH', name: 'الفلبين', nameEn: 'Philippines', dialCode: '+63', flag: '🇵🇭'),
    AppCountry(code: 'PL', name: 'بولندا', nameEn: 'Poland', dialCode: '+48', flag: '🇵🇱'),
    AppCountry(code: 'PT', name: 'البرتغال', nameEn: 'Portugal', dialCode: '+351', flag: '🇵🇹'),
    AppCountry(code: 'PR', name: 'بورتوريكو', nameEn: 'Puerto Rico', dialCode: '+1787', flag: '🇵🇷'),
    AppCountry(code: 'QA', name: 'قطر', nameEn: 'Qatar', dialCode: '+974', flag: '🇶🇦'),
    AppCountry(code: 'RE', name: 'ريونيون', nameEn: 'Réunion', dialCode: '+262', flag: '🇷🇪'),
    AppCountry(code: 'RO', name: 'رومانيا', nameEn: 'Romania', dialCode: '+40', flag: '🇷🇴'),
    AppCountry(code: 'RU', name: 'روسيا', nameEn: 'Russia', dialCode: '+7', flag: '🇷🇺'),
    AppCountry(code: 'RW', name: 'رواندا', nameEn: 'Rwanda', dialCode: '+250', flag: '🇷🇼'),
    AppCountry(code: 'SA', name: 'السعودية', nameEn: 'Saudi Arabia', dialCode: '+966', flag: '🇸🇦'),
    AppCountry(code: 'SN', name: 'السنغال', nameEn: 'Senegal', dialCode: '+221', flag: '🇸🇳'),
    AppCountry(code: 'RS', name: 'صربيا', nameEn: 'Serbia', dialCode: '+381', flag: '🇷🇸'),
    AppCountry(code: 'SC', name: 'سيشل', nameEn: 'Seychelles', dialCode: '+248', flag: '🇸🇨'),
    AppCountry(code: 'SL', name: 'سيراليون', nameEn: 'Sierra Leone', dialCode: '+232', flag: '🇸🇱'),
    AppCountry(code: 'SG', name: 'سنغافورة', nameEn: 'Singapore', dialCode: '+65', flag: '🇸🇬'),
    AppCountry(code: 'SK', name: 'سلوفاكيا', nameEn: 'Slovakia', dialCode: '+421', flag: '🇸🇰'),
    AppCountry(code: 'SI', name: 'سلوفينيا', nameEn: 'Slovenia', dialCode: '+386', flag: '🇸🇮'),
    AppCountry(code: 'SB', name: 'جزر سليمان', nameEn: 'Solomon Islands', dialCode: '+677', flag: '🇸🇧'),
    AppCountry(code: 'SO', name: 'الصومال', nameEn: 'Somalia', dialCode: '+252', flag: '🇸🇴'),
    AppCountry(code: 'ZA', name: 'جنوب أفريقيا', nameEn: 'South Africa', dialCode: '+27', flag: '🇿🇦'),
    AppCountry(code: 'ES', name: 'إسبانيا', nameEn: 'Spain', dialCode: '+34', flag: '🇪🇸'),
    AppCountry(code: 'LK', name: 'سريلانكا', nameEn: 'Sri Lanka', dialCode: '+94', flag: '🇱🇰'),
    AppCountry(code: 'SD', name: 'السودان', nameEn: 'Sudan', dialCode: '+249', flag: '🇸🇩'),
    AppCountry(code: 'SR', name: 'سورينام', nameEn: 'Suriname', dialCode: '+597', flag: '🇸🇷'),
    AppCountry(code: 'SE', name: 'السويد', nameEn: 'Sweden', dialCode: '+46', flag: '🇸🇪'),
    AppCountry(code: 'CH', name: 'سويسرا', nameEn: 'Switzerland', dialCode: '+41', flag: '🇨🇭'),
    AppCountry(code: 'SY', name: 'سوريا', nameEn: 'Syria', dialCode: '+963', flag: '🇸🇾'),
    AppCountry(code: 'TW', name: 'تايوان', nameEn: 'Taiwan', dialCode: '+886', flag: '🇹🇼'),
    AppCountry(code: 'TJ', name: 'طاجيكستان', nameEn: 'Tajikistan', dialCode: '+992', flag: '🇹🇯'),
    AppCountry(code: 'TZ', name: 'تنزانيا', nameEn: 'Tanzania', dialCode: '+255', flag: '🇹🇿'),
    AppCountry(code: 'TH', name: 'تايلاند', nameEn: 'Thailand', dialCode: '+66', flag: '🇹🇭'),
    AppCountry(code: 'TL', name: 'تيمور الشرقية', nameEn: 'Timor-Leste', dialCode: '+670', flag: '🇹🇱'),
    AppCountry(code: 'TG', name: 'توغو', nameEn: 'Togo', dialCode: '+228', flag: '🇹🇬'),
    AppCountry(code: 'TO', name: 'تونغا', nameEn: 'Tonga', dialCode: '+676', flag: '🇹🇴'),
    AppCountry(code: 'TT', name: 'ترينيداد وتوباغو', nameEn: 'Trinidad and Tobago', dialCode: '+1868', flag: '🇹🇹'),
    AppCountry(code: 'TN', name: 'تونس', nameEn: 'Tunisia', dialCode: '+216', flag: '🇹🇳'),
    AppCountry(code: 'TR', name: 'تركيا', nameEn: 'Turkey', dialCode: '+90', flag: '🇹🇷'),
    AppCountry(code: 'TM', name: 'تركمانستان', nameEn: 'Turkmenistan', dialCode: '+993', flag: '🇹🇲'),
    AppCountry(code: 'TC', name: 'جزر تركس وكايكوس', nameEn: 'Turks and Caicos Islands', dialCode: '+1649', flag: '🇹🇨'),
    AppCountry(code: 'TV', name: 'توفالو', nameEn: 'Tuvalu', dialCode: '+688', flag: '🇹🇻'),
    AppCountry(code: 'UG', name: 'أوغندا', nameEn: 'Uganda', dialCode: '+256', flag: '🇺🇬'),
    AppCountry(code: 'UA', name: 'أوكرانيا', nameEn: 'Ukraine', dialCode: '+380', flag: '🇺🇦'),
    AppCountry(code: 'AE', name: 'الإمارات', nameEn: 'United Arab Emirates', dialCode: '+971', flag: '🇦🇪'),
    AppCountry(code: 'GB', name: 'المملكة المتحدة', nameEn: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
    AppCountry(code: 'US', name: 'الولايات المتحدة', nameEn: 'United States', dialCode: '+1', flag: '🇺🇸'),
    AppCountry(code: 'UY', name: 'أوروغواي', nameEn: 'Uruguay', dialCode: '+598', flag: '🇺🇾'),
    AppCountry(code: 'UZ', name: 'أوزبكستان', nameEn: 'Uzbekistan', dialCode: '+998', flag: '🇺🇿'),
    AppCountry(code: 'VU', name: 'فانواتو', nameEn: 'Vanuatu', dialCode: '+678', flag: '🇻🇺'),
    AppCountry(code: 'VA', name: 'الفاتيكان', nameEn: 'Vatican City', dialCode: '+379', flag: '🇻🇦'),
    AppCountry(code: 'VE', name: 'فنزويلا', nameEn: 'Venezuela', dialCode: '+58', flag: '🇻🇪'),
    AppCountry(code: 'VN', name: 'فيتنام', nameEn: 'Vietnam', dialCode: '+84', flag: '🇻🇳'),
    AppCountry(code: 'VI', name: 'جزر فيرجن الأمريكية', nameEn: 'U.S. Virgin Islands', dialCode: '+1340', flag: '🇻🇮'),
    AppCountry(code: 'YE', name: 'اليمن', nameEn: 'Yemen', dialCode: '+967', flag: '🇾🇪'),
    AppCountry(code: 'ZM', name: 'زامبيا', nameEn: 'Zambia', dialCode: '+260', flag: '🇿🇲'),
    AppCountry(code: 'ZW', name: 'زيمبابوي', nameEn: 'Zimbabwe', dialCode: '+263', flag: '🇿🇼'),
  ];

  /// All countries, alphabetically sorted by their name in the active
  /// display language (so English mode sorts A→Z in English, Arabic mode
  /// sorts أ→ي in Arabic) instead of a single baked-in order.
  static List<AppCountry> get all {
    final list = List<AppCountry>.from(_raw);
    list.sort((a, b) => a.displayName.compareTo(b.displayName));
    return list;
  }

  static AppCountry? byCode(String code) {
    final upper = code.trim().toUpperCase();
    for (final c in _raw) {
      if (c.code == upper) return c;
    }
    return null;
  }

  /// Keyed by the Arabic country name (the stable internal key used
  /// throughout the app/backend) — use [citiesFor] to get the list in the
  /// active display language. City lists only exist for the countries the
  /// product currently has real market data for; every other country falls
  /// back to a free-text city field in [CountryCityPicker].
  static const Map<String, List<String>> citiesByCountry = {
    'مصر': [
      'القاهرة', 'الجيزة', 'الإسكندرية', 'الدقهلية', 'الشرقية',
      'القليوبية', 'البحيرة', 'المنوفية', 'الغربية', 'كفر الشيخ',
      'دمياط', 'بورسعيد', 'الإسماعيلية', 'السويس', 'شمال سيناء',
      'جنوب سيناء', 'البحر الأحمر', 'أسيوط', 'سوهاج', 'قنا',
      'الأقصر', 'أسوان', 'المنيا', 'بني سويف', 'الفيوم',
      'الوادي الجديد', 'مطروح',
    ],
    'السعودية': [
      'الرياض', 'جدة', 'مكة المكرمة', 'المدينة المنورة', 'الدمام',
      'الخبر', 'تبوك', 'أبها', 'نجران', 'جازان', 'حائل', 'القصيم',
    ],
    'الإمارات': [
      'دبي', 'أبوظبي', 'الشارقة', 'عجمان', 'رأس الخيمة',
      'الفجيرة', 'أم القيوين',
    ],
    'الكويت': ['مدينة الكويت', 'حولي', 'الفروانية', 'مبارك الكبير', 'الأحمدي', 'الجهراء'],
    'قطر': ['الدوحة', 'الريان', 'الوكرة', 'الخور', 'الشمال'],
    'البحرين': ['المنامة', 'المحرق', 'الرفاع', 'مدينة عيسى', 'مدينة حمد'],
    'عمان': ['مسقط', 'صلالة', 'نزوى', 'صحار', 'السيب'],
    'الأردن': ['عمان', 'إربد', 'الزرقاء', 'العقبة', 'السلط'],
    'العراق': ['بغداد', 'البصرة', 'الموصل', 'أربيل', 'النجف', 'كربلاء'],
    'لبنان': ['بيروت', 'طرابلس', 'صيدا', 'صور', 'زحلة'],
    'سوريا': ['دمشق', 'حلب', 'حمص', 'حماة', 'اللاذقية'],
    'ليبيا': ['طرابلس', 'بنغازي', 'مصراتة', 'الزاوية'],
    'تونس': ['تونس', 'صفاقس', 'سوسة', 'القيروان', 'بنزرت'],
    'المغرب': ['الرباط', 'الدار البيضاء', 'فاس', 'مراكش', 'طنجة', 'أكادير'],
    'الجزائر': ['الجزائر', 'وهران', 'قسنطينة', 'عنابة', 'بليدة'],
    'السودان': ['الخرطوم', 'أم درمان', 'بورتسودان', 'كسلا'],
    'اليمن': ['صنعاء', 'عدن', 'تعز', 'الحديدة', 'إب'],
    'فلسطين': ['رام الله', 'غزة', 'الخليل', 'نابلس', 'جنين'],
  };

  /// English city names, keyed by the same Arabic country key as
  /// [citiesByCountry] so the two lists stay index-aligned.
  static const Map<String, List<String>> citiesByCountryEn = {
    'مصر': [
      'Cairo', 'Giza', 'Alexandria', 'Dakahlia', 'Sharqia',
      'Qalyubia', 'Beheira', 'Monufia', 'Gharbia', 'Kafr El Sheikh',
      'Damietta', 'Port Said', 'Ismailia', 'Suez', 'North Sinai',
      'South Sinai', 'Red Sea', 'Assiut', 'Sohag', 'Qena',
      'Luxor', 'Aswan', 'Minya', 'Beni Suef', 'Faiyum',
      'New Valley', 'Matrouh',
    ],
    'السعودية': [
      'Riyadh', 'Jeddah', 'Makkah', 'Madinah', 'Dammam',
      'Khobar', 'Tabuk', 'Abha', 'Najran', 'Jazan', 'Hail', 'Qassim',
    ],
    'الإمارات': [
      'Dubai', 'Abu Dhabi', 'Sharjah', 'Ajman', 'Ras Al Khaimah',
      'Fujairah', 'Umm Al Quwain',
    ],
    'الكويت': ['Kuwait City', 'Hawalli', 'Farwaniya', 'Mubarak Al-Kabeer', 'Ahmadi', 'Jahra'],
    'قطر': ['Doha', 'Al Rayyan', 'Al Wakrah', 'Al Khor', 'Al Shamal'],
    'البحرين': ['Manama', 'Muharraq', 'Riffa', 'Isa Town', 'Hamad Town'],
    'عمان': ['Muscat', 'Salalah', 'Nizwa', 'Sohar', 'Seeb'],
    'الأردن': ['Amman', 'Irbid', 'Zarqa', 'Aqaba', 'Salt'],
    'العراق': ['Baghdad', 'Basra', 'Mosul', 'Erbil', 'Najaf', 'Karbala'],
    'لبنان': ['Beirut', 'Tripoli', 'Sidon', 'Tyre', 'Zahle'],
    'سوريا': ['Damascus', 'Aleppo', 'Homs', 'Hama', 'Latakia'],
    'ليبيا': ['Tripoli', 'Benghazi', 'Misrata', 'Zawiya'],
    'تونس': ['Tunis', 'Sfax', 'Sousse', 'Kairouan', 'Bizerte'],
    'المغرب': ['Rabat', 'Casablanca', 'Fes', 'Marrakech', 'Tangier', 'Agadir'],
    'الجزائر': ['Algiers', 'Oran', 'Constantine', 'Annaba', 'Blida'],
    'السودان': ['Khartoum', 'Omdurman', 'Port Sudan', 'Kassala'],
    'اليمن': ['Sanaa', 'Aden', 'Taiz', 'Al Hudaydah', 'Ibb'],
    'فلسطين': ['Ramallah', 'Gaza', 'Hebron', 'Nablus', 'Jenin'],
  };

  /// Cities for [countryArabicName] in the currently active display
  /// language, falling back to the Arabic list if no translation exists.
  static List<String> citiesFor(String countryArabicName) {
    if (!LocaleService.isArabic) {
      final en = citiesByCountryEn[countryArabicName];
      if (en != null) return en;
    }
    return citiesByCountry[countryArabicName] ?? const [];
  }
}
