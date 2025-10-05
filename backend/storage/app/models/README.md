# ML Models Directory

This directory contains the trained PyTorch models for weather risk prediction.

## Required File

Place your trained model here:
- **File name:** `model.pth`
- **Format:** PyTorch model checkpoint
- **Expected input:** 3 features (temperature, humidity, wind_speed)
- **Expected output:** Risk score (0-1)

## Model Training

The model should be trained with:
- **Features:** Temperature (°C), Humidity (%), Wind Speed (km/h)
- **Normalization:** MinMaxScaler with ranges:
  - Temperature: 0-50°C
  - Humidity: 0-100%
  - Wind Speed: 0-100 km/h
- **Output:** Risk score (0 = safe, 1 = unsafe)

## Note

If `model.pth` doesn't exist, the prediction endpoints will fail with an error.
Please train and export your model first.
