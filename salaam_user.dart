// SALAAM S2 — Complete Flutter User App
// Firebase Realtime DB: https://salaam-6576c-default-rtdb.firebaseio.com/
// ═══════════════════════════════════════════════════════════════════════════
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const SalaamApp());

// ─── Firebase Config ────────────────────────────────────────────────────────
const String _fbBase = 'https://salaam-6576c-default-rtdb.firebaseio.com';

// ─── Profile Image (placeholder base64 1x1 pink pixel) ─────────────────────
const String _profileB64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwADhQGAWjR9awAAAABJRU5ErkJggg==';
Uint8List get profileBytes => base64Decode(_profileB64);

// ─── Persisted Device Key (1 key per device, no refresh) ────────────────────
String? _persistedDeviceKey;

// ─── Theme System ───────────────────────────────────────────────────────────
class AppTheme {
  final String name;
  final Color primary, dark, toolbar, bg, textDark, textLight, accent, cardBg;
  final Brightness brightness;
  const AppTheme(
      {required this.name,
      required this.primary,
      required this.dark,
      required this.toolbar,
      required this.bg,
      required this.textDark,
      required this.textLight,
      required this.accent,
      required this.cardBg,
      this.brightness = Brightness.light});
}

const kThemes = [
  AppTheme(
      name: 'Salaam Pink',
      primary: Color(0xFFE8B4B8),
      dark: Color(0xFF1a1a2e),
      toolbar: Color(0xFFC9A9A6),
      bg: Color(0xFFF5E6E8),
      textDark: Color(0xFF1a1a2e),
      textLight: Colors.white,
      accent: Color(0xFFE8B4B8),
      cardBg: Colors.white),
  AppTheme(
      name: 'Day Light',
      primary: Color(0xFFE3ECFF),
      dark: Color(0xFF1E3A8A),
      toolbar: Color(0xFFBFD4FF),
      bg: Color(0xFFF8FAFF),
      textDark: Color(0xFF1E3A8A),
      textLight: Colors.white,
      accent: Color(0xFF3B82F6),
      cardBg: Colors.white),
  AppTheme(
      name: 'Night Dark',
      primary: Color(0xFF1E1E2E),
      dark: Color(0xFF11111B),
      toolbar: Color(0xFF313244),
      bg: Color(0xFF181825),
      textDark: Color(0xFFCDD6F4),
      textLight: Color(0xFFCDD6F4),
      accent: Color(0xFFCBA6F7),
      cardBg: Color(0xFF313244),
      brightness: Brightness.dark),
  AppTheme(
      name: 'Forest Green',
      primary: Color(0xFFD4EDDA),
      dark: Color(0xFF1B5E20),
      toolbar: Color(0xFFA5D6A7),
      bg: Color(0xFFE8F5E9),
      textDark: Color(0xFF1B5E20),
      textLight: Colors.white,
      accent: Color(0xFF4CAF50),
      cardBg: Colors.white),
  AppTheme(
      name: 'Ocean Blue',
      primary: Color(0xFFB2EBF2),
      dark: Color(0xFF006064),
      toolbar: Color(0xFF80DEEA),
      bg: Color(0xFFE0F7FA),
      textDark: Color(0xFF006064),
      textLight: Colors.white,
      accent: Color(0xFF00BCD4),
      cardBg: Colors.white),
  // 5 NEW THEMES
  AppTheme(
      name: 'Sunset Orange',
      primary: Color(0xFFFFE0B2),
      dark: Color(0xFFBF360C),
      toolbar: Color(0xFFFFCC80),
      bg: Color(0xFFFFF3E0),
      textDark: Color(0xFFBF360C),
      textLight: Colors.white,
      accent: Color(0xFFFF9800),
      cardBg: Colors.white),
  AppTheme(
      name: 'Royal Purple',
      primary: Color(0xFFE1BEE7),
      dark: Color(0xFF4A148C),
      toolbar: Color(0xFFCE93D8),
      bg: Color(0xFFF3E5F5),
      textDark: Color(0xFF4A148C),
      textLight: Colors.white,
      accent: Color(0xFF9C27B0),
      cardBg: Colors.white),
  AppTheme(
      name: 'Midnight Blue',
      primary: Color(0xFF0D1B2A),
      dark: Color(0xFF0A1628),
      toolbar: Color(0xFF1B2838),
      bg: Color(0xFF0D1B2A),
      textDark: Color(0xFFE0E6ED),
      textLight: Color(0xFFE0E6ED),
      accent: Color(0xFF48CAE4),
      cardBg: Color(0xFF1B2838),
      brightness: Brightness.dark),
  AppTheme(
      name: 'Cherry Red',
      primary: Color(0xFFFFCDD2),
      dark: Color(0xFFB71C1C),
      toolbar: Color(0xFFEF9A9A),
      bg: Color(0xFFFFEBEE),
      textDark: Color(0xFFB71C1C),
      textLight: Colors.white,
      accent: Color(0xFFF44336),
      cardBg: Colors.white),
  AppTheme(
      name: 'AMOLED Black',
      primary: Color(0xFF000000),
      dark: Color(0xFF000000),
      toolbar: Color(0xFF1A1A1A),
      bg: Color(0xFF000000),
      textDark: Color(0xFFFFFFFF),
      textLight: Color(0xFFE0E0E0),
      accent: Color(0xFFBB86FC),
      cardBg: Color(0xFF1A1A1A),
      brightness: Brightness.dark),
];

final themeNotifier = ValueNotifier<int>(0);
AppTheme get kT => kThemes[themeNotifier.value];

// ─── Alphabet Data ──────────────────────────────────────────────────────────
final Map<String, List<String>> alphaData = {
  'A': ['𝐀','𝐴','𝑨','𝒜','𝓐','𝘈','𝗔','𝙰','🅐','🄰','Ⓐ','🅰','α','ᴀ','ᗩ','Λ','ʌ','∆','Δ','ą','ǟ','Ⱥ'],
  'B': ['𝐁','𝐵','𝑩','ℬ','𝓑','𝘉','𝗕','𝙱','🅑','🄱','Ⓑ','🅱','β','ʙ','ᗷ','ß','฿','Ɓ','Ƀ'],
  'C': ['𝐂','𝐶','𝑪','𝒞','𝓒','𝘊','𝗖','𝙲','🅒','🄲','Ⓒ','©','¢','ᴄ','☾','↻'],
  'D': ['𝐃','𝐷','𝑫','𝒟','𝓓','𝘋','𝗗','𝙳','🅓','🄳','Ⓓ','🅳','δ','ᴅ','Ɗ','Đ','ð','Ð'],
  'E': ['𝐄','𝐸','𝑬','ℰ','𝓔','𝘌','𝗘','𝙴','🅔','🄴','Ⓔ','🅴','ε','ᴇ','Ɛ','Ξ','Σ','∑','∈','∃'],
  'F': ['𝐅','𝐹','𝑭','ℱ','𝓕','𝘍','𝗙','𝙵','🅕','🄵','Ⓕ','🅵','ƒ','ғ','₣','℉'],
  'G': ['𝐆','𝐺','𝑮','𝒢','𝓖','𝘎','𝗚','𝙶','🅖','🄶','Ⓖ','🅶','ɢ','₲'],
  'H': ['𝐇','𝐻','𝑯','ℋ','𝓗','𝘏','𝗛','𝙷','🅗','🄷','Ⓗ','🅷','ʜ','ᕼ'],
  'I': ['𝐈','𝐼','𝑰','ℐ','𝓘','𝘐','𝗜','𝙸','🅘','🄸','Ⓘ','🅸','ι','ɪ','Ⅰ','丨'],
  'J': ['𝐉','𝐽','𝑱','𝒥','𝓙','𝘑','𝗝','𝙹','🅙','🄹','Ⓙ','🅹','ᴊ','ⅉ','ɉ'],
  'K': ['𝐊','𝐾','𝑲','𝒦','𝓚','𝘒','𝗞','𝙺','🅚','🄺','Ⓚ','🅺','κ','ᴋ','₭'],
  'L': ['𝐋','𝐿','𝑳','ℒ','𝓛','𝘓','𝗟','𝙻','🅛','🄻','Ⓛ','🅻','ʟ','₤','£','Ⱡ'],
  'M': ['𝐌','𝑀','𝑴','ℳ','𝓜','𝘔','𝗠','𝙼','🅜','🄼','Ⓜ','🅼','м','ᴍ','₥'],
  'N': ['𝐍','𝑁','𝑵','𝒩','𝓝','𝘕','𝗡','𝙽','🅝','🄽','Ⓝ','🅽','η','ɴ','₦'],
  'O': ['𝐎','𝑂','𝑶','𝒪','𝓞','𝘖','𝗢','𝙾','🅞','🄾','Ⓞ','🅾','ο','ᴏ'],
  'P': ['𝐏','𝑃','𝑷','𝒫','𝓟','𝘗','𝗣','𝙿','🅟','🄿','Ⓟ','🅿','ρ','ᴘ','₱'],
  'Q': ['𝐐','𝑄','𝑸','𝒬','𝓠','𝘘','𝗤','𝚀','🅠','🅀','Ⓠ','🆀'],
  'R': ['𝐑','𝑅','𝑹','ℛ','𝓡','𝘙','𝗥','𝚁','🅡','🅁','Ⓡ','🆁','я','ʀ','Ɽ'],
  'S': ['𝐒','𝑆','𝑺','𝒮','𝓢','𝘚','𝗦','𝚂','🅢','🅂','Ⓢ','🆂','ѕ','ꜱ','₴'],
  'T': ['𝐓','𝑇','𝑻','𝒯','𝓣','𝘛','𝗧','𝚃','🅣','🅃','Ⓣ','🆃','т','ᴛ','₮'],
  'U': ['𝐔','𝑈','𝑼','𝒰','𝓤','𝘜','𝗨','𝚄','🅤','🅄','Ⓤ','🆄','υ','ᴜ','Ʉ'],
  'V': ['𝐕','𝑉','𝑽','𝒱','𝓥','𝘝','𝗩','𝚅','🅥','🅅','Ⓥ','🆅','ν','ᴠ','Ⅴ'],
  'W': ['𝐖','𝑊','𝑾','𝒲','𝓦','𝘞','𝗪','𝚆','🅦','🅆','Ⓦ','🆆','ω','ᴡ','₩'],
  'X': ['𝐗','𝑋','𝑿','𝒳','𝓧','𝘟','𝗫','𝚇','🅧','🅇','Ⓧ','🆇','χ','х'],
  'Y': ['𝐘','𝑌','𝒀','𝒴','𝓨','𝘠','𝗬','𝚈','🅨','🅈','Ⓨ','🆈','у','ʏ','Ɏ'],
  'Z': ['𝐙','𝑍','𝒁','𝒵','𝓩','𝘡','𝗭','𝚉','🅩','🅉','Ⓩ','🆉','ᴢ','Ⱬ'],
};

// ─── Category Data ──────────────────────────────────────────────────────────
final Map<String, List<String>> catData = {
  'cat_1': ['⃢','⃞','⃟','⃝','❍','ᤩ','𝄒','ؖ','̽','͓','̍','̩','̎','͟','͈','͞','̲','̅','̱','̄','̈́','͊','̿','̳','̑','̮','̆','̯','̣','̇','̜','͑','̹','͗','͋','͌','̂','̌','͐','̀','́','̖','̗','̓','ͅ','̋','̏','̺','͆','̾','̉','̔','̒','̪','̚','͉','̘','̙','̝','̞','̭','̬','̫','̼','̦','̠','̟','̻','͇','͍','͎','͔','͕','͖','͙','͚','̕','̛','̢','̧','̨','̊','͂','̰','̃','̴','̤','̈','̥','͛','̐','͒','̵','̶','࣯'],
  'cat_2': ['꧁༒Name༒꧂','★彡Name彡★','⚡Name','『Name』','✿Name✿','×͜× Name','⎯Name️','꧁Name'],
  'cat_3': ['⎯꯭̽𓆩 ꯭⃨̌','⎯꯭̽💗⃪꯭፝𝆭ᚐ꯭','꯭ ⃪꯭⃛👅꯭᪳𑫩꯭','⎯꯭̽💗','᭼⎯᪵⎯꯭̽𝆺꯭𝅥','༏⎯꯭','💋⃝⃪⃚⃜🎄⃪꯭⃜ ‌⃪‌ ᷟ','⎯꯭̽𝅃꯭᳚⚡','⎯꯭᪵̽•!!꯭','꯭𝆭🍭⃪꯭⃜','𝆺𝅥⎯꯭̽° ','──⃜〬͢͢','⟶꯭𝆭🌈','⎯꯭̽⸙𝆺꯭𝅥','⎯꯭̽❥','⎯꯭⃰❀','⎯꯭ ꯭〫𝆹𝅥','𝁘꯭𓆩꯭','🌸⃪꯭̈𝆥','𓆩֪ۤ','⟶̽𓆩⃪᷼','᭮͜͡ ̴','𝁘ໍ͢','⎯꯭ᷱ᪳᪳̍❀꯭','⟵꯭᪵᪳𓆩꯭❥','⎯꯭̊𝆆𝆭🐼꯭ᷱ᪳̆𑙃','꯭ ꯭⎯꯭᪵᪳᷵💖꯭𑩑𑪐⃛','𝆺𝅥⎯꯭̽° ','𝆺⎯⎯꯭፝֟͡🍒꯭','⎯꯭꯭֯ ꯭⋆꯭꯭꯭꯭💸꯭꯭','𓂃⃪⃨𝆭︠ꪳ','𓂃ֶ֯','⎯꯭̽᭥'],
  'cat_4': ['∅','∁','∂','∃','∄','∈','∉','∊','∋','∌','∍','∎','∏','∐'],
  'cat_5': ['∲','∳','∴','∵','∶','∷','∸','∹','∺','∻','∼','∽','∾','∿'],
  'cat_6': ['ZERO WIDTH NO-BREAK SPACE ( )','HALFWIDTH HANGUL FILLER ( )','INVISIBLE SEPARATOR (⁣)','INVISIBLE PLUS (⁤)','INHIBIT SYMMETRIC SWAPPING (⁪)','ACTIVATE SYMMETRIC SWAPPING (⁫)','INHIBIT ARABIC FORM SHAPING (⁬)','ACTIVATE ARABIC FORM SHAPING (⁭)','NATIONAL DIGIT SHAPES (⁮)','NOMINAL DIGIT SHAPES (⁯)','IDEOGRAPHIC SPACE ( )','BRAILLE PATTERN BLANK (⠀)','HANGUL FILLER (ㅤ)','CHARACTER TABULATION (\t)','SPACE ( )','SOFT HYPHEN (\u00AD)','COMBINING GRAPHEME JOINER (\u034F)','ARABIC LETTER MARK (\u061C)','OGHAM SPACE MARK (\u1680)','HAIR SPACE (\u200A)','ZERO WIDTH SPACE (\u200B)','ZERO WIDTH NON-JOINER (\u200C)','ZERO WIDTH JOINER (\u200D)','LEFT-TO-RIGHT MARK (\u200E)','RIGHT-TO-LEFT MARK (\u200F)','NARROW NO-BREAK SPACE (\u202F)','MEDIUM MATHEMATICAL SPACE (\u205F)','WORD JOINER (\u2060)','FUNCTION APPLICATION (\u2061)','INVISIBLE TIMES (\u2062)','EN QUAD (\u2000)','EM QUAD (\u2001)','EN SPACE (\u2002)','EM SPACE (\u2003)','THREE-PER-EM SPACE (\u2004)','FOUR-PER-EM SPACE (\u2005)','SIX-PER-EM SPACE (\u2006)','FIGURE SPACE (\u2007)','PUNCTUATION SPACE (\u2008)','THIN SPACE (\u2009)'],
  'cat_7': ['❀','❁','❂','❃','❄','❅','❆','❇','❈','❉','❊','❋','❖','❘','❙','❚','❛','❜','❝','❞','❡','❢','❣','❤','❥','❦','❧','➔','➘','➙','➚','➛','➜'],
  'cat_8': ['ᴀ','ʙ','ᴄ','ᴅ','ᴇ','ғ','ɢ','ʜ','ɪ','ᴊ','ᴋ','ʟ','ᴍ','ɴ','ᴏ','ᴘ','ǫ','ʀ','s','ᴛ','ᴜ','ᴠ','ᴡ','x','ʏ','ᴢ'],
  'cat_9': ['∅','∁','∂','∃','∄','∈','∉','∊','∋','∌','∍','∎','∏','∐','∑','−','∓','∔','∕','∖','∗','∘','∙','√','∛','∜','∝','∞','∟','∠','∡','∢'],
  'cat_10': ['α','β','γ','δ','ε','ζ','η','θ','ι','κ','λ','μ','ν','ξ','ο','π','ρ','σ','τ','υ','φ','χ','ψ','ω','Α','Β','Γ','Δ','Ε','Ζ','Η','Θ'],
  'cat_11': ['½','⅓','¼','⅕','⅙','⅐','⅛','⅑','⅒','⅔','⅖','¾','⅗','⅜','⅘','⅚','⅝','⅞','⁰','¹','²','³','⁴','⁵','⁶','⁷','⁸','⁹','₀','₁','₂','₃'],
  'cat_12': ['✬','✭','✮','✯','✰','✱','✲','✳','✴','✵','✶','✷','✸','✹','✺','✻','✼','✽','✾','✿','❀','❁','★','☆','⭐','🌟','💫','⚝'],
  'cat_13': ['➝','➞','➟','➠','➡','➢','➣','➤','➥','➦','➧','➨','➩','➪','➫','➬','➭','➮','➯','➱','➲','➳','➴','➵','➶','➷','➸','➹','→','←','↑','↓'],
  'cat_14': ['😀','😁','😂','🤣','😃','😄','😅','😆','😉','😊','😋','😎','😍','😘','🥰','😗','😙','😚','🙂','🤗','🤩','🤔','🤨','😐','😑','😶','🙄','😏','😣','😥','😮','🤐'],
  'cat_15': ['⟐','⟑','⟒','⟓','⟔','⟕','⟖','⟗','⟘','⟙','⟚','⟛','⟜','⟝','⟞','⟟','⟠','⟡','⟢','⟣','⟤','⟥','⟦','⟧','⟨','⟩','⟪','⟫'],
  'cat_16': ['⟞','⟟','⟠','⟡','⟢','⟣','⟤','⟥','⟦','⟧','⟨','⟩','⟪','⟫'],
  'cat_17': ['あ','い','う','え','お','か','き','く','け','こ','さ','し','す','せ','そ','た','ち','つ','て','と'],
  'cat_18': ['अ','आ','इ','ई','उ','ऊ','ऋ','ए','ऐ','ओ','औ','क','ख','ग','घ','ङ','च','छ','ज','झ'],
  'cat_19': ['ا','ب','ت','ث','ج','ح','خ','د','ذ','ر','ز','س','ش','ص','ض','ط','ظ','ع','غ','ف'],
  'cat_20': ['A','B','C','D','E','F','G','H','I','J','K','L','M','N','O','P','Q','R','S','T','U','V','W','X','Y','Z'],
  'cat_21': ['À','Á','Â','Ã','Ä','Å','Æ','Ç','È','É','Ê','Ë','Ì','Í','Î','Ï','Ð','Ñ','Ò','Ó','Ô','Õ','Ö','Ø','Ù','Ú'],
  'cat_22': ['ア','イ','ウ','エ','オ','カ','キ','ク','ケ','コ','サ','シ','ス','セ','ソ','タ','チ','ツ','テ','ト'],
  'cat_23': ['က','ခ','ဂ','င','စ','ဆ','ဇ','ည','တ','ထ','ဒ','န','ပ','ဖ'],
  'cat_24': ['А','Б','В','Г','Д','Е','Ё','Ж','З','И','Й','К','Л','М','Н','О','П','Р','С','Т','У','Ф','Х','Ц','Ч','Ш'],
  'cat_25': ['𐌀','𐌁','𐌂','𐌃','𐌄','𐌅','𐌆','𐌇','𐌈','𐌉','𐌊','𐌋','𐌌','𐌍'],
  'cat_26': ['ࡀ','ࡁ','ࡂ','ࡃ','ࡄ','ࡅ','ࡆ','ࡇ','ࡈ','ࡉ','ࡊ','ࡋ','ࡌ','ࡍ'],
  'cat_27': ['𐤀','𐤁','𐤂','𐤃','𐤄','𐤅','𐤆','𐤇','𐤈','𐤉','𐤊','𐤋','𐤌','𐤍'],
  'cat_28': ['𓀀','𓀁','𓀂','𓀃','𓀄','𓀅','𓀆','𓀇','𓀈','𓀉','𓀊','𓀋','𓀌','𓀍'],
  'cat_29': ['ዀ','ዂ','ዃ','ዄ','ወ','ዉ','ዊ','ዋ','ዌ','ው'],
  'cat_30': ['𐒀','𐒁','𐒂','𐒃','𐒄','𐒅','𐒆','𐒇','𐒈','𐒉','𐒊','𐒋','𐒌','𐒍'],
};

// ─── Extract char from blank label ──────────────────────────────────────────
String _extractBlankChar(String raw) {
  final s = raw.lastIndexOf('(');
  final e = raw.lastIndexOf(')');
  if (s != -1 && e > s) return raw.substring(s + 1, e);
  final m = RegExp(r'\\u([0-9a-fA-F]{4})').firstMatch(raw);
  if (m != null) return String.fromCharCode(int.parse(m.group(1)!, radix: 16));
  return ' ';
}

// ─── Tab Definitions ────────────────────────────────────────────────────────
const List<Map<String, String>> kVisibleTabs = [
  {'key': 'ALPHA', 'label': 'ALPHABET'},
  {'key': 'cat_1', 'label': 'COMBINING'},
  {'key': 'cat_2', 'label': 'STYLES'},
  {'key': 'cat_3', 'label': 'INTRO'},
  {'key': 'cat_4', 'label': 'OUTRO'},
  {'key': 'cat_5', 'label': 'URDU'},
  {'key': 'cat_6', 'label': 'BLANK'},
  {'key': 'cat_7', 'label': 'DECORATIONS'},
  {'key': 'cat_8', 'label': 'LITTLE ABC'},
  {'key': 'cat_9', 'label': 'SETS'},
  {'key': 'cat_10', 'label': 'GREEK'},
  {'key': 'cat_11', 'label': 'NUMBERS'},
  {'key': 'cat_12', 'label': 'STARS'},
  {'key': 'cat_13', 'label': 'ARROWS'},
  {'key': 'cat_14', 'label': 'EMOJIS'},
  {'key': 'cat_15', 'label': 'GEOMETRIC'},
];

const List<Map<String, String>> kAllCatsTabs = [
  {'key': 'cat_16', 'label': 'Geometric 2'},
  {'key': 'cat_17', 'label': 'Hiragana'},
  {'key': 'cat_18', 'label': 'Indic'},
  {'key': 'cat_19', 'label': 'Arabic'},
  {'key': 'cat_20', 'label': 'Basic Latin'},
  {'key': 'cat_21', 'label': 'Latin-1'},
  {'key': 'cat_22', 'label': 'Katakana'},
  {'key': 'cat_23', 'label': 'Myanmar'},
  {'key': 'cat_24', 'label': 'Cyrillic'},
  {'key': 'cat_25', 'label': 'Ancient'},
  {'key': 'cat_26', 'label': 'Mandaic'},
  {'key': 'cat_27', 'label': 'Phoenician'},
  {'key': 'cat_28', 'label': 'Egyptian'},
  {'key': 'cat_29', 'label': 'Ethiopic'},
  {'key': 'cat_30', 'label': 'Osmanya'},
];

const Set<String> kTemplateTabs = {'cat_2', 'cat_3', 'cat_4', 'cat_5', 'SAVED'};

// ─── Firebase Helper ────────────────────────────────────────────────────────
class FirebaseHelper {
  static Future<Map<String, dynamic>?> get(String path) async {
    try {
      final res = await http.get(Uri.parse('$_fbBase/$path.json'));
      if (res.statusCode == 200 && res.body != 'null') {
        return json.decode(res.body) as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> getAny(String path) async {
    try {
      final res = await http.get(Uri.parse('$_fbBase/$path.json'));
      if (res.statusCode == 200 && res.body != 'null') {
        final decoded = json.decode(res.body);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> put(String path, dynamic data) async {
    try {
      final res = await http.put(Uri.parse('$_fbBase/$path.json'),
          body: json.encode(data),
          headers: {'Content-Type': 'application/json'});
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> post(String path, dynamic data) async {
    try {
      final res = await http.post(Uri.parse('$_fbBase/$path.json'),
          body: json.encode(data),
          headers: {'Content-Type': 'application/json'});
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        return decoded['name'];
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> delete(String path) async {
    try {
      final res = await http.delete(Uri.parse('$_fbBase/$path.json'));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

// ─── Device Key Generator ───────────────────────────────────────────────────
String _generateDeviceKey() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rng = Random();
  final suffix = List.generate(10, (_) => chars[rng.nextInt(chars.length)]).join();
  return 'SALAAM-$suffix';
}

// ═══════════════════════════════════════════════════════════════════════════
// APP ROOT
// ═══════════════════════════════════════════════════════════════════════════
class SalaamApp extends StatelessWidget {
  const SalaamApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: themeNotifier,
        builder: (_, __, ___) => MaterialApp(
          title: 'Salaam S2',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: kT.primary,
              brightness: kT.brightness,
            ),
            scaffoldBackgroundColor: kT.bg,
            useMaterial3: true,
          ),
          home: const AuthGate(),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// AUTH GATE - Device Key Authentication
// ═══════════════════════════════════════════════════════════════════════════
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String _deviceKey = '';
  bool _loading = true;
  bool _isActive = false;
  String _banMessage = '';
  bool _autoChecking = false;

  @override
  void initState() {
    super.initState();
    _initKey();
  }

  void _startAutoCheck() {
    if (_autoChecking) return;
    _autoChecking = true;
    _autoCheckStatus();
  }

  Future<void> _autoCheckStatus() async {
    while (_autoChecking && mounted && !_isActive) {
      await Future.delayed(const Duration(seconds: 5));
      if (!mounted || _isActive) break;
      final data = await FirebaseHelper.get('users/$_deviceKey');
      if (data != null && data['active'] == true && mounted) {
        setState(() => _isActive = true);
        _autoChecking = false;
        _checkForUpdate();
        return;
      }
    }
  }

  @override
  void dispose() {
    _autoChecking = false;
    super.dispose();
  }

  Future<void> _initKey() async {
    // Reuse existing key if already generated in this session (1 key per device)
    if (_persistedDeviceKey != null) {
      _deviceKey = _persistedDeviceKey!;
    } else {
      _deviceKey = _generateDeviceKey();
      _persistedDeviceKey = _deviceKey;
    }

    // Check Firebase for this key
    final existing = await FirebaseHelper.get('users/$_deviceKey');
    if (existing == null) {
      // New device - register key with Firebase
      await FirebaseHelper.put('users/$_deviceKey', {
        'key': _deviceKey,
        'name': 'Salaam',
        'active': false,
        'banned': false,
        'banMessage': '',
        'registeredAt': DateTime.now().toIso8601String(),
        'lastSeen': DateTime.now().toIso8601String(),
      });
      setState(() => _loading = false);
    } else {
      // Update last seen
      FirebaseHelper.put(
          'users/$_deviceKey/lastSeen', DateTime.now().toIso8601String());

      final banned = existing['banned'] == true;
      final active = existing['active'] == true;
      if (banned) {
        _banMessage =
            (existing['banMessage'] ?? 'You have been banned.').toString();
        setState(() {
          _loading = false;
          _isActive = false;
        });
        return;
      }
      if (active) {
        setState(() {
          _loading = false;
          _isActive = true;
        });
        _checkForUpdate();
        return;
      }
      setState(() => _loading = false);
    }
  }

  Future<void> _checkForUpdate() async {
    final updateData = await FirebaseHelper.get('appUpdate');
    if (updateData != null && mounted) {
      final info = updateData['info']?.toString() ?? 'New update available!';
      final link = updateData['link']?.toString() ?? '';
      if (link.isNotEmpty) {
        _showUpdateDialog(info, link);
      }
    }
  }

  void _showUpdateDialog(String info, String link) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              backgroundColor: kT.dark,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: kT.accent.withOpacity(0.15), shape: BoxShape.circle),
                      child: Icon(Icons.system_update_rounded,
                          color: kT.accent, size: 48)),
                  const SizedBox(height: 16),
                  Text('Update Available!',
                      style: TextStyle(
                          color: kT.textLight,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(info,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: kT.textLight.withOpacity(0.7),
                          fontSize: 14,
                          height: 1.5)),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () => SystemNavigator.pop(),
                            style: OutlinedButton.styleFrom(
                                side: BorderSide(color: kT.accent),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            child: Text('Exit',
                                style: TextStyle(
                                    color: kT.accent, fontWeight: FontWeight.bold)))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: ElevatedButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: link));
                              _openUrl(link);
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: kT.accent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            child: Text('Update',
                                style: TextStyle(
                                    color: kT.dark, fontWeight: FontWeight.bold)))),
                  ]),
                ]),
              ),
            ));
  }

  void _openUrl(String url) {
    Clipboard.setData(ClipboardData(text: url));
    const channel = MethodChannel('salaam/launch');
    channel.invokeMethod('openUrl', {'url': url}).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
          backgroundColor: kT.bg,
          body: Center(
              child: CircularProgressIndicator(color: kT.accent)));
    }

    if (_banMessage.isNotEmpty) {
      return Scaffold(
          backgroundColor: kT.bg,
          body: Center(
              child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.block, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        Text('Account Banned',
                            style: TextStyle(
                                color: kT.textDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text(_banMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: kT.textDark.withOpacity(0.7), fontSize: 16)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                            onPressed: () {
                              _openUrl('https://t.me/salaamg143');
                            },
                            icon: const Icon(Icons.send),
                            label: const Text('Contact Admin'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: kT.accent)),
                      ]))));
    }

    if (!_isActive) {
      _startAutoCheck();
      return Scaffold(
          backgroundColor: kT.bg,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: kT.accent.withOpacity(0.1),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: kT.accent.withOpacity(0.15),
                                    blurRadius: 30,
                                    spreadRadius: 5)
                              ]),
                          child: Icon(Icons.key_rounded,
                              color: kT.accent, size: 52)),
                      const SizedBox(height: 28),
                      Text('Activation Required',
                          style: TextStyle(
                              color: kT.textDark,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text('Share this key with admin to activate your app',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: kT.textDark.withOpacity(0.6),
                              fontSize: 14,
                              height: 1.4)),
                      const SizedBox(height: 28),
                      Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                              color: kT.dark,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: kT.accent.withOpacity(0.5), width: 2),
                              boxShadow: [
                                BoxShadow(
                                    color: kT.dark.withOpacity(0.2),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4))
                              ]),
                          child: Column(children: [
                            Text('YOUR KEY',
                                style: TextStyle(
                                    color: kT.textLight.withOpacity(0.5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2)),
                            const SizedBox(height: 8),
                            SelectableText(_deviceKey,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: kT.accent,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2)),
                          ])),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: _deviceKey));
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                      content:
                                          const Text('Key Copied!'),
                                      backgroundColor: kT.dark,
                                      behavior:
                                          SnackBarBehavior.floating));
                            },
                            icon: const Icon(Icons.copy, size: 18),
                            label: const Text('Copy Key'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: kT.accent,
                                foregroundColor: kT.dark,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12)))),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                            onPressed: () {
                              _openUrl('https://t.me/salaamg143');
                            },
                            icon: Icon(Icons.send,
                                size: 18, color: kT.accent),
                            label: Text('Contact Admin',
                                style: TextStyle(color: kT.accent)),
                            style: OutlinedButton.styleFrom(
                                side: BorderSide(color: kT.accent),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12)))),
                      ),
                      const SizedBox(height: 20),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    color: kT.accent.withOpacity(0.5),
                                    strokeWidth: 2)),
                            const SizedBox(width: 8),
                            Text('Auto-checking activation...',
                                style: TextStyle(
                                    color: kT.textDark.withOpacity(0.4),
                                    fontSize: 12)),
                          ]),
                      const SizedBox(height: 8),
                      TextButton(
                          onPressed: () {
                            setState(() {
                              _loading = true;
                            });
                            _initKey();
                          },
                          child: Text('Refresh Now',
                              style: TextStyle(
                                  color: kT.accent,
                                  fontWeight: FontWeight.w600))),
                    ]),
              ),
            ),
          ));
    }

    return MainScreen(deviceKey: _deviceKey);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MAIN SCREEN with Bottom Navigation
// ═══════════════════════════════════════════════════════════════════════════
class MainScreen extends StatefulWidget {
  final String deviceKey;
  const MainScreen({super.key, required this.deviceKey});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: themeNotifier,
        builder: (_, __, ___) => Scaffold(
          backgroundColor: kT.bg,
          body: IndexedStack(
            index: _currentTab,
            children: [
              HomeScreen(deviceKey: widget.deviceKey),
              UpdatesScreen(deviceKey: widget.deviceKey),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: kT.dark,
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 8, offset: const Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(children: [
                  _navItem(0, Icons.edit_note_rounded, 'Editor'),
                  _navItem(1, Icons.update_rounded, 'Updates'),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _navItem(int idx, IconData icon, String label) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _currentTab = idx),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: _currentTab == idx
                  ? kT.accent.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon,
                  color: _currentTab == idx ? kT.accent : kT.textLight.withOpacity(0.5),
                  size: 24),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      color: _currentTab == idx
                          ? kT.accent
                          : kT.textLight.withOpacity(0.5),
                      fontSize: 11,
                      fontWeight: _currentTab == idx
                          ? FontWeight.bold
                          : FontWeight.normal)),
            ]),
          ),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// HOME SCREEN
// ═══════════════════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  final String deviceKey;
  const HomeScreen({super.key, required this.deviceKey});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  String _name = 'Salaam';
  late AnimationController _pulse;
  late Animation<double> _scl;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Good Morning\nNashta Kr Liya?';
    if (h >= 12 && h < 16) return 'Good Afternoon\nKhana Khaya?';
    if (h >= 16 && h < 20) return 'Good Evening';
    return 'Good Night\nSoja Jao!';
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _scl = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    _loadName();
  }

  Future<void> _loadName() async {
    final data = await FirebaseHelper.get('users/${widget.deviceKey}');
    if (data != null && data['name'] != null) {
      setState(() => _name = data['name'].toString());
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _changeName() {
    final c = TextEditingController(text: _name);
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              backgroundColor: kT.dark,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text('Change Name',
                  style: TextStyle(
                      color: kT.accent, fontWeight: FontWeight.bold)),
              content: TextField(
                  controller: c,
                  style: TextStyle(color: kT.textLight),
                  decoration: InputDecoration(
                    hintText: 'Enter your name',
                    hintStyle:
                        TextStyle(color: kT.textLight.withOpacity(0.4)),
                    enabledBorder: UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: kT.accent.withOpacity(0.5))),
                    focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: kT.accent)),
                  )),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel',
                        style: TextStyle(
                            color: kT.textLight.withOpacity(0.5)))),
                TextButton(
                    onPressed: () {
                      final n = c.text.trim();
                      if (n.isNotEmpty) {
                        setState(() => _name = n);
                        FirebaseHelper.put(
                            'users/${widget.deviceKey}/name', n);
                      }
                      Navigator.pop(context);
                    },
                    child: Text('Save',
                        style: TextStyle(
                            color: kT.accent,
                            fontWeight: FontWeight.bold))),
              ],
            ));
  }

  void _openUrl(String url) {
    Clipboard.setData(ClipboardData(text: url));
    const ch = MethodChannel('salaam/launch');
    ch.invokeMethod('openUrl', {'url': url}).catchError((_) async {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Link copied: $url'),
          backgroundColor: kT.dark,
          behavior: SnackBarBehavior.floating));
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: themeNotifier,
        builder: (_, __, ___) => Scaffold(
          backgroundColor: kT.bg,
          drawer: _drawer(),
          body: Builder(
              builder: (ctx) => SafeArea(
                      child: Column(children: [
                    // Top bar
                    Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Row(children: [
                          GestureDetector(
                            onTap: () => Scaffold.of(ctx).openDrawer(),
                            child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: kT.dark,
                                    boxShadow: [
                                      BoxShadow(
                                          color: kT.dark.withOpacity(0.25),
                                          blurRadius: 10)
                                    ]),
                                child: Icon(Icons.menu_rounded,
                                    color: kT.accent, size: 22)),
                          ),
                          const SizedBox(width: 12),
                          Text('Salaam S2',
                              style: TextStyle(
                                  color: kT.textDark,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          const Spacer(),
                          GestureDetector(
                            onTap: _changeName,
                            child: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                    color: kT.dark.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.person_outline,
                                    color: kT.textDark, size: 22)),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _showThemeSheet(context),
                            child: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                    color: kT.dark.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.palette_outlined,
                                    color: kT.textDark, size: 22)),
                          ),
                        ])),
                    // Center content
                    Expanded(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          Text('Hello, $_name',
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: kT.textDark,
                                  letterSpacing: 0.5)),
                          const SizedBox(height: 6),
                          Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 30),
                              child: Text(_greeting,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: kT.textDark.withOpacity(0.55),
                                      height: 1.5))),
                          const SizedBox(height: 38),
                          GestureDetector(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => EditorScreen(
                                        deviceKey: widget.deviceKey))),
                            child: ScaleTransition(
                                scale: _scl,
                                child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                          width: 240,
                                          height: 240,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: kT.textDark
                                                      .withOpacity(0.10),
                                                  width: 1.5),
                                              gradient: RadialGradient(
                                                  colors: [
                                                    kT.primary
                                                        .withOpacity(0.45),
                                                    kT.bg
                                                  ]))),
                                      Container(
                                          width: 180,
                                          height: 180,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: kT.textDark
                                                      .withOpacity(0.18),
                                                  width: 1.5),
                                              gradient: RadialGradient(
                                                  colors: [
                                                    kT.primary
                                                        .withOpacity(0.75),
                                                    kT.bg
                                                  ]))),
                                      Container(
                                          width: 130,
                                          height: 130,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: kT.dark,
                                              boxShadow: [
                                                BoxShadow(
                                                    color: kT.dark
                                                        .withOpacity(0.4),
                                                    blurRadius: 25,
                                                    spreadRadius: 3)
                                              ]),
                                          child: Icon(Icons.edit_note_rounded,
                                              color: kT.accent, size: 52)),
                                    ])),
                          ),
                          const SizedBox(height: 16),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                  color: kT.textDark.withOpacity(0.07),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text('Tap to Open Editor',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: kT.textDark,
                                      fontWeight: FontWeight.w500))),
                        ])),
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text('Made By Salaam',
                            style: TextStyle(
                                fontSize: 13,
                                color: kT.textDark.withOpacity(0.5),
                                fontWeight: FontWeight.bold))),
                  ]))),
        ),
      );

  void _showThemeSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      backgroundColor: kT.dark,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2))),
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text('Select Theme',
                    style: TextStyle(
                        color: kT.textLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 16))),
            SizedBox(
                height: 350,
                child: ListView.builder(
                    itemCount: kThemes.length,
                    itemBuilder: (_, i) => ListTile(
                          leading: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: kThemes[i].accent,
                                  border: Border.all(
                                      color: Colors.white24, width: 1.5))),
                          title: Text(kThemes[i].name,
                              style: TextStyle(
                                  color: themeNotifier.value == i
                                      ? kT.accent
                                      : kT.textLight,
                                  fontWeight: themeNotifier.value == i
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                          trailing: themeNotifier.value == i
                              ? Icon(Icons.check_rounded,
                                  color: kT.accent, size: 18)
                              : null,
                          onTap: () {
                            themeNotifier.value = i;
                            Navigator.pop(context);
                          },
                        ))),
            const SizedBox(height: 8),
          ])));

  Widget _drawer() => Drawer(
        backgroundColor: kT.dark,
        child: SafeArea(
            child: Column(children: [
          Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Row(children: [
                Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: kT.accent),
                    child: Icon(Icons.person, color: kT.dark, size: 32)),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(_name,
                          style: TextStyle(
                              color: kT.textLight,
                              fontSize: 17,
                              fontWeight: FontWeight.bold)),
                      Text('Salaam S2',
                          style:
                              TextStyle(color: kT.accent, fontSize: 12)),
                    ])),
              ])),
          Divider(color: kT.textLight.withOpacity(0.12), height: 1),
          const SizedBox(height: 8),
          _dLink(Icons.play_circle_fill_rounded, 'YouTube', Colors.red,
              'https://youtube.com/@salaambreathbeats'),
          _dLink(Icons.push_pin_rounded, 'Pinterest',
              Colors.pink.shade300, 'https://pin.it/5WMJmYoLn'),
          _dLink(Icons.camera_alt_rounded, 'Instagram', Colors.purple,
              'https://www.instagram.com/salaam_s143'),
          _dLink(Icons.send_rounded, 'Telegram', Colors.blue,
              'https://t.me/salaamg143'),
          Divider(color: kT.textLight.withOpacity(0.12), height: 20),
          ListTile(
            leading: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    color: kT.accent.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(9)),
                child:
                    Icon(Icons.edit_rounded, color: kT.accent, size: 18)),
            title: Text('Change Name',
                style: TextStyle(color: kT.textLight, fontSize: 14)),
            onTap: () {
              Navigator.pop(context);
              _changeName();
            },
          ),
          ListTile(
            leading: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(9)),
                child: Icon(Icons.palette_rounded,
                    color: Colors.orange, size: 18)),
            title: Text('Change Theme',
                style: TextStyle(color: kT.textLight, fontSize: 14)),
            onTap: () {
              Navigator.pop(context);
              _showThemeSheet(context);
            },
          ),
          const Spacer(),
          Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Key: ${widget.deviceKey}',
                  style: TextStyle(
                      color: kT.textLight.withOpacity(0.3),
                      fontSize: 10))),
          Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text('v3.0 • Made by Salaam',
                  style: TextStyle(
                      color: kT.textLight.withOpacity(0.3),
                      fontSize: 11))),
        ])),
      );

  Widget _dLink(IconData icon, String title, Color color, String url) =>
      ListTile(
        leading: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
                color: color.withOpacity(0.18),
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: color, size: 18)),
        title:
            Text(title, style: TextStyle(color: kT.textLight, fontSize: 14)),
        trailing: Icon(Icons.open_in_new,
            color: kT.textLight.withOpacity(0.3), size: 14),
        onTap: () {
          Navigator.pop(context);
          _openUrl(url);
        },
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// UPDATES SCREEN (Tab 2)
// ═══════════════════════════════════════════════════════════════════════════
class UpdatesScreen extends StatefulWidget {
  final String deviceKey;
  const UpdatesScreen({super.key, required this.deviceKey});
  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _filteredPosts = [];
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  List<String> _savedTexts = [];

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _searchCtrl.addListener(_filterPosts);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() => _loading = true);
    final data = await FirebaseHelper.getAny('posts');
    if (data != null) {
      final list = <Map<String, dynamic>>[];
      data.forEach((key, value) {
        if (value is Map) {
          list.add({
            'id': key,
            ...value.cast<String, dynamic>(),
          });
        }
      });
      list.sort((a, b) =>
          (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
      setState(() {
        _posts = list;
        _filteredPosts = list;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  void _filterPosts() {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredPosts = _posts);
      return;
    }
    setState(() {
      _filteredPosts = _posts.where((post) {
        final text = (post['text'] ?? '').toString().toLowerCase();
        final keywords = (post['keywords'] ?? '').toString().toLowerCase();
        // Parse keywords: split by # and check each word
        final keywordList = keywords
            .split('#')
            .map((k) => k.trim())
            .where((k) => k.isNotEmpty)
            .toList();
        // Check if query matches text or any keyword word
        if (text.contains(query)) return true;
        for (final kw in keywordList) {
          final words = kw.split(' ').where((w) => w.isNotEmpty);
          for (final word in words) {
            if (word.contains(query) || query.contains(word)) return true;
          }
        }
        return false;
      }).toList();
    });
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _logCopy(text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Copied!'),
        backgroundColor: kT.dark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1)));
  }

  void _saveText(String text) {
    _savedTexts.insert(0, text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Saved to Editor!'),
        backgroundColor: kT.dark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1)));
  }

  Future<void> _logCopy(String text) async {
    await FirebaseHelper.post('analytics/copies', {
      'userKey': widget.deviceKey,
      'text': text.length > 50 ? '${text.substring(0, 50)}...' : text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: themeNotifier,
        builder: (_, __, ___) => Scaffold(
          backgroundColor: kT.bg,
          body: SafeArea(
              child: Column(children: [
            // Header
            Container(
                color: kT.dark,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Icon(Icons.update_rounded, color: kT.accent, size: 24),
                  const SizedBox(width: 10),
                  Text('Updates',
                      style: TextStyle(
                          color: kT.accent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                      onPressed: _loadPosts,
                      icon: Icon(Icons.refresh_rounded,
                          color: kT.accent, size: 22)),
                ])),
            // Search
            Container(
                color: kT.dark.withOpacity(0.05),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: TextField(
                    controller: _searchCtrl,
                    style: TextStyle(color: kT.textDark, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search updates...',
                      hintStyle:
                          TextStyle(color: kT.textDark.withOpacity(0.4)),
                      prefixIcon: Icon(Icons.search,
                          color: kT.textDark.withOpacity(0.4), size: 20),
                      filled: true,
                      fillColor: kT.cardBg,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ))),
            // Posts list
            Expanded(
                child: _loading
                    ? Center(
                        child:
                            CircularProgressIndicator(color: kT.accent))
                    : _filteredPosts.isEmpty
                        ? Center(
                            child: Text('No updates yet',
                                style: TextStyle(
                                    color: kT.textDark.withOpacity(0.4),
                                    fontSize: 16)))
                        : RefreshIndicator(
                            onRefresh: _loadPosts,
                            color: kT.accent,
                            child: ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: _filteredPosts.length,
                                itemBuilder: (_, i) =>
                                    _postCard(_filteredPosts[i])))),
          ])),
        ),
      );

  Widget _postCard(Map<String, dynamic> post) {
    final text = post['text']?.toString() ?? '';
    final date = post['createdAt']?.toString() ?? '';
    final dateStr = date.isNotEmpty
        ? DateTime.tryParse(date)?.toLocal().toString().split(' ').first ?? date
        : 'Unknown';
    final category = post['category']?.toString() ?? '#Random';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kT.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Date header
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Row(children: [
            Icon(Icons.access_time_rounded,
                color: kT.textDark.withOpacity(0.5), size: 14),
            const SizedBox(width: 4),
            Text(dateStr,
                style: TextStyle(
                    color: kT.textDark.withOpacity(0.5), fontSize: 12)),
            const Spacer(),
            Text('Upload By Salaam',
                style: TextStyle(
                    color: kT.textDark.withOpacity(0.5),
                    fontSize: 11,
                    fontStyle: FontStyle.italic)),
          ]),
        ),
        // Category tag
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: kT.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6)),
              child: Text(category,
                  style: TextStyle(
                      color: kT.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold))),
        ),
        // Text content
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Text(text,
              style: TextStyle(
                  color: kT.textDark, fontSize: 15, height: 1.5)),
        ),
        // Action buttons
        Container(
          decoration: BoxDecoration(
              border:
                  Border(top: BorderSide(color: kT.textDark.withOpacity(0.1)))),
          child: Row(children: [
            Expanded(
                child: InkWell(
                    onTap: () => _copyText(text),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.copy_rounded,
                                  color: kT.accent, size: 16),
                              const SizedBox(width: 6),
                              Text('Copy',
                                  style: TextStyle(
                                      color: kT.accent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ])))),
            Container(
                width: 1,
                height: 30,
                color: kT.textDark.withOpacity(0.1)),
            Expanded(
                child: InkWell(
                    onTap: () => _saveText(text),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_rounded,
                                  color: kT.accent, size: 16),
                              const SizedBox(width: 6),
                              Text('Save',
                                  style: TextStyle(
                                      color: kT.accent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ])))),
          ]),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// EDITOR SCREEN
// ═══════════════════════════════════════════════════════════════════════════
class EditorScreen extends StatefulWidget {
  final String deviceKey;
  const EditorScreen({super.key, required this.deviceKey});
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> with WidgetsBindingObserver {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final _findC = TextEditingController();
  final _repC = TextEditingController();
  final _savedSearchCtrl = TextEditingController();

  int _fontSize = 17;
  String _tab = 'ALPHA';
  String _alpha = 'A';
  bool _showFind = false;
  bool _sysKb = false; // Start with custom keyboard, NOT system keyboard
  int _alignIdx = 0;
  List<String> _hist = [''];
  int _histIdx = 0;
  List<String> _recent = [];
  List<String> _saved = [];
  String _savedSearchQuery = '';

  final _sizes = [13, 14, 15, 16, 17, 18, 19, 20, 22, 24, 26, 28, 32];
  final _aligns = [TextAlign.left, TextAlign.center, TextAlign.right];
  final _aIcons = [
    Icons.format_align_left,
    Icons.format_align_center,
    Icons.format_align_right
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
    _savedSearchCtrl.addListener(() {
      setState(() => _savedSearchQuery = _savedSearchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _autoSave();
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    _focus.dispose();
    _findC.dispose();
    _repC.dispose();
    _savedSearchCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _autoSave();
    }
  }

  void _autoSave() {
    final text = _ctrl.text.trim();
    if (text.isNotEmpty) {
      if (!_saved.contains(text)) {
        _saved.insert(0, text);
      }
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────
  void _insert(String t) {
    final sel = _ctrl.selection;
    final cur = _ctrl.text;
    final s = (sel.isValid && sel.start >= 0) ? sel.start : cur.length;
    final e = (sel.isValid && sel.end >= 0) ? sel.end : s;
    final next = cur.replaceRange(s, e, t);
    _ctrl.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: s + t.length));
    _addHist(next);
    if (t.length <= 6) {
      _recent.remove(t);
      _recent.insert(0, t);
      if (_recent.length > 60) _recent.removeLast();
    }
    setState(() {});
  }

  void _addHist(String t) {
    if (_histIdx < _hist.length - 1) {
      _hist.removeRange(_histIdx + 1, _hist.length);
    }
    _hist.add(t);
    _histIdx = _hist.length - 1;
  }

  void _undo() {
    if (_histIdx > 0) {
      _histIdx--;
      _setTxt(_hist[_histIdx]);
    }
  }

  void _redo() {
    if (_histIdx < _hist.length - 1) {
      _histIdx++;
      _setTxt(_hist[_histIdx]);
    }
  }

  void _setTxt(String t) {
    _ctrl.value = TextEditingValue(
        text: t, selection: TextSelection.collapsed(offset: t.length));
    setState(() {});
  }

  void _bs() {
    final t = _ctrl.text;
    final sel = _ctrl.selection;
    final p =
        (sel.isValid && sel.baseOffset > 0) ? sel.baseOffset : t.length;
    if (p <= 0) return;
    final newText = t.substring(0, p - 1) + t.substring(p);
    _ctrl.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: p - 1));
  }

  void _mv(int d) {
    final p = (_ctrl.selection.baseOffset + d).clamp(0, _ctrl.text.length);
    _ctrl.selection = TextSelection.collapsed(offset: p);
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _ctrl.text));
    _toast('Copied!');
    // Log copy analytics
    FirebaseHelper.post('analytics/copies', {
      'userKey': widget.deviceKey,
      'text': _ctrl.text.length > 50
          ? '${_ctrl.text.substring(0, 50)}...'
          : _ctrl.text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _cut() {
    Clipboard.setData(ClipboardData(text: _ctrl.text));
    _ctrl.clear();
    _toast('Cut!');
  }

  void _clear() {
    _addHist(_ctrl.text);
    _ctrl.clear();
    _toast('Cleared!');
  }

  void _save() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) {
      _toast('Nothing to save');
      return;
    }
    setState(() => _saved.insert(0, t));
    _toast('Saved!');
  }

  void _paste() async {
    final d = await Clipboard.getData('text/plain');
    if (d?.text != null) _insert(d!.text!);
  }

  void _applyStyle(String tpl) {
    final cur = _ctrl.text.trim();
    if (cur.isEmpty) {
      _toast('Enter text in box first!');
      return;
    }
    final result = tpl.replaceAllMapped(RegExp(r'[Nn]ame'), (_) => cur);
    _setTxt(result);
    _addHist(result);
    _toast('Style applied!');
  }

  void _find(bool all) {
    final f = _findC.text;
    if (f.isEmpty) return;
    final r = _repC.text;
    final n = all
        ? _ctrl.text.replaceAll(f, r)
        : _ctrl.text.replaceFirst(f, r);
    _setTxt(n);
    _addHist(n);
    _toast(all ? 'All replaced!' : 'Replaced!');
  }

  void _cycleSize() => setState(
      () => _fontSize = _sizes[(_sizes.indexOf(_fontSize) + 1) % _sizes.length]);
  void _cycleAlign() => setState(() => _alignIdx = (_alignIdx + 1) % 3);

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(m),
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
      backgroundColor: kT.dark));

  void _showTheme() => showModalBottomSheet(
      context: context,
      backgroundColor: kT.dark,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            _bsHandle(),
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text('Select Theme',
                    style: TextStyle(
                        color: kT.textLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 16))),
            SizedBox(
                height: 350,
                child: ListView.builder(
                    itemCount: kThemes.length,
                    itemBuilder: (_, i) => ListTile(
                          leading: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: kThemes[i].accent,
                                  border: Border.all(
                                      color: Colors.white24, width: 1.5))),
                          title: Text(kThemes[i].name,
                              style: TextStyle(
                                  color: themeNotifier.value == i
                                      ? kT.accent
                                      : kT.textLight,
                                  fontWeight: themeNotifier.value == i
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                          trailing: themeNotifier.value == i
                              ? Icon(Icons.check_rounded,
                                  color: kT.accent, size: 18)
                              : null,
                          onTap: () {
                            themeNotifier.value = i;
                            Navigator.pop(context);
                          },
                        ))),
            const SizedBox(height: 8),
          ])));

  void _showInfo() => showDialog(
      context: context,
      builder: (_) => AlertDialog(
            backgroundColor: kT.dark,
            title: Text('Text Info', style: TextStyle(color: kT.accent)),
            content: Text(
                'Characters: ${_ctrl.text.length}\n'
                'Words: ${_ctrl.text.trim().isEmpty ? 0 : _ctrl.text.trim().split(RegExp(r"\s+")).length}\n'
                'Lines: ${_ctrl.text.split("\n").length}',
                style: TextStyle(
                    color: kT.textLight.withOpacity(0.8), height: 1.6)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK', style: TextStyle(color: kT.accent)))
            ],
          ));

  void _showDots() => showModalBottomSheet(
      context: context,
      backgroundColor: kT.dark,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            _bsHandle(),
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Text('Options',
                    style: TextStyle(
                        color: kT.textLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 16))),
            _mTile(Icons.save_rounded, 'Save', Colors.green, () {
              Navigator.pop(context);
              _save();
            }),
            _mTile(Icons.delete_sweep_rounded, 'Clear All', Colors.red, () {
              Navigator.pop(context);
              _clear();
            }),
            _mTile(Icons.info_outline_rounded, 'About', Colors.blue, () {
              Navigator.pop(context);
              _showAbout();
            }),
            _mTile(Icons.palette_rounded, 'Theme', Colors.purple, () {
              Navigator.pop(context);
              _showTheme();
            }),
            const SizedBox(height: 10),
          ])));

  void _showAbout() => showDialog(
      context: context,
      builder: (_) => AlertDialog(
            backgroundColor: kT.dark,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18)),
            title: Text('Salaam S2',
                style: TextStyle(
                    color: kT.accent, fontWeight: FontWeight.bold)),
            content: Text(
                'Stylish Text & Bio Editor\n\n'
                'Tap symbols to insert\n'
                'Long press Recent/Saved to delete\n'
                'STYLES: text in box replaces "Name"\n'
                '3 dots: Save / Clear / Theme\n\n'
                'Made by Salaam',
                style: TextStyle(
                    color: kT.textLight.withOpacity(0.8), height: 1.6)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK', style: TextStyle(color: kT.accent)))
            ],
          ));

  void _showAllCats() => showModalBottomSheet(
      context: context,
      backgroundColor: kT.dark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          maxChildSize: 0.85,
          minChildSize: 0.3,
          builder: (_, sc) => Column(children: [
                _bsHandle(),
                Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Text('All Categories',
                        style: TextStyle(
                            color: kT.textLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 16))),
                Expanded(
                    child: ListView.builder(
                        controller: sc,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: kAllCatsTabs.length,
                        itemBuilder: (_, i) {
                          final t = kAllCatsTabs[i];
                          final active = _tab == t['key'];
                          final preview =
                              catData[t['key']]?.take(3).join(' ') ?? '';
                          return ListTile(
                            leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                    color: active
                                        ? kT.accent.withOpacity(0.15)
                                        : kT.textLight.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: active
                                            ? kT.accent
                                            : Colors.transparent)),
                                alignment: Alignment.center,
                                child: Text(
                                    catData[t['key']]?.firstOrNull ?? '?',
                                    style: const TextStyle(fontSize: 18))),
                            title: Text(t['label']!,
                                style: TextStyle(
                                    color:
                                        active ? kT.accent : kT.textLight,
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.normal)),
                            subtitle: Text(preview,
                                style: TextStyle(
                                    color: kT.textLight.withOpacity(0.4),
                                    fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            trailing: active
                                ? Icon(Icons.check_rounded,
                                    color: kT.accent, size: 18)
                                : null,
                            onTap: () {
                              setState(() => _tab = t['key']!);
                              Navigator.pop(context);
                            },
                          );
                        })),
              ])));

  Widget _bsHandle() => Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          color: Colors.white24, borderRadius: BorderRadius.circular(2)));

  Widget _mTile(
          IconData icon, String label, Color color, VoidCallback fn) =>
      ListTile(
        leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                color: color.withOpacity(0.13),
                borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 20)),
        title: Text(label,
            style: TextStyle(
                color: kT.textLight,
                fontSize: 15,
                fontWeight: FontWeight.w500)),
        onTap: fn,
      );

  // ── Symbol Search ─────────────────────────────────────────────────────
  List<Map<String, String>> _searchSymbols(String query) {
    final results = <Map<String, String>>[];
    final q = query.toLowerCase();

    // Search in all categories
    for (final tab in [...kVisibleTabs, ...kAllCatsTabs]) {
      final key = tab['key']!;
      final label = tab['label']!;
      final items = key == 'ALPHA' ? <String>[] : (catData[key] ?? []);
      for (final item in items) {
        if (item.toLowerCase().contains(q) || label.toLowerCase().contains(q)) {
          results.add({'symbol': item, 'category': label, 'catKey': key});
        }
      }
    }

    // Search in alphabet data
    alphaData.forEach((letter, variants) {
      if (letter.toLowerCase().contains(q)) {
        for (final v in variants.take(5)) {
          results.add({'symbol': v, 'category': 'ALPHABET ($letter)', 'catKey': 'ALPHA'});
        }
      }
    });

    return results.take(50).toList();
  }

  // ── Items ──────────────────────────────────────────────────────────────
  List<String> get _items {
    if (_tab == 'ALPHA') return alphaData[_alpha] ?? [];
    if (_tab == 'RECENT') return _recent;
    if (_tab == 'SAVED') return _saved;
    return catData[_tab] ?? [];
  }

  bool get _isTpl => kTemplateTabs.contains(_tab);
  bool get _isBlank => _tab == 'cat_6';

  // ── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: themeNotifier,
        builder: (_, __, ___) => PopScope(
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) _autoSave();
          },
          child: Scaffold(
            backgroundColor: kT.bg,
            resizeToAvoidBottomInset: _sysKb,
            body: SafeArea(
                child: Column(children: [
              _topBar(),
              _editorBox(),
              _toolbar(),
              if (_showFind) _findBar(),
              _tabBar(),
              if (_tab == 'SAVED') _savedSearchBar(),
              Expanded(child: _keyboard()),
            ])),
          ),
        ),
      );

  // ── Top bar ────────────────────────────────────────────────────────────
  Widget _topBar() => Container(
        color: kT.dark,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(children: [
          IconButton(
              onPressed: () {
                _autoSave();
                Navigator.pop(context);
              },
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: kT.accent, size: 18),
              visualDensity: VisualDensity.compact),
          Text('Salaam S2',
              style: TextStyle(
                  color: kT.accent,
                  fontSize: 19,
                  fontWeight: FontWeight.bold)),
          const Spacer(),
          GestureDetector(
              onTap: _cycleSize,
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text('$_fontSize',
                      style: TextStyle(
                          color: kT.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)))),
          IconButton(
              onPressed: _showDots,
              icon: Icon(Icons.more_vert, color: kT.accent),
              visualDensity: VisualDensity.compact),
        ]),
      );

  // ── Editor box ─────────────────────────────────────────────────────────
  Widget _editorBox() => Container(
        height: 175,
        margin: const EdgeInsets.fromLTRB(8, 7, 8, 3),
        decoration: BoxDecoration(
            color: kT.cardBg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ]),
        child: Stack(children: [
          TextField(
            controller: _ctrl,
            focusNode: _focus,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            textAlign: _aligns[_alignIdx],
            style: TextStyle(
                fontSize: _fontSize.toDouble(),
                color: kT.textDark,
                height: 1.5),
            decoration: InputDecoration(
                contentPadding: const EdgeInsets.fromLTRB(12, 12, 48, 12),
                border: InputBorder.none,
                hintText: 'Enter your text here...',
                hintStyle:
                    TextStyle(color: kT.textDark.withOpacity(0.3))),
            showCursor: true,
            keyboardType:
                _sysKb ? TextInputType.multiline : TextInputType.none,
            onTap: () {
              if (_sysKb) _focus.requestFocus();
            },
          ),
          Positioned(
              right: 6,
              bottom: 6,
              child: GestureDetector(
                  onTap: _copy,
                  child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          color: kT.accent.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(7)),
                      child:
                          Icon(Icons.copy, size: 16, color: kT.dark)))),
        ]),
      );

  // ── Toolbar ────────────────────────────────────────────────────────────
  Widget _toolbar() => Container(
        color: kT.toolbar,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        child: Column(children: [
          // Row 1
          Row(children: [
            _tb(Icons.undo, _undo),
            _tb(Icons.redo, _redo),
            _tb(Icons.content_paste, _paste),
            _tb(_sysKb ? Icons.keyboard_hide : Icons.keyboard, () {
              setState(() {
                _sysKb = !_sysKb;
                if (_sysKb) {
                  _focus.requestFocus();
                } else {
                  FocusScope.of(context).unfocus();
                }
              });
            }),
            _tb(Icons.keyboard_double_arrow_left,
                () => _ctrl.selection = TextSelection.collapsed(offset: 0)),
            _tb(Icons.keyboard_arrow_up, () => _mv(-20)),
            _tb(
                Icons.keyboard_double_arrow_right,
                () => _ctrl.selection =
                    TextSelection.collapsed(offset: _ctrl.text.length)),
            _tb(Icons.search,
                () => setState(() => _showFind = !_showFind)),
            _tb(Icons.info_outline, _showInfo),
            _tb(Icons.more_horiz, _showDots),
          ]),
          const SizedBox(height: 2),
          // Row 2
          Row(children: [
            _tb(_aIcons[_alignIdx], _cycleAlign),
            _tb(Icons.content_cut, _cut),
            _tb(Icons.arrow_back, () => _mv(-1)),
            _tb(Icons.keyboard_arrow_down, () => _mv(20)),
            _tb(Icons.arrow_forward, () => _mv(1)),
            _tb(Icons.keyboard_return, () => _insert('\n')),
            _tb(Icons.backspace, _bs),
            _tb(Icons.copy, _copy),
            Expanded(
                flex: 2,
                child: GestureDetector(
                    onTap: () => _insert(' '),
                    child: Container(
                        height: 36,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                            color: kT.cardBg,
                            borderRadius: BorderRadius.circular(6)),
                        alignment: Alignment.center,
                        child: Text('SPACE',
                            style: TextStyle(
                                fontSize: 11,
                                color: kT.textDark,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1))))),
          ]),
        ]),
      );

  Widget _tb(IconData icon, VoidCallback fn) => Expanded(
      child: GestureDetector(
          onTap: fn,
          child: Container(
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                  color: kT.cardBg.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(6)),
              child: Icon(icon, size: 18, color: kT.textDark))));

  // ── Find bar ───────────────────────────────────────────────────────────
  Widget _findBar() => Container(
        color: kT.cardBg,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(children: [
          Expanded(
              child: TextField(
                  controller: _findC,
                  style: TextStyle(color: kT.textDark),
                  decoration: InputDecoration(
                      hintText: 'Find...',
                      hintStyle:
                          TextStyle(color: kT.textDark.withOpacity(0.4)),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(6),
                      border: const OutlineInputBorder()))),
          const SizedBox(width: 4),
          Expanded(
              child: TextField(
                  controller: _repC,
                  style: TextStyle(color: kT.textDark),
                  decoration: InputDecoration(
                      hintText: 'Replace...',
                      hintStyle:
                          TextStyle(color: kT.textDark.withOpacity(0.4)),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(6),
                      border: const OutlineInputBorder()))),
          const SizedBox(width: 4),
          _fBtn('1', () => _find(false)),
          const SizedBox(width: 3),
          _fBtn('All', () => _find(true)),
        ]),
      );

  Widget _fBtn(String l, VoidCallback fn) => GestureDetector(
      onTap: fn,
      child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
              color: kT.dark, borderRadius: BorderRadius.circular(6)),
          child: Text(l,
              style: TextStyle(
                  color: kT.accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13))));

  // ── Tab bar ────────────────────────────────────────────────────────────
  Widget _tabBar() => Container(
        color: kT.dark,
        height: 35,
        child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
            children: [
              ...kVisibleTabs.map((t) => _chip(t['key']!, t['label']!)),
              _chip('__ALL__', 'ALL'),
              _chip('RECENT', 'RECENT'),
              _chip('SAVED', 'SAVED'),
            ]),
      );

  Widget _chip(String key, String label) {
    final active = _tab == key;
    return GestureDetector(
      onTap: () {
        if (key == '__ALL__') {
          _showAllCats();
          return;
        }
        setState(() => _tab = key);
      },
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
              color: active ? kT.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                  color: active ? kT.accent : Colors.white24,
                  width: 0.5)),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  color: active ? kT.dark : Colors.white70,
                  fontSize: 10,
                  fontWeight:
                      active ? FontWeight.bold : FontWeight.normal))),
    );
  }

  // ── Saved search bar ──────────────────────────────────────────────────
  Widget _savedSearchBar() => Container(
        color: kT.toolbar.withOpacity(0.5),
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: TextField(
            controller: _savedSearchCtrl,
            style: TextStyle(color: kT.textDark, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search symbols & categories...',
              hintStyle: TextStyle(
                  color: kT.textDark.withOpacity(0.4), fontSize: 13),
              prefixIcon: Icon(Icons.search,
                  color: kT.textDark.withOpacity(0.4), size: 18),
              filled: true,
              fillColor: kT.cardBg,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
            )),
      );

  // ── Keyboard ───────────────────────────────────────────────────────────
  Widget _keyboard() => Container(
        color: kT.bg,
        child: Column(children: [
          if (_tab == 'ALPHA') _alphaBar(),
          Expanded(child: _content()),
        ]),
      );

  Widget _alphaBar() => Container(
        height: 37,
        color: kT.toolbar,
        child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((l) {
              final active = _alpha == l;
              return GestureDetector(
                  onTap: () => setState(() => _alpha = l),
                  child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                          color: active
                              ? kT.dark
                              : kT.cardBg.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(5)),
                      alignment: Alignment.center,
                      child: Text(l,
                          style: TextStyle(
                              color: active ? kT.accent : kT.textDark,
                              fontSize: 13,
                              fontWeight: FontWeight.bold))));
            }).toList()),
      );

  Widget _content() {
    // If SAVED tab with search query, show search results
    if (_tab == 'SAVED' && _savedSearchQuery.isNotEmpty) {
      final results = _searchSymbols(_savedSearchQuery);
      if (results.isEmpty) {
        return Center(
            child: Text('No results',
                style: TextStyle(color: kT.textDark.withOpacity(0.4))));
      }
      return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: results.length,
          itemBuilder: (_, i) {
            final r = results[i];
            return GestureDetector(
              onTap: () {
                // Navigate to category
                setState(() {
                  _tab = r['catKey']!;
                  _savedSearchCtrl.clear();
                });
              },
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: r['symbol']!));
                _toast('Copied: ${r['symbol']}');
              },
              child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                      color: kT.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 3)
                      ]),
                  child: Row(children: [
                    Text(r['symbol']!,
                        style: TextStyle(
                            fontSize: 20, color: kT.textDark)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(r['category']!,
                            style: TextStyle(
                                fontSize: 12,
                                color: kT.accent,
                                fontWeight: FontWeight.w500))),
                    Icon(Icons.arrow_forward_ios,
                        color: kT.textDark.withOpacity(0.3), size: 14),
                  ])),
            );
          });
    }

    final items = _items;

    // Template / list view
    if (_isTpl) {
      if (items.isEmpty) {
        return Center(
            child: Text('Empty',
                style: TextStyle(color: kT.textDark.withOpacity(0.4))));
      }
      return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final item = items[i];
            return GestureDetector(
              onTap: () {
                if (_tab == 'cat_2') {
                  _applyStyle(item);
                } else {
                  _insert(item);
                }
              },
              onLongPress: _tab == 'SAVED'
                  ? () {
                      setState(() => _saved.removeAt(i));
                      _toast('Deleted!');
                    }
                  : null,
              child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                      color: kT.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 3)
                      ]),
                  child: Row(children: [
                    Expanded(
                        child: Text(item,
                            style: TextStyle(
                                fontSize: 15, color: kT.textDark))),
                    Icon(Icons.add_circle_outline,
                        color: kT.textDark.withOpacity(0.3), size: 17),
                  ])),
            );
          });
    }

    // BLANK tab
    if (_isBlank) {
      return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final raw = items[i];
            final parenStart = raw.lastIndexOf('(');
            final name =
                parenStart > 0 ? raw.substring(0, parenStart).trim() : raw;
            final ch = _extractBlankChar(raw);
            return GestureDetector(
              onTap: () {
                _insert(ch);
                _toast('Inserted!');
              },
              child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                      color: kT.cardBg,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 2)
                      ]),
                  child: Row(children: [
                    Expanded(
                        child: Text(name,
                            style: TextStyle(
                                fontSize: 12,
                                color: kT.textDark,
                                fontWeight: FontWeight.w500))),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                            color: kT.dark,
                            borderRadius: BorderRadius.circular(5)),
                        child: Text('INSERT',
                            style: TextStyle(
                                color: kT.accent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold))),
                  ])),
            );
          });
    }

    // Grid view
    if (items.isEmpty) {
      return Center(
          child: Text('Empty',
              style: TextStyle(color: kT.textDark.withOpacity(0.4))));
    }
    return GridView.builder(
        padding: const EdgeInsets.all(5),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.0,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return GestureDetector(
            onTap: () => _insert(item),
            onLongPress: _tab == 'RECENT'
                ? () {
                    setState(() => _recent.removeAt(i));
                    _toast('Deleted!');
                  }
                : () {
                    Clipboard.setData(ClipboardData(text: item));
                    _toast('Copied!');
                  },
            child: Container(
                decoration: BoxDecoration(
                    color: kT.cardBg,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 2)
                    ]),
                alignment: Alignment.center,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Text(item,
                            style: TextStyle(
                                fontSize: 18, color: kT.textDark),
                            textAlign: TextAlign.center)))),
          );
        });
  }
}
