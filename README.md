# ✈️ EthioTrack – Ethiopian Airlines Flight Tracker

EthioTrack is a modern Flutter application that allows users to explore Ethiopian Airlines flights through live flight tracking, schedules, and routes. The app integrates real-time aviation APIs with an interactive map to provide an intuitive and engaging flight tracking experience.

---

## 📱 Features

### 🛫 Live Flight Tracking
- View Ethiopian Airlines aircraft in real time.
- Interactive map powered by OpenStreetMap.
- Plane markers rotate based on aircraft heading.
- Search flights by callsign.
- Automatic refresh every 15 seconds.
- Tap any aircraft to view:
  - Flight number
  - Speed
  - Altitude
  - Latitude & Longitude

---

### 📅 Flight Schedules
- View scheduled departures from Addis Ababa (ADD).
- Display:
  - Flight number
  - Departure airport
  - Destination airport
  - Departure date & time
  - Flight status
- Tap a schedule to view detailed flight information.

---

### 🌍 Flight Routes
- Browse Ethiopian Airlines destinations.
- Clean and responsive route cards.
- Designed for future integration with live route APIs.

---

### 🎨 Modern UI
- Beautiful aviation-inspired interface.
- Light & Dark Mode support.
- Responsive layouts.
- Interactive cards.
- Bottom sheet flight details.
- Smooth navigation.

---

## 🚀 Technologies Used

- Flutter
- Dart
- Dio
- flutter_map
- OpenStreetMap
- Provider
- intl
- RapidAPI
- AeroDataBox API
- OpenSky Network API

---

## 🛰 APIs

### OpenSky Network API
Used for:
- Live aircraft positions
- Speed
- Altitude
- Latitude
- Longitude
- Heading

### AeroDataBox API
Used for:
- Flight schedules
- Airport information
- Flight status
- Departure and arrival details

---

## 📂 Project Structure

```
lib/
│
├── core/
│   ├── services/
│   └── theme/
│
├── features/
│   ├── home/
│   ├── tracking/
│   ├── schedules/
│   └── routes/
│
├── widgets/
│
└── main.dart
```

---

## ⚙️ Installation

### Clone the repository

```bash
git clone https://github.com/yourusername/ethiotrack.git
```

### Navigate into the project

```bash
cd ethiotrack
```

### Install dependencies

```bash
flutter pub get
```

### Run the application

```bash
flutter run
```

---

## 🔑 API Keys

This project requires API keys for aviation services.

Create a `.env` file or configure your API keys before running the app.

Example:

```text
RAPID_API_KEY=YOUR_API_KEY
```

> **Note:** Do not commit your API keys to GitHub.

---



## 🔮 Future Improvements

- Live arrival tracking
- Flight delay notifications
- Airport weather information
- Flight history
- Favorite flights
- Airport maps
- Boarding gate information
- Push notifications
- Interactive flight paths
- Aircraft information
- Airline logos
- Offline caching

---

## 👨‍💻 Author

**Fiker Mesfin**

Software Engineering Student | Flutter & React Developer

GitHub: https://github.com/Fiker-Mesfin

---

## 📄 License

This project is licensed under the MIT License.
