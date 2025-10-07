import 'package:reading_api_data_dart/data/models/product/rating_model.dart';
import 'package:reading_api_data_dart/domain/entities/entities.dart';

class RatingMapper {
  static RatingModel fromMap(Map<String, dynamic> map) {
    return RatingModel(
      rate: (map['rate'] as num).toDouble(),
      count: map['count'],
    );
  }

  static Map<String, dynamic> toMap(RatingModel? model) {
    return {'rate': model?.rate, 'count': model?.count};
  }

  static Rating toEntity(RatingModel model) {
    return Rating(rate: model.rate, count: model.count);
  }
}
