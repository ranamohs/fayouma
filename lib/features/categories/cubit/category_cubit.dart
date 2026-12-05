import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import '../data/category_model.dart';
import 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryInitial());

  Future<void> fetchCategories() async {
    emit(CategoryLoading());
    try {
      final response = await NetworkHelper.instance.get(endPoint: EndPoints.CATEGORIES);
      final categoriesData = response.data['data'] as List;
      final categories = categoriesData
          .map((json) => CategoryModel.fromJson(json))
          .toList();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(ErrorHandler.handle(e).failure?.message ?? e.toString()));
    }
  }
}
