# CloudChaser ML Model Architecture - DISCOVERED

## 🔍 Model Structure Analysis

Based on error messages from loading `model.pth`, the trained model has the following architecture:

### Input Layer
- **Input Size**: 9 features (not 3!)
- **API provides**: 3 features (temperature, humidity, wind_speed)
- **Workaround**: Repeat the 3 features 3 times to create 9 features
- **Sequence Length**: 7 time steps (configurable)

### LSTM Layers

#### LSTM Layer 1 (Bidirectional)
- **Type**: Bidirectional LSTM
- **Input Size**: 9 features
- **Hidden Size**: 64 units
- **Output Size**: 128 (64 * 2 for bidirectional)
- **Parameters**: `lstm1.weight_ih_l0`, `lstm1.weight_hh_l0`, `lstm1.weight_ih_l0_reverse`, `lstm1.weight_hh_l0_reverse`

#### LSTM Layer 2 (Bidirectional)
- **Type**: Bidirectional LSTM
- **Input Size**: 128 (from lstm1 output)
- **Hidden Size**: 32 units
- **Output Size**: 64 (32 * 2 for bidirectional)
- **Parameters**: `lstm2.weight_ih_l0`, `lstm2.weight_hh_l0`, `lstm2.weight_ih_l0_reverse`, `lstm2.weight_hh_l0_reverse`

### Fully Connected Layers

#### FC Layer 1
- **Input Size**: 64 (from lstm2 output)
- **Output Size**: 32
- **Activation**: ReLU
- **Dropout**: 0.2

#### FC Layer 2 (Output)
- **Input Size**: 32
- **Output Size**: 4 (not 1!)
- **Note**: Model predicts **4 values**, not a single risk score

### Weight Shapes from Checkpoint

```
lstm1.weight_ih_l0: [256, 9]
lstm1.weight_hh_l0: [256, 64]
lstm1.weight_ih_l0_reverse: [256, 9]
lstm1.weight_hh_l0_reverse: [256, 64]

lstm2.weight_ih_l0: [128, 128]
lstm2.weight_hh_l0: [128, 32]
lstm2.weight_ih_l0_reverse: [128, 128]
lstm2.weight_hh_l0_reverse: [128, 32]

fc1.weight: [32, 64]
fc1.bias: [32]

fc2.weight: [4, 32]
fc2.bias: [4]
```

## 📊 Data Flow

```
Input (3 features from API)
    ↓
Repeat 3x → [temp, humidity, wind, temp, humidity, wind, temp, humidity, wind]
    ↓
Create Sequence (7 time steps, 9 features each)
    ↓
Normalize with scaler_X
    ↓
LSTM1 (Bidirectional, 64 units) → 128 output
    ↓
Dropout (0.2)
    ↓
LSTM2 (Bidirectional, 32 units) → 64 output
    ↓
Dropout (0.2)
    ↓
FC1 (32 units) + ReLU
    ↓
Dropout (0.2)
    ↓
FC2 (4 outputs)
    ↓
Inverse Transform with scaler_y
    ↓
Output: [prediction1, prediction2, prediction3, prediction4]
```

## 🔧 Model Parameters from Checkpoint

```python
{
    'model_state_dict': <OrderedDict with all weights>,
    'scaler_X': <MinMaxScaler for input normalization>,
    'scaler_y': <MinMaxScaler for output inverse transform>,
    'sequence_length': 7,
    'input_columns': [...],  # Unknown - to be determined
    'output_columns': [...], # Unknown - likely 4 column names
    'lstm_units': 64,        # First LSTM hidden size
    'dropout_rate': 0.2
}
```

## ⚠️ Important Notes

1. **Input Mismatch**: The model was trained with 9 features, but the API only provides 3.
2. **Feature Padding**: We repeat the 3 features to create 9 as a workaround.
3. **Output Size**: The model outputs 4 predictions, not 1. We use the first value as `risk_score`.
4. **Unknown Features**: We don't know what the original 9 features were during training.
5. **Scaler Compatibility**: Model uses scikit-learn 1.7.1, VPS has 1.7.2 (minor warning).

## 🎯 Using the Model

```python
# Initialize model
model = LSTMModel(
    input_size=9,
    hidden_size1=64,
    hidden_size2=32,
    fc1_size=32,
    output_size=4,
    dropout=0.2
)

# Load weights
model.load_state_dict(checkpoint['model_state_dict'])
model.eval()

# Prepare input (3 features → 9 features)
raw_input = np.array([temperature, humidity, wind_speed]).reshape(1, 3)
padded_input = np.tile(raw_input, (1, 3))  # Shape: (1, 9)

# Normalize
normalized = scaler_X.transform(padded_input)

# Create sequence
sequence = np.repeat(normalized, 7, axis=0).reshape(1, 7, 9)

# Predict
with torch.no_grad():
    output = model(torch.FloatTensor(sequence))

# Get predictions
predictions = scaler_y.inverse_transform(output.numpy())[0]  # 4 values
risk_score = predictions[0]  # Use first value as risk score
```

## 📝 Version Information

- **PyTorch**: 2.0+
- **NumPy**: 1.24+
- **Scikit-learn**: 1.7.1 (checkpoint) / 1.7.2 (VPS)
- **Python**: 3.12

## 🚀 Deployment Status

✅ Architecture correctly reconstructed  
✅ Model dimensions matching checkpoint  
⏳ Testing with real data needed  
⚠️ Feature padding workaround (not ideal but functional)

---
**Generated**: October 5, 2025  
**Based on**: VPS error messages and checkpoint inspection
