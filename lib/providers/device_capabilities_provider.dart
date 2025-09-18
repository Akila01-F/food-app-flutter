import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light/light.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:contacts_service/contacts_service.dart';

class DeviceCapabilitiesProvider with ChangeNotifier {
  // Network connectivity
  List<ConnectivityResult> _connectionStatus = [ConnectivityResult.none];
  final Connectivity _connectivity = Connectivity();

  // Location
  Position? _currentPosition;
  bool _locationPermissionGranted = false;

  // Battery
  int _batteryLevel = 0;
  BatteryState _batteryState = BatteryState.unknown;
  final Battery _battery = Battery();

  // Sensors
  double _accelerometerX = 0.0;
  double _accelerometerY = 0.0;
  double _accelerometerZ = 0.0;

  double _gyroscopeX = 0.0;
  double _gyroscopeY = 0.0;
  double _gyroscopeZ = 0.0;

  // Light sensor
  double _lightLevel = 0.0;

  // Contacts
  int _contactCount = 0;

  // Getters
  List<ConnectivityResult> get connectionStatus => _connectionStatus;
  Position? get currentPosition => _currentPosition;
  bool get locationPermissionGranted => _locationPermissionGranted;
  int get batteryLevel => _batteryLevel;
  BatteryState get batteryState => _batteryState;
  double get accelerometerX => _accelerometerX;
  double get accelerometerY => _accelerometerY;
  double get accelerometerZ => _accelerometerZ;
  double get gyroscopeX => _gyroscopeX;
  double get gyroscopeY => _gyroscopeY;
  double get gyroscopeZ => _gyroscopeZ;
  double get lightLevel => _lightLevel;
  int get contactCount => _contactCount;

  String get connectionStatusText {
    if (_connectionStatus.contains(ConnectivityResult.wifi)) {
      return 'WiFi Connected';
    } else if (_connectionStatus.contains(ConnectivityResult.mobile)) {
      return 'Mobile Data Connected';
    } else if (_connectionStatus.contains(ConnectivityResult.ethernet)) {
      return 'Ethernet Connected';
    } else if (_connectionStatus.contains(ConnectivityResult.none)) {
      return 'No Internet Connection';
    } else {
      return 'Unknown Connection';
    }
  }

  String get batteryStatusText {
    switch (_batteryState) {
      case BatteryState.charging:
        return 'Charging ($_batteryLevel%)';
      case BatteryState.discharging:
        return 'Discharging ($_batteryLevel%)';
      case BatteryState.full:
        return 'Full (100%)';
      default:
        return 'Battery: $_batteryLevel%';
    }
  }

  Future<void> initializeCapabilities() async {
    await _initConnectivity();
    await _initLocation();
    await _initBattery();
    await _initSensors();
    await _initLightSensor();
    await _initContacts();
  }

  Future<void> _initConnectivity() async {
    try {
      _connectionStatus = await _connectivity.checkConnectivity();
      _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> result) {
        _connectionStatus = result;
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing connectivity: $e');
    }
  }

  Future<void> _initLocation() async {
    try {
      final permission = await Permission.location.request();
      _locationPermissionGranted = permission.isGranted;

      if (_locationPermissionGranted) {
        _currentPosition = await Geolocator.getCurrentPosition();
      }
      notifyListeners();
    } catch (e) {
      print('Error initializing location: $e');
    }
  }

  Future<void> _initBattery() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
      _batteryState = await _battery.batteryState;

      _battery.onBatteryStateChanged.listen((BatteryState state) {
        _batteryState = state;
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing battery: $e');
    }
  }

  Future<void> _initSensors() async {
    try {
      accelerometerEventStream().listen((AccelerometerEvent event) {
        _accelerometerX = event.x;
        _accelerometerY = event.y;
        _accelerometerZ = event.z;
        notifyListeners();
      });

      gyroscopeEventStream().listen((GyroscopeEvent event) {
        _gyroscopeX = event.x;
        _gyroscopeY = event.y;
        _gyroscopeZ = event.z;
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing sensors: $e');
    }
  }

  Future<void> _initLightSensor() async {
    try {
      Light().lightSensorStream.listen((int luxValue) {
        _lightLevel = luxValue.toDouble();
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing light sensor: $e');
    }
  }

  Future<void> _initContacts() async {
    try {
      final permission = await Permission.contacts.request();
      if (permission.isGranted) {
        final contacts = await ContactsService.getContacts();
        _contactCount = contacts.length;
        notifyListeners();
      }
    } catch (e) {
      print('Error initializing contacts: $e');
    }
  }

  Future<void> refreshLocation() async {
    if (_locationPermissionGranted) {
      try {
        _currentPosition = await Geolocator.getCurrentPosition();
        notifyListeners();
      } catch (e) {
        print('Error refreshing location: $e');
      }
    }
  }

  Future<void> refreshBattery() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
      _batteryState = await _battery.batteryState;
      notifyListeners();
    } catch (e) {
      print('Error refreshing battery: $e');
    }
  }
}
