#!/usr/bin/env python3
"""
CloudChaser ML Prediction Service
==================================
Production-grade weather-based event risk prediction system.

Author: CloudChaser Development Team
Version: 2.0.0
Last Updated: October 5, 2025

This script provides robust ML inference for the CloudChaser application,
predicting event safety based on weather conditions.
"""

import torch
import sys
import json
import traceback
import logging
from typing import Dict, List, Tuple, Optional
from datetime import datetime
import numpy as np

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# ==================== CONFIGURATION ====================

class Config:
    """Configuration constants for the ML model"""
    
    # Model path
    MODEL_PATH = '/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth'
    
    # Feature constraints
    FEATURE_RANGES = {
        'temperature': (-50.0, 60.0),    # Celsius
        'humidity': (0.0, 100.0),         # Percentage
        'wind_speed': (0.0, 200.0),       # km/h
    }
    
    # Safety thresholds
    SAFE_THRESHOLD = 0.30
    CAUTION_THRESHOLD = 0.60
    
    # Model metadata
    MODEL_VERSION = "1.0.0"
    EXPECTED_FEATURES = 3
    
    # Performance constraints
    MAX_INFERENCE_TIME = 5.0  # seconds


# ==================== INPUT VALIDATION ====================

class InputValidator:
    """Validates and sanitizes input data"""
    
    @staticmethod
    def validate_features(features: List[float]) -> Tuple[bool, Optional[str]]:
        """
        Validate input features
        
        Args:
            features: List of [temperature, humidity, wind_speed]
            
        Returns:
            Tuple of (is_valid, error_message)
        """
        # Check feature count
        if len(features) != Config.EXPECTED_FEATURES:
            return False, f"Expected {Config.EXPECTED_FEATURES} features, got {len(features)}"
        
        # Check for None or NaN values
        if any(f is None or np.isnan(f) for f in features):
            return False, "Features contain None or NaN values"
        
        # Validate ranges
        feature_names = ['temperature', 'humidity', 'wind_speed']
        for i, (name, value) in enumerate(zip(feature_names, features)):
            min_val, max_val = Config.FEATURE_RANGES[name]
            if not (min_val <= value <= max_val):
                return False, f"{name} out of range: {value} not in [{min_val}, {max_val}]"
        
        return True, None
    
    @staticmethod
    def sanitize_features(features: List[float]) -> List[float]:
        """
        Sanitize features by clipping to valid ranges
        
        Args:
            features: Raw input features
            
        Returns:
            Sanitized features
        """
        feature_names = ['temperature', 'humidity', 'wind_speed']
        sanitized = []
        
        for name, value in zip(feature_names, features):
            min_val, max_val = Config.FEATURE_RANGES[name]
            clipped = np.clip(value, min_val, max_val)
            if clipped != value:
                logger.warning(f"{name} clipped from {value} to {clipped}")
            sanitized.append(float(clipped))
        
        return sanitized


# ==================== FEATURE ENGINEERING ====================

class FeatureEngineer:
    """Advanced feature engineering for better predictions"""
    
    @staticmethod
    def calculate_heat_index(temp: float, humidity: float) -> float:
        """
        Calculate heat index (feels-like temperature)
        
        Formula: Steadman's Heat Index
        """
        if temp < 27:  # Below 80°F, use actual temperature
            return temp
        
        # Convert to Fahrenheit for calculation
        T = temp * 9/5 + 32
        RH = humidity
        
        # Steadman's formula
        HI = 0.5 * (T + 61.0 + ((T - 68.0) * 1.2) + (RH * 0.094))
        
        if HI >= 80:
            # Rothfusz regression
            HI = (-42.379 + 2.04901523*T + 10.14333127*RH 
                  - 0.22475541*T*RH - 0.00683783*T*T 
                  - 0.05481717*RH*RH + 0.00122874*T*T*RH 
                  + 0.00085282*T*RH*RH - 0.00000199*T*T*RH*RH)
        
        # Convert back to Celsius
        return (HI - 32) * 5/9
    
    @staticmethod
    def calculate_wind_chill(temp: float, wind_speed: float) -> float:
        """
        Calculate wind chill factor
        
        Formula: NWS Wind Chill Index
        """
        if temp > 10 or wind_speed < 4.8:  # Conditions where wind chill doesn't apply
            return temp
        
        # Convert to Fahrenheit and mph for calculation
        T = temp * 9/5 + 32
        V = wind_speed * 0.621371  # km/h to mph
        
        # NWS formula
        WC = 35.74 + 0.6215*T - 35.75*(V**0.16) + 0.4275*T*(V**0.16)
        
        # Convert back to Celsius
        return (WC - 32) * 5/9
    
    @staticmethod
    def get_comfort_score(temp: float, humidity: float, wind_speed: float) -> Dict[str, float]:
        """
        Calculate comprehensive comfort metrics
        
        Returns:
            Dictionary with comfort-related features
        """
        heat_index = FeatureEngineer.calculate_heat_index(temp, humidity)
        wind_chill = FeatureEngineer.calculate_wind_chill(temp, wind_speed)
        
        return {
            'heat_index': heat_index,
            'wind_chill': wind_chill,
            'apparent_temp': heat_index if temp > 20 else wind_chill,
            'humidity_discomfort': (humidity - 50) / 50 if humidity > 50 else 0,
            'wind_factor': min(wind_speed / 30, 1.0),  # Normalized wind impact
        }


# ==================== MODEL INFERENCE ====================

class WeatherRiskPredictor:
    """Main prediction class with full error handling"""
    
    def __init__(self):
        """Initialize the predictor and load the model"""
        self.model = None
        self.scaler = None
        self.load_model()
    
    def load_model(self):
        """Load the PyTorch model from disk"""
        try:
            logger.info(f"Loading model from {Config.MODEL_PATH}")
            
            # Load model with weights_only=False to support sklearn components
            checkpoint = torch.load(
                Config.MODEL_PATH, 
                map_location=torch.device('cpu'),
                weights_only=False
            )
            
            # Handle different checkpoint formats
            if isinstance(checkpoint, dict):
                if 'model_state_dict' in checkpoint:
                    self.model = checkpoint['model']
                    self.model.load_state_dict(checkpoint['model_state_dict'])
                elif 'scaler' in checkpoint:
                    self.scaler = checkpoint['scaler']
                    self.model = checkpoint['model']
                else:
                    self.model = checkpoint
            else:
                self.model = checkpoint
            
            # Set model to evaluation mode
            if hasattr(self.model, 'eval'):
                self.model.eval()
            
            logger.info("Model loaded successfully")
            
        except FileNotFoundError:
            logger.error(f"Model file not found at {Config.MODEL_PATH}")
            raise
        except Exception as e:
            logger.error(f"Failed to load model: {str(e)}")
            raise
    
    def preprocess_features(self, features: List[float]) -> torch.Tensor:
        """
        Preprocess features before prediction
        
        Args:
            features: Raw input features [temp, humidity, wind_speed]
            
        Returns:
            Preprocessed tensor ready for model
        """
        # Apply scaler if available
        if self.scaler is not None:
            features_array = np.array([features])
            features_scaled = self.scaler.transform(features_array)
            features = features_scaled[0].tolist()
        
        # Convert to tensor
        tensor = torch.tensor([features], dtype=torch.float32)
        
        return tensor
    
    def predict(self, features: List[float]) -> Dict:
        """
        Make prediction with full error handling
        
        Args:
            features: Input features [temperature, humidity, wind_speed]
            
        Returns:
            Dictionary with prediction results
        """
        start_time = datetime.now()
        
        try:
            # Validate input
            is_valid, error_msg = InputValidator.validate_features(features)
            if not is_valid:
                raise ValueError(f"Invalid input: {error_msg}")
            
            # Sanitize features
            features = InputValidator.sanitize_features(features)
            
            # Calculate comfort metrics
            temp, humidity, wind_speed = features
            comfort = FeatureEngineer.get_comfort_score(temp, humidity, wind_speed)
            
            # Preprocess
            input_tensor = self.preprocess_features(features)
            
            # Make prediction
            with torch.no_grad():
                output = self.model(input_tensor)
            
            # Extract risk score
            prediction = output.numpy().tolist()
            if isinstance(prediction[0], list):
                risk_score = float(prediction[0][0])
            else:
                risk_score = float(prediction[0])
            
            # Clamp to [0, 1]
            risk_score = np.clip(risk_score, 0.0, 1.0)
            
            # Calculate safety level
            safety_level = self.get_safety_level(risk_score)
            
            # Calculate confidence (mock - would need proper implementation)
            confidence = self.calculate_confidence(risk_score, features)
            
            # Generate recommendations
            recommendations = self.get_recommendations(
                risk_score, temp, humidity, wind_speed
            )
            
            # Calculate inference time
            inference_time = (datetime.now() - start_time).total_seconds()
            
            # Prepare result
            result = {
                'prediction': prediction,
                'risk_score': round(risk_score, 4),
                'safety_level': safety_level,
                'confidence': round(confidence, 4),
                'comfort_metrics': {
                    'heat_index': round(comfort['heat_index'], 2),
                    'wind_chill': round(comfort['wind_chill'], 2),
                    'apparent_temperature': round(comfort['apparent_temp'], 2),
                },
                'recommendations': recommendations,
                'metadata': {
                    'model_version': Config.MODEL_VERSION,
                    'inference_time_ms': round(inference_time * 1000, 2),
                    'timestamp': datetime.now().isoformat(),
                },
            }
            
            logger.info(f"Prediction successful: risk={risk_score:.4f}, safety={safety_level}")
            
            return result
            
        except Exception as e:
            logger.error(f"Prediction failed: {str(e)}")
            raise
    
    def get_safety_level(self, risk_score: float) -> str:
        """Convert risk score to safety level"""
        if risk_score < Config.SAFE_THRESHOLD:
            return 'safe'
        elif risk_score < Config.CAUTION_THRESHOLD:
            return 'caution'
        else:
            return 'unsafe'
    
    def calculate_confidence(self, risk_score: float, features: List[float]) -> float:
        """
        Calculate prediction confidence
        
        This is a simplified version. In production, you'd use:
        - Monte Carlo dropout
        - Ensemble variance
        - Calibrated uncertainty estimates
        """
        # Mock confidence based on distance from decision boundaries
        if risk_score < Config.SAFE_THRESHOLD:
            confidence = 0.85 + (Config.SAFE_THRESHOLD - risk_score) * 0.5
        elif risk_score < Config.CAUTION_THRESHOLD:
            confidence = 0.75 + 0.1 * (1 - abs(risk_score - 0.45) / 0.15)
        else:
            confidence = 0.80 + (risk_score - Config.CAUTION_THRESHOLD) * 0.5
        
        return min(confidence, 0.99)
    
    def get_recommendations(self, risk: float, temp: float, humidity: float, wind: float) -> List[str]:
        """
        Generate actionable recommendations based on conditions
        
        Args:
            risk: Predicted risk score
            temp: Temperature in Celsius
            humidity: Humidity percentage
            wind: Wind speed in km/h
            
        Returns:
            List of recommendation strings
        """
        recommendations = []
        
        # Temperature-based
        if temp > 35:
            recommendations.append("⚠️ Extreme heat warning - Provide ample shade and hydration")
        elif temp > 30:
            recommendations.append("🌡️ Hot conditions - Ensure water stations every 100m")
        elif temp < 5:
            recommendations.append("🥶 Cold conditions - Provide warming areas")
        elif temp < -5:
            recommendations.append("❄️ Extreme cold - Consider rescheduling event")
        
        # Humidity-based
        if humidity > 80:
            recommendations.append("💧 High humidity - Risk of heat exhaustion increases")
        elif humidity < 30:
            recommendations.append("🏜️ Low humidity - Increased hydration needed")
        
        # Wind-based
        if wind > 50:
            recommendations.append("🌪️ High winds - Secure all equipment and structures")
        elif wind > 30:
            recommendations.append("💨 Moderate winds - Be cautious with lightweight items")
        
        # Combined conditions
        if temp > 30 and humidity > 70:
            recommendations.append("🔥 Heat index critical - Shorten event duration")
        
        if temp < 10 and wind > 20:
            recommendations.append("🌬️ Wind chill factor - Provide wind breaks")
        
        # Risk-based
        if risk > 0.7:
            recommendations.append("🚨 Consider postponing or moving event indoors")
        elif risk > 0.5:
            recommendations.append("⚡ Have backup indoor location ready")
        elif risk > 0.3:
            recommendations.append("📡 Monitor weather updates every 30 minutes")
        else:
            recommendations.append("✅ Excellent conditions for outdoor activities")
        
        return recommendations if recommendations else ["✅ Standard safety precautions apply"]


# ==================== MAIN EXECUTION ====================

def main():
    """Main execution function"""
    try:
        # Check arguments
        if len(sys.argv) < 2:
            raise ValueError("Missing input data. Usage: predict.py '{\"features\": [temp, humidity, wind]}'")
        
        # Parse input JSON
        input_json = sys.argv[1]
        input_data = json.loads(input_json)
        
        # Extract features
        if 'features' not in input_data:
            raise ValueError("Missing 'features' key in input JSON")
        
        features = input_data['features']
        
        # Create predictor
        predictor = WeatherRiskPredictor()
        
        # Make prediction
        result = predictor.predict(features)
        
        # Return JSON result
        print(json.dumps(result, indent=2))
        
    except json.JSONDecodeError as e:
        error_result = {
            'error': 'Invalid JSON input',
            'message': str(e),
            'traceback': traceback.format_exc(),
        }
        print(json.dumps(error_result))
        sys.exit(1)
        
    except ValueError as e:
        error_result = {
            'error': 'Validation error',
            'message': str(e),
            'traceback': traceback.format_exc(),
        }
        print(json.dumps(error_result))
        sys.exit(1)
        
    except Exception as e:
        error_result = {
            'error': 'Prediction failed',
            'message': str(e),
            'traceback': traceback.format_exc(),
        }
        print(json.dumps(error_result))
        sys.exit(1)


if __name__ == '__main__':
    main()
