# Use an official Flutter image that includes the Android SDK.
# Using a specific stable version of Flutter for reproducibility.
FROM instrumentisto/flutter:3.19.0

# Set the working directory inside the container.
WORKDIR /app

# Copy the entire project into the working directory.
COPY . .

# Run `flutter pub get` to fetch all the project dependencies.
RUN flutter pub get

# Clean the project before building.
RUN flutter clean

# Build the Android APK in release mode.
# The output will be located at /app/build/app/outputs/flutter-apk/app-release.apk
RUN flutter build apk --release
