import 'dart:developer';
import 'dart:io';

import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

class FunctionHelper {
  static LunchURLService urlService = LunchURLService();
}

class LunchURLService {
  // Method to launch a URL
  Future<void> _openLink(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      log("Error while lunching the $url", name: "FunctionHelper");
      throw 'Could not launch $url';
    }
  }

  Future<void> openFacebook() async {
    try {
      _openLink(
          "https://www.facebook.com/people/أمازون-للمدارس-الخاصة-الفيوم-الجديدة/61554333964305/");
    } catch (e) {
      log(e.toString(), error: e, name: "Lunch Facebook Service");
    }
  }

  Future<void> openWhatsApp() async {
    try {
      var contact = "01004678889";
      var countryCode = "+20";
      var androidUrl = "https://wa.me/$countryCode$contact?text=Hi'";
      var iosUrl = "https://wa.me/$countryCode$contact?text=Hi'";
        if(Platform.isIOS){
          await launchUrl(Uri.parse(iosUrl),
              mode: LaunchMode.externalApplication);
        }
        else{
          await launchUrl(Uri.parse(androidUrl));
        }

    } catch (e) {
      log(e.toString(), error: e, name: "Lunch WhatsApp Service");
    }
  }

  Future<void> openInstgram() async {
    try {
      _openLink("https://www.instagram.com/amazonschools2024/?next=%2F");
    } catch (e) {
      log(e.toString(), error: e, name: "Lunch X Service");
    }
  }


  Future<void> openCall() async {
    try {
      launchUrlString("tel://01004678889");
    } catch (e) {
      log(e.toString(), error: e, name: "Lunch X Service");
    }
  }


}

Future<void> launchPhone(String phone) async {
  final Uri url = Uri.parse('tel:$phone');
  if (!await launchUrl(url)) {
    throw Exception('Could not launch $url');
  }
}