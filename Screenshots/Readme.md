
# Breeze Weather App

Breeze Weather is a simple weather application developed using Flutter, Dart and SQLite. It provides live weather information and allows users to save weather records locally for offline access.

## Features

- Search weather by city name
- Real-time temperature and weather conditions
- Humidity and wind speed
- Hourly weather forecast
- Celsius and Fahrenheit conversion
- SQLite local database
- Save and view offline weather records
- Edit and delete saved records
- Simple and user-friendly interface

## Technologies Used

- Flutter
- Dart
- SQLite
- sqflite
- HTTP
- Open-Meteo API

## Project Structure

```text
weather_app/
├── android/
├── lib/
│   ├── main.dart
│   ├── database_helper.dart
│   ├── weather_service.dart
│   └── history_screen.dart
├── test/
│   └── widget_test.dart
├── pubspec.yaml
└── README.md
```

## Database

The application uses SQLite to store weather information locally. Users can save, view, update and delete weather records without an internet connection.

## Installation

Clone the repository:

```bash
git clone https://github.com/faizanrki7/weather_app.git
```

Open the project directory:

```bash
cd weather_app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Testing

To run the available application tests:

```bash
flutter test
```

## Weather API

The application uses the Open-Meteo API to retrieve live weather information. No API key is required for non-commercial use.

Website: https://open-meteo.com/

## Developer

Faizan RKI

## Project Purpose

This project was developed for educational purposes to demonstrate Flutter application development, API integration and SQLite database management.

