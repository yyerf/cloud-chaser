# 🚀 Quick Start Guide - ML Integration

## 30-Second VPS Setup

```bash
# 1. Install dependencies
sudo apt update && sudo apt install python3 python3-pip -y
pip3 install torch numpy --index-url https://download.pytorch.org/whl/cpu

# 2. Upload files
# model.pth → /home/diapana-api/htdocs/api.diapana.dev/storage/app/models/
# predict.py → /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/

# 3. Set permissions
chmod 755 storage/app/scripts/predict.py
chmod 644 storage/app/models/model.pth

# 4. Test
python3 storage/app/scripts/predict.py '{"features": [25.0, 70.0, 15.0]}'

# 5. Deploy backend code and test API
```

## Quick Test Commands

### Test Python Script:
```bash
python3 storage/app/scripts/predict.py '{"features": [28.5, 75.0, 12.3]}'
```

### Test API:
```bash
curl -X POST https://api.diapana.dev/api/ml/event-risk \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"temperature": 28.5, "humidity": 75.0, "wind_speed": 12.3}'
```

### Run Automated Tests:
```bash
python3 test_ml_integration.py --vps --token YOUR_TOKEN
```

## Flutter Integration

```dart
import 'package:frontend/widgets/event_risk_widget.dart';

// Full widget
EventRiskWidget(
  temperature: 28.5,
  humidity: 75.0,
  windSpeed: 12.3,
)

// Compact badge
EventRiskWidget(
  temperature: 28.5,
  humidity: 75.0,
  windSpeed: 12.3,
  compact: true,
)
```

## VPS Paths

| File | Path |
|------|------|
| Model | `/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth` |
| Script | `/home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py` |
| Laravel Root | `/home/diapana-api/htdocs/api.diapana.dev/` |
| Logs | `/home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log` |

## Common Issues

| Problem | Fix |
|---------|-----|
| Model not found | Check file exists and path is correct |
| Python not found | `sudo apt install python3` |
| Torch not found | `pip3 install torch` |
| Permission denied | `chmod 755 predict.py` |
| API 503 error | Check logs: `tail -f storage/logs/laravel.log` |

## File Changes Summary

### Modified:
- ✏️ `backend/storage/app/scripts/predict.py` - Production-ready
- ✏️ `backend/app/Services/MLModelService.php` - Enhanced logging
- ✏️ `backend/routes/api.php` - Better error handling

### Created:
- ✨ `ML_SETUP_GUIDE.md` - Full documentation
- ✨ `test_ml_integration.py` - Testing script
- ✨ `frontend/lib/widgets/event_risk_widget.dart` - Risk widget
- ✨ `ML_INTEGRATION_SUMMARY.md` - Complete analysis

## Need Help?

1. Check `ML_SETUP_GUIDE.md` for detailed instructions
2. Review `ML_INTEGRATION_SUMMARY.md` for complete analysis
3. Run `test_ml_integration.py` for automated testing
4. Check Laravel logs for errors

## Status: ✅ Production Ready!
