
class UsedStrings {
  UsedStrings._();
  static const String API_KEY = "https://digitalbondmena.com/fingerPrint/api";
  static const String DOMAIN = "https://digitalbondmena.com/fingerPrint";


  String removeAllHtmlTags(String htmlText) {
    RegExp exp = RegExp(
        r"<[^>]*>",
        multiLine: true,
        caseSensitive: true
    );

    return htmlText.replaceAll(exp, '');
  }
}
