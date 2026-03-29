import '../../../../core/network/api_client.dart';
import '../models/room_model.dart';

class RoomsRemoteDataSource {
  final _client = ApiClient.instance;

  Future<List<RoomModel>> getRooms() async {
    final res = await _client.get('/rooms');
    final data = res['data'] as List;
    return data
        .map((j) => RoomModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<RoomModel> getRoomDetail(String id) async {
    final res = await _client.get('/rooms/$id');
    return RoomModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<RoomModel> createRoom(
    String name,
    String? description,
    bool isTrip,
  ) async {
    final body = <String, dynamic>{'name': name, 'isTrip': isTrip};
    if (description != null && description.isNotEmpty) {
      body['description'] = description;
    }
    final res = await _client.post('/rooms', data: body);
    return RoomModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<RoomModel> joinRoom(String code) async {
    final res = await _client.post(
      '/rooms/join',
      data: {'code': code.toUpperCase()},
    );
    return RoomModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> removeMember(String roomId, String userId) async {
    await _client.delete('/rooms/$roomId/members/$userId');
  }
}
