import 'package:prop_crm/features/home/data/models/events_model.dart';

import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';
import '../models/home_data_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<HomeDataModel> getHomeData() async {
    return await remoteDataSource.getHomeData();
  }

  @override
  Future<EventsModel> getEventData() async {
    return await remoteDataSource.getEventData();
  }
}
