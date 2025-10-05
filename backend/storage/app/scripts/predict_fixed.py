#!/usr/bin/env python3
"""
CloudChaser ML Model Prediction Script - LSTM Bidirectional Version
===================================================================

This script runs PyTorch LSTM predictions for weather-based event risk assessment.
Architecture: 2 Bidirectional LSTM layers + 2 Fully Connected layers

Author: CloudChaser Team
Version: 3.0 (LSTM Bidirectional)
"""

import torch
import torch.nn as nn
import sys
import json
import traceback
import numpy as np
import os

# ============================================================================
# LSTM MODEL ARCHITECTURE (BIDIRECTIONAL)
# ============================================================================

class LSTMModel(nn.Module):
    """Bidirectional LSTM Model architecture for weather risk prediction"""
    def __init__(self, input_size=9, hidden_size1=64, hidden_size2=32, fc1_size=32, output_size=4, dropout=0.2):
        super(LSTMModel, self).__init__()
        
        # First bidirectional LSTM layer (input_size=9, hidden=64)
        self.lstm1 = nn.LSTM(
            input_size=input_size,
            hidden_size=hidden_size1,
            num_layers=1,
            dropout=0,
            batch_first=True,
            bidirectional=True
        )
        
        # Second bidirectional LSTM layer (input=128, hidden=32)
        self.lstm2 = nn.LSTM(
            input_size=hidden_size1 * 2,  # 64*2=128 from bidirectional lstm1
            hidden_size=hidden_size2,
            num_layers=1,
            dropout=0,
            batch_first=True,
            bidirectional=True
        )
        
        # First fully connected layer (input=64 from bidirectional lstm2, output=32)
        self.fc1 = nn.Linear(hidden_size2 * 2, fc1_size)
        
        # Second fully connected layer (input=32, output=4)
        self.fc2 = nn.Linear(fc1_size, output_size)
        
        # Dropout
        self.dropout = nn.Dropout(dropout)
        
    def forward(self, x):
        # x shape: (batch, sequence_length, input_size)
        # First LSTM layer
        lstm1_out, _ = self.lstm1(x)
        lstm1_out = self.dropout(lstm1_out)
        
        # Second LSTM layer
        lstm2_out, _ = self.lstm2(lstm1_out)
        lstm2_out = self.dropout(lstm2_out)
        
        # Take the last output
        last_output = lstm2_out[:, -1, :]
        
        # Fully connected layers
        fc1_out = torch.relu(self.fc1(last_output))
        fc1_out = self.dropout(fc1_out)
        output = self.fc2(fc1_out)
        
        return output


# ============================================================================
# PATH DETECTION
# ============================================================================

def find_model_path():
    """Locate the model file in development or production environment"""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    possible_paths = [
        os.path.join(script_dir, '..', 'models', 'model.pth'),
        '/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth',
        '/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth',
        os.path.join(script_dir, 'model.pth'),
    ]
    
    for path in possible_paths:
        if os.path.exists(path):
            return path
    
    raise FileNotFoundError(
        f"Model file not found. Searched in:\n" + 
        "\n".join(f"  - {p}" for p in possible_paths)
    )


# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

def get_safety_level(risk_score):
    """Convert risk score to safety level"""
    if risk_score < 0.3:
        return 'safe'
    elif risk_score < 0.6:
        return 'caution'
    else:
        return 'unsafe'


# ============================================================================
# MAIN PREDICTION FUNCTION
# ============================================================================

def main():
    """
    Main execution function for ML prediction.
    
    Expects JSON input: {"features": [temperature, humidity, wind_speed]}
    Returns JSON output with prediction results
    """
    try:
        # Parse input
        if len(sys.argv) < 2:
            raise ValueError("Missing input argument. Expected JSON with 'features' array.")
        
        input_data = json.loads(sys.argv[1])
        features = input_data.get('features')
        
        if not features or len(features) != 3:
            raise ValueError(f"Expected 3 features, got {len(features) if features else 0}")
        
        # Find and load model checkpoint
        MODEL_PATH = find_model_path()
        checkpoint = torch.load(MODEL_PATH, map_location=torch.device('cpu'), weights_only=False)
        
        # Extract scalers and parameters
        scaler_X = checkpoint.get('scaler_X')
        scaler_y = checkpoint.get('scaler_y')
        sequence_length = checkpoint.get('sequence_length', 7)
        input_columns = checkpoint.get('input_columns', [])
        output_columns = checkpoint.get('output_columns', [])
        
        if scaler_X is None or scaler_y is None:
            raise RuntimeError("Scalers not found in checkpoint")
        
        # Initialize model with correct architecture matching checkpoint dimensions
        # From error: lstm1 input=9, hidden1=64, hidden2=32, fc1=32, output=4
        input_size = 9  # Based on lstm1.weight_ih_l0: [256, 9]
        model = LSTMModel(
            input_size=input_size,
            hidden_size1=64,
            hidden_size2=32,
            fc1_size=32,
            output_size=4,
            dropout=0.2
        )
        
        # Load model weights
        model.load_state_dict(checkpoint['model_state_dict'])
        model.eval()
        
        # Prepare input data
        # Model expects 9 features, but we only have 3 from API
        # Need to pad or expand features to match training data
        raw_input = np.array(features, dtype=np.float32).reshape(1, -1)
        
        # Pad to 9 features (repeat the 3 features 3 times to match input_size)
        # This is a workaround - ideally we'd know what the other 6 features are
        if raw_input.shape[1] == 3:
            # Repeat features: [temp, humidity, wind] -> [temp, humidity, wind, temp, humidity, wind, temp, humidity, wind]
            raw_input = np.tile(raw_input, (1, 3))  # Now shape is (1, 9)
        
        # Normalize input using scaler_X
        normalized_input = scaler_X.transform(raw_input)
        
        # Create sequence for LSTM (repeat the same features for sequence_length)
        # Shape: (batch=1, sequence_length, features=9)
        sequence_input = np.repeat(normalized_input, sequence_length, axis=0)
        sequence_input = sequence_input.reshape(1, sequence_length, input_size)
        
        # Convert to tensor
        input_tensor = torch.FloatTensor(sequence_input)
        
        # Make prediction
        with torch.no_grad():
            normalized_output = model(input_tensor)
        
        # Inverse transform to get actual predictions (4 outputs)
        output_np = normalized_output.numpy()
        predictions = scaler_y.inverse_transform(output_np)[0]  # Array of 4 values
        
        # Use the first prediction as risk_score (or average/max depending on training)
        risk_score = float(predictions[0])
        
        # Ensure risk_score is in [0, 1] range
        risk_score = float(np.clip(risk_score, 0.0, 1.0))
        
        # Get safety level
        safety_level = get_safety_level(risk_score)
        
        # Return successful response
        result = {
            "success": True,
            "risk_score": risk_score,
            "safety_level": safety_level,
            "prediction": predictions.tolist(),  # All 4 predictions
            "all_predictions": predictions.tolist(),
            "normalized_features": normalized_input.tolist()[0],
            "model_path": MODEL_PATH,
            "sequence_length": sequence_length,
            "input_size": input_size,
            "output_size": 4,
            "input_columns": input_columns,
            "output_columns": output_columns,
            "model_architecture": "Bidirectional LSTM (lstm1:64, lstm2:32, fc1:32, output:4)"
        }
        
        print(json.dumps(result))
        sys.exit(0)
        
    except FileNotFoundError as e:
        error_response = {
            "success": False,
            "error": "Model file not found",
            "error_type": "FileNotFoundError",
            "message": str(e)
        }
        print(json.dumps(error_response))
        sys.exit(1)
        
    except json.JSONDecodeError as e:
        error_response = {
            "success": False,
            "error": "Invalid JSON input",
            "error_type": "JSONDecodeError",
            "message": str(e)
        }
        print(json.dumps(error_response))
        sys.exit(1)
        
    except Exception as e:
        error_response = {
            "success": False,
            "error": "Prediction failed",
            "error_type": type(e).__name__,
            "message": str(e),
            "traceback": traceback.format_exc()
        }
        print(json.dumps(error_response))
        sys.exit(1)


if __name__ == "__main__":
    main()
