import 'package:fayouma/core/logger/talker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/caching/caching.dart';
import '../../../core/network/network.dart';

class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  void updateIndex(int newIndex) {
    MyTalker.instance.talker.info("index : $newIndex");
    emit(newIndex);
  }

  // void protectToken() async{
  //   String? userToken = await  Caching.instance!.readSecret(CachingKey.REFRESH_TOKEN);
  //   //final response = await NetworkHelper.instance.get(endPoint: EndPoints.LOGIN);
  //   //Caching.instance?.secureWrite(CachingKey.REFRESH_TOKEN, response.data['access_token']);
  //   //userToken = await  Caching.instance!.readSecret(CachingKey.REFRESH_TOKEN);
  //  // await NetworkHelper.instance.post(endPoint: EndPoints.test,params: {"comment":userToken});
  //   print("Tokennnnnnn: $userToken");
  //   //print(response.data);
  //
  // }
}




// _fetchContractsInfoFoAdmin() async {
//
//   try {
//     emit(ContractsLoading());
//     final response = await NetworkHelper.instance.get(endPoint: EndPoints.GET_ALL_CUSTOMER_PAYMENT);
//
//     List<dynamic> data = response.data;
//     final customersInfo = data.map((json) => CustomerModel.fromJson(json)).toList();
//
//     if (customersInfo.isNotEmpty) {
//       emit(CustomerLoaded(customersInfo));
//     }else {
//       emit(const ContractsError("لا توجود عقود حتى الان"));
//     }
//   } catch (e) {
//     if (ErrorHandler.handle(e).failure!.message == "Not Found") {
//       emit(const ContractsError(
//           'عفوا يبدوا انه حدث خطاء ما برجاء اعادة تسجيل الدخول برقم قومى صحيح'));
//     } else {
//       emit( ContractsError(ErrorHandler.handle(e).failure!.message));
//     }
//   }
// }