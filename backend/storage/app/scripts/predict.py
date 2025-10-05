#!/usr/bin/env python3
"""
CloudChaser ML Model Prediction Script
======================================

This script runs PyTorch model predictions for weather-based event risk assessment.
Compatible with both development and production (VPS) environments.

Features:
- MinMaxScaler normalization
- VPS and local path detection
- Comprehensive error handling
- JSON input/output for PHP integration

Author: CloudChaser Team
Version: 2.0 (Production Ready)
"""

import torch
import sys
import json
import traceback
import numpy as np
import os
from pathlib import Path

# ============================================================================
# MINMAXSCALER NORMALIZATION CONFIGURATION
# ============================================================================
# CRITICAL: These ranges MUST match the values used during model training

FEATURE_RANGES = {
    'temperature': {'min': 0.0, 'max': 50.0},    # °C
    'humidity': {'min': 0.0, 'max': 100.0},      # %
    'wind_speed': {'min': 0.0, 'max': 100.0}     # km/h
}

def normalize_features(temperature, humidity, wind_speed):
    """
    Normalize features using MinMaxScaler formula: (value - min) / (max - min)
    
    This function ensures inputs are normalized to [0, 1] range, matching
    the preprocessing applied during model training.
    
    Args:
        temperature (float): Temperature in Celsius
        humidity (float): Humidity percentage (0-100)
        wind_speed (float): Wind speed in km/h
    
    Returns:
        np.ndarray: Normalized features array [temp, humidity, wind_speed]
    """
    temp_norm = (temperature - FEATURE_RANGES['temperature']['min']) / \
                (FEATURE_RANGES['temperature']['max'] - FEATURE_RANGES['temperature']['min'])
    
    humidity_norm = (humidity - FEATURE_RANGES['humidity']['min']) / \
                    (FEATURE_RANGES['humidity']['max'] - FEATURE_RANGES['humidity']['min'])
    
    wind_norm = (wind_speed - FEATURE_RANGES['wind_speed']['min']) / \
                (FEATURE_RANGES['wind_speed']['max'] - FEATURE_RANGES['wind_speed']['min'])
    
    # Clip to [0, 1] range to handle edge cases (extreme values)
    temp_norm = np.clip(temp_norm, 0.0, 1.0)
    humidity_norm = np.clip(humidity_norm, 0.0, 1.0)
    wind_norm = np.clip(wind_norm, 0.0, 1.0)
    
    return np.array([temp_norm, humidity_norm, wind_norm], dtype=np.float32)


def find_model_path():
    """
    Intelligently locate the model file in development or production environment.
    
    Checks in order:
    1. Relative path from script location (development)
    2. VPS production path
    3. Alternative VPS paths
    
    Returns:
        str: Path to model.pth file
        
    Raises:
        FileNotFoundError: If model file cannot be located
    """
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # List of possible model paths (in priority order)
    possible_paths = [
        # Development path (relative to script)
        os.path.join(script_dir, '..', 'models', 'model.pth'),
        
        # VPS production path (CloudPanel)
        '/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth',
        
        # Alternative VPS path
        '/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth',
        
        # Fallback to same directory as script
        os.path.join(script_dir, 'model.pth'),
    ]
    
    for path in possible_paths:
        if os.path.exists(path):
            return path
    
    # If no model found, raise detailed error
    raise FileNotFoundError(
        f"Model file not found. Searched in:\n" + 
        "\n".join(f"  - {p}" for p in possible_paths)
    )


def get_safety_level(risk_score):
    """
    Convert risk score to human-readable safety level.
    
    Args:
        risk_score (float): Risk score between 0 and 1
        
    Returns:
        str: Safety level ('safe', 'caution', or 'unsafe')
    """
    if risk_score < 0.3:
        return 'safe'
    elif risk_score < 0.6:
        return 'caution'
    else:
        return 'unsafe'


def main():
    """
    Main execution function for ML prediction.
    
    Expects JSON input via command line argument:
    {
        "features": [temperature, humidity, wind_speed]
    }
    
    Returns JSON output:
    {
        "prediction": [...],
        "risk_score": 0.0-1.0,
        "safety_level": "safe|caution|unsafe",
        "normalized_features": [...],
        "model_path": "..."
    }
    """
    try:
        # Find and load model
        MODEL_PATH = find_model_path()
        
        # Load model with weights_only=False to support sklearn components
        checkpoint = torch.load(MODEL_PATH, map_location=torch.device('cpu'), weights_only=False)
        
        # Handle different model formats
        if isinstance(checkpoint, dict):
            # Model is saved as a dictionary (common format)
            if 'model_state_dict' in checkpoint:
                # Format: {'model_state_dict': ..., 'scaler': ..., etc}
                # You'll need to reconstruct the model architecture
                # For now, try to get the model directly
                model = checkpoint.get('model') or checkpoint.get('model_state_dict')
                scaler = checkpoint.get('scaler')  # MinMaxScaler if included
            elif 'state_dict' in checkpoint:
                model = checkpoint['state_dict']
                scaler = checkpoint.get('scaler')
            else:
                # Checkpoint IS the model (some save formats)
                model = checkpoint
                scaler = None
        else:
            # Model is saved directly
            model = checkpoint
            scaler = None
        
        # If model is still a state dict, we need the architecture
        if isinstance(model, dict):
            # Try to get model architecture from checkpoint
            if 'model' in checkpoint:
                model = checkpoint['model']
            else:
                raise RuntimeError(
                    "Model file contains a state_dict but no model architecture. "
                    "Please save the complete model or provide the model class definition."
                )
        
        model.eval()
        
        # Get input from command line argument
        if len(sys.argv) < 2:
            raise ValueError("No input data provided. Expected JSON string as argument.")
        
        input_data = json.loads(sys.argv[1])
        
        # Validate input structure
        if 'features' not in input_data:
            raise ValueError("Input must contain 'features' key")
        
        features = input_data['features']
        
        # Validate feature count
        if len(features) != 3:
            raise ValueError(f"Expected 3 features, got {len(features)}")
        
        # Extract and validate raw features
        temperature, humidity, wind_speed = features
        
        # Validate feature ranges
        if not (0 <= humidity <= 100):
            raise ValueError(f"Humidity must be 0-100, got {humidity}")
        
        if wind_speed < 0:
            raise ValueError(f"Wind speed must be non-negative, got {wind_speed}")
        
        # Prepare features for normalization
        raw_features = np.array([[temperature, humidity, wind_speed]], dtype=np.float32)
        
        # Use scaler from model if available, otherwise use our MinMaxScaler
        if scaler is not None:
            # Use the scaler that was saved with the model
            normalized_features = scaler.transform(raw_features)[0]
        else:
            # Use our built-in MinMaxScaler normalization
            normalized_features = normalize_features(temperature, humidity, wind_speed)
        
        # Convert normalized features to tensor
        input_tensor = torch.tensor([normalized_features], dtype=torch.float32)
        
        # Make prediction
        with torch.no_grad():
            output = model(input_tensor)
        
        # Convert output to list
        prediction = output.numpy().tolist()
        
        # Calculate risk score
        if isinstance(prediction[0], list):
            risk_score = float(prediction[0][0])
        else:
            risk_score = float(prediction[0])
        
        # Ensure risk score is in valid range [0, 1]
        risk_score = np.clip(risk_score, 0.0, 1.0)
        
        # Get safety level
        safety_level = get_safety_level(risk_score)
        
        # Return comprehensive result as JSON
        result = {
            'success': True,
            'prediction': prediction,
            'risk_score': round(float(risk_score), 4),
            'safety_level': safety_level,
            'input_raw': [temperature, humidity, wind_speed],
            'input_normalized': normalized_features.tolist(),
            'normalization_method': 'MinMaxScaler',
            'feature_ranges': FEATURE_RANGES,
            'model_path': MODEL_PATH
        }
        
        print(json.dumps(result))
        sys.exit(0)
        
    except FileNotFoundError as e:
        # Model file not found
        error_result = {
            'success': False,
            'error': 'Model file not found',
            'error_type': 'FileNotFoundError',
            'message': str(e),
            'traceback': traceback.format_exc()
        }
        print(json.dumps(error_result))
        sys.exit(1)
        
    except json.JSONDecodeError as e:
        # Invalid JSON input
        error_result = {
            'success': False,
            'error': 'Invalid JSON input',
            'error_type': 'JSONDecodeError',
            'message': str(e),
            'traceback': traceback.format_exc()
        }
        print(json.dumps(error_result))
        sys.exit(1)
        
    except ValueError as e:
        # Invalid input values
        error_result = {
            'success': False,
            'error': 'Invalid input values',
            'error_type': 'ValueError',
            'message': str(e),
            'traceback': traceback.format_exc()
        }
        print(json.dumps(error_result))
        sys.exit(1)
        
    except Exception as e:
        # Unexpected error
        error_result = {
            'success': False,
            'error': 'Prediction failed',
            'error_type': type(e).__name__,
            'message': str(e),
            'traceback': traceback.format_exc()
        }
        print(json.dumps(error_result))
        sys.exit(1)


if __name__ == '__main__':
    main()
