import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:fayouma/core/helper/function_helper.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:fayouma/features/contact_us/widget/social_link.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ContactUsView extends StatelessWidget {
  const ContactUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return TravelScaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          FunctionHelper.urlService.openCall();
        },
        child: const Icon(IconsaxPlusLinear.call),
      ),
      // appBar: AppBar(
      //   centerTitle: true,
      //   title: const Text("تواصل معنا"),
      // ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SocialLink(
            color: const Color(0xff4285F4),
            image: AppImages.svgs.facebook1,
            onTap: FunctionHelper.urlService.openFacebook,
          ),
          SocialLink(
            color: const Color(0xff00D95F),
            image: AppImages.svgs.whatsApp,
            onTap: FunctionHelper.urlService.openWhatsApp,
          ),
          SocialLink(
            color: const Color(0xffee2a7b),
            gradientColor: const Color(0xff6228d7),
            image: AppImages.svgs.instagram,
            onTap: FunctionHelper.urlService.openInstgram,
          ),
        ],
      ),
    );
  }
}
