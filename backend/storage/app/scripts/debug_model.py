#!/usr/bin/env python3
"""
Debug script to inspect the model.pth file structure
This will help us understand how your model is saved
"""

import torch
import sys

MODEL_PATH = sys.argv[1] if len(sys.argv) > 1 else '/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth'

print(f"Loading model from: {MODEL_PATH}\n")

# Load the model
checkpoint = torch.load(MODEL_PATH, map_location=torch.device('cpu'), weights_only=False)

print("=" * 60)
print("MODEL STRUCTURE ANALYSIS")
print("=" * 60)

print(f"\n1. Top-level type: {type(checkpoint)}")

if isinstance(checkpoint, dict):
    print(f"\n2. Dictionary keys: {list(checkpoint.keys())}")
    
    for key, value in checkpoint.items():
        print(f"\n3. Key '{key}':")
        print(f"   - Type: {type(value)}")
        
        if hasattr(value, 'shape'):
            print(f"   - Shape: {value.shape}")
        elif isinstance(value, dict):
            print(f"   - Sub-keys: {list(value.keys())}")
        elif hasattr(value, '__class__'):
            print(f"   - Class: {value.__class__.__name__}")
            
            # Check if it's a sklearn scaler
            if hasattr(value, 'feature_names_in_'):
                print(f"   - Feature names: {value.feature_names_in_}")
            if hasattr(value, 'data_min_'):
                print(f"   - Data min: {value.data_min_}")
            if hasattr(value, 'data_max_'):
                print(f"   - Data max: {value.data_max_}")
else:
    print(f"\n2. Model class: {checkpoint.__class__.__name__}")
    print(f"3. Model type: {type(checkpoint)}")

print("\n" + "=" * 60)
print("RECOMMENDED ACTION:")
print("=" * 60)

if isinstance(checkpoint, dict):
    if 'model' in checkpoint:
        print("\n✓ Found 'model' key - Use checkpoint['model']")
    if 'model_state_dict' in checkpoint:
        print("\n✓ Found 'model_state_dict' key - Need to reconstruct model architecture")
    if 'scaler' in checkpoint:
        print("\n✓ Found 'scaler' key - Can use saved scaler for normalization")
    
    print("\nTo use this model, you need to:")
    print("1. Extract the model from the checkpoint")
    print("2. Use the scaler if available")
    print("3. Make predictions with normalized inputs")
else:
    print("\n✓ Model is saved directly - Can use as-is")

print("\n" + "=" * 60)
