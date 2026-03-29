import '../../data/models/room_model.dart';

abstract class RoomsRepository {
  Future<List<RoomModel>> getRooms();
  Future<RoomModel> getRoomDetail(String id);
  Future<RoomModel> createRoom(String name, String? description, bool isTrip);
  Future<RoomModel> joinRoom(String code);
  Future<void> removeMember(String roomId, String userId);
}
