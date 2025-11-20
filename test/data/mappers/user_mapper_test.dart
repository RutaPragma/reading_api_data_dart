import 'package:reading_api_data_dart/data/mappers/user/address_mapper.dart';
import 'package:reading_api_data_dart/data/mappers/user/geolocation_mapper.dart';
import 'package:reading_api_data_dart/data/mappers/user/name_mapper.dart';
import 'package:reading_api_data_dart/data/mappers/user/user_mapper.dart';
import 'package:reading_api_data_dart/data/models/user/address_model.dart';
import 'package:reading_api_data_dart/data/models/user/geolocation_model.dart';
import 'package:reading_api_data_dart/data/models/user/name_model.dart';
import 'package:reading_api_data_dart/data/models/user/user_model.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/address.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/geolocation.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/name.dart';
import 'package:reading_api_data_dart/domain/entities/user_entities/user.dart';
import 'package:test/test.dart';

UserModel _buildUserModel() {
  return UserModel(
    address: AddressModel(
      geolocation: GeolocationModel(lat: '1.0', long: '2.0'),
      city: 'City',
      street: 'Street',
      number: 10,
      zipcode: '12345',
    ),
    id: 1,
    email: 'user@test.com',
    username: 'user',
    password: 'secret',
    name: NameModel(firstname: 'John', lastname: 'Doe'),
    phone: '+123456789',
  );
}

Map<String, dynamic> _buildUserMap() {
  return <String, dynamic>{
    'id': 1,
    'address': {
      'geolocation': {'lat': '1.0', 'long': '2.0'},
      'city': 'City',
      'street': 'Street',
      'number': 10,
      'zipcode': '12345',
    },
    'email': 'user@test.com',
    'username': 'user',
    'password': 'secret',
    'name': {'firstname': 'John', 'lastname': 'Doe'},
    'phone': '+123456789',
  };
}

void main() {
  group('GeolocationMapper', () {
    test('should map map to GeolocationModel and entity', () {
      // Arrange
      final map = <String, dynamic>{'lat': '1.1', 'long': '2.2'};

      // Act
      final model = GeolocationMapper.fromMap(map);
      final entity = GeolocationMapper.toEntity(model);

      // Assert
      expect(model.lat, '1.1');
      expect(entity.long, '2.2');
    });
  });

  group('AddressMapper', () {
    test('should map map to AddressModel and entity', () {
      // Arrange
      final map = _buildUserMap()['address'] as Map<String, dynamic>;

      // Act
      final model = AddressMapper.fromMap(map);
      final entity = AddressMapper.toEntity(model);

      // Assert
      expect(model.city, 'City');
      expect(entity.street, 'Street');
      expect(entity.geolocation.lat, '1.0');
    });
  });

  group('NameMapper', () {
    test('should map map to NameModel and entity', () {
      // Arrange
      final map = _buildUserMap()['name'] as Map<String, dynamic>;

      // Act
      final model = NameMapper.fromMap(map);
      final entity = NameMapper.toEntity(model);

      // Assert
      expect(model.firstname, 'John');
      expect(entity.lastname, 'Doe');
    });
  });

  group('UserMapper', () {
    test('should map map to UserModel', () {
      // Arrange
      final map = _buildUserMap();

      // Act
      final model = UserMapper.fromMap(map);

      // Assert
      expect(model.id, 1);
      expect(model.address.city, 'City');
      expect(model.name.firstname, 'John');
    });

    test('should map UserModel to map', () {
      // Arrange
      final model = _buildUserModel();

      // Act
      final map = UserMapper.toMap(model);

      // Assert
      expect(map['email'], 'user@test.com');
      expect(map['address'], AddressMapper.toMap(model.address));
      expect(map['name'], NameMapper.toMap(model.name));
    });

    test('should map UserModel to entity', () {
      // Arrange
      final model = _buildUserModel();

      // Act
      final entity = UserMapper.toEntity(model);

      // Assert
      expect(entity.id, 1);
      expect(entity.address.city, 'City');
      expect(entity.name.firstname, 'John');
    });
  });
}
