import '../../data/datasources/rooms_remote_datasource.dart';
import '../../data/models/room_model.dart';
import '../../domain/repositories/rooms_repository.dart';

class RoomsRepositoryImpl implements RoomsRepository {
  final _dataSource = RoomsRemoteDataSource();

  @override
  Future<List<RoomModel>> getRooms() => _dataSource.getRooms();

  @override
  Future<RoomModel> getRoomDetail(String id) => _dataSource.getRoomDetail(id);

  @override
  Future<RoomModel> createRoom(
    String name,
    String? description,
    bool isTrip,
  ) => _dataSource.createRoom(name, description, isTrip);

  @override
  Future<RoomModel> joinRoom(String code) => _dataSource.joinRoom(code);

  @override
  Future<void> removeMember(String roomId, String userId) =>
      _dataSource.removeMember(roomId, userId);
}
