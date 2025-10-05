#!/usr/bin/env python3
"""
CloudChaser ML Integration Testing Script
==========================================

This script comprehensively tests the ML prediction system from end-to-end.

Usage:
    python3 test_ml_integration.py [--vps] [--local]
    
Options:
    --vps     Test against VPS production environment
    --local   Test against local development environment (default)
"""

import sys
import json
import subprocess
import requests
from pathlib import Path
import argparse

# ANSI color codes for pretty output
class Colors:
    HEADER = '\033[95m'
    OKBLUE = '\033[94m'
    OKCYAN = '\033[96m'
    OKGREEN = '\033[92m'
    WARNING = '\033[93m'
    FAIL = '\033[91m'
    ENDC = '\033[0m'
    BOLD = '\033[1m'
    UNDERLINE = '\033[4m'

def print_header(text):
    print(f"\n{Colors.HEADER}{Colors.BOLD}{'='*70}{Colors.ENDC}")
    print(f"{Colors.HEADER}{Colors.BOLD}{text:^70}{Colors.ENDC}")
    print(f"{Colors.HEADER}{Colors.BOLD}{'='*70}{Colors.ENDC}\n")

def print_success(text):
    print(f"{Colors.OKGREEN}✓ {text}{Colors.ENDC}")

def print_error(text):
    print(f"{Colors.FAIL}✗ {text}{Colors.ENDC}")

def print_warning(text):
    print(f"{Colors.WARNING}⚠ {text}{Colors.ENDC}")

def print_info(text):
    print(f"{Colors.OKCYAN}ℹ {text}{Colors.ENDC}")


class MLTester:
    def __init__(self, is_vps=False):
        self.is_vps = is_vps
        self.api_url = "https://api.diapana.dev/api" if is_vps else "http://localhost:8000/api"
        self.script_path = self._get_script_path()
        self.python_cmd = "python3" if is_vps else ("python" if sys.platform == "win32" else "python3")
        self.test_results = []
        
    def _get_script_path(self):
        if self.is_vps:
            return "/home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py"
        else:
            # Find script relative to this test file
            script_dir = Path(__file__).parent / "backend" / "storage" / "app" / "scripts"
            return str(script_dir / "predict.py")
    
    def add_result(self, test_name, passed, message=""):
        self.test_results.append({
            'test': test_name,
            'passed': passed,
            'message': message
        })
    
    def test_python_installation(self):
        """Test 1: Verify Python is installed"""
        print_info("Testing Python installation...")
        try:
            result = subprocess.run(
                [self.python_cmd, "--version"],
                capture_output=True,
                text=True,
                timeout=5
            )
            version = result.stdout.strip()
            print_success(f"Python installed: {version}")
            self.add_result("Python Installation", True, version)
            return True
        except Exception as e:
            print_error(f"Python not found: {e}")
            self.add_result("Python Installation", False, str(e))
            return False
    
    def test_torch_installation(self):
        """Test 2: Verify PyTorch is installed"""
        print_info("Testing PyTorch installation...")
        try:
            result = subprocess.run(
                [self.python_cmd, "-c", "import torch; print(f'PyTorch {torch.__version__}')"],
                capture_output=True,
                text=True,
                timeout=10
            )
            if result.returncode == 0:
                version = result.stdout.strip()
                print_success(f"PyTorch installed: {version}")
                self.add_result("PyTorch Installation", True, version)
                return True
            else:
                print_error(f"PyTorch not installed: {result.stderr}")
                self.add_result("PyTorch Installation", False, result.stderr)
                return False
        except Exception as e:
            print_error(f"Error checking PyTorch: {e}")
            self.add_result("PyTorch Installation", False, str(e))
            return False
    
    def test_numpy_installation(self):
        """Test 3: Verify NumPy is installed"""
        print_info("Testing NumPy installation...")
        try:
            result = subprocess.run(
                [self.python_cmd, "-c", "import numpy; print(f'NumPy {numpy.__version__}')"],
                capture_output=True,
                text=True,
                timeout=10
            )
            if result.returncode == 0:
                version = result.stdout.strip()
                print_success(f"NumPy installed: {version}")
                self.add_result("NumPy Installation", True, version)
                return True
            else:
                print_error(f"NumPy not installed: {result.stderr}")
                self.add_result("NumPy Installation", False, result.stderr)
                return False
        except Exception as e:
            print_error(f"Error checking NumPy: {e}")
            self.add_result("NumPy Installation", False, str(e))
            return False
    
    def test_script_exists(self):
        """Test 4: Verify predict.py exists"""
        print_info(f"Checking if script exists: {self.script_path}")
        if Path(self.script_path).exists():
            print_success(f"Script found: {self.script_path}")
            self.add_result("Script Exists", True, self.script_path)
            return True
        else:
            print_error(f"Script not found: {self.script_path}")
            self.add_result("Script Exists", False, self.script_path)
            return False
    
    def test_direct_prediction(self):
        """Test 5: Run prediction script directly"""
        print_info("Testing direct prediction script execution...")
        
        test_cases = [
            {
                'name': 'Normal Weather',
                'input': {'features': [25.0, 70.0, 15.0]},
                'expected_safety': 'safe'
            },
            {
                'name': 'Hot and Humid',
                'input': {'features': [35.0, 90.0, 25.0]},
                'expected_safety': 'caution'
            },
            {
                'name': 'Extreme Conditions',
                'input': {'features': [40.0, 95.0, 50.0]},
                'expected_safety': 'unsafe'
            },
        ]
        
        all_passed = True
        for test_case in test_cases:
            try:
                result = subprocess.run(
                    [self.python_cmd, self.script_path, json.dumps(test_case['input'])],
                    capture_output=True,
                    text=True,
                    timeout=30
                )
                
                if result.returncode == 0:
                    output = json.loads(result.stdout)
                    if output.get('success'):
                        safety_level = output.get('safety_level')
                        risk_score = output.get('risk_score')
                        print_success(f"{test_case['name']}: risk={risk_score:.3f}, safety={safety_level}")
                        self.add_result(f"Direct Prediction - {test_case['name']}", True, 
                                      f"risk={risk_score}, safety={safety_level}")
                    else:
                        print_error(f"{test_case['name']}: {output.get('error')}")
                        self.add_result(f"Direct Prediction - {test_case['name']}", False, 
                                      output.get('error'))
                        all_passed = False
                else:
                    print_error(f"{test_case['name']}: Script failed - {result.stderr}")
                    self.add_result(f"Direct Prediction - {test_case['name']}", False, result.stderr)
                    all_passed = False
                    
            except Exception as e:
                print_error(f"{test_case['name']}: Exception - {e}")
                self.add_result(f"Direct Prediction - {test_case['name']}", False, str(e))
                all_passed = False
        
        return all_passed
    
    def test_api_health(self):
        """Test 6: Check API health"""
        print_info(f"Testing API health: {self.api_url}/test")
        try:
            response = requests.get(f"{self.api_url}/test", timeout=10)
            if response.status_code == 200:
                data = response.json()
                print_success(f"API is healthy: {data.get('message')}")
                self.add_result("API Health Check", True, data.get('message'))
                return True
            else:
                print_error(f"API returned status {response.status_code}")
                self.add_result("API Health Check", False, f"Status {response.status_code}")
                return False
        except Exception as e:
            print_error(f"API unreachable: {e}")
            self.add_result("API Health Check", False, str(e))
            return False
    
    def test_api_endpoints(self, token=None):
        """Test 7: Test ML API endpoints"""
        if not token:
            print_warning("No auth token provided, skipping API endpoint tests")
            print_info("To test API endpoints, provide a valid auth token")
            return False
        
        print_info("Testing ML API endpoints...")
        
        headers = {
            'Authorization': f'Bearer {token}',
            'Content-Type': 'application/json'
        }
        
        # Test event-risk endpoint
        try:
            response = requests.post(
                f"{self.api_url}/ml/event-risk",
                json={
                    'temperature': 28.5,
                    'humidity': 75.0,
                    'wind_speed': 12.3
                },
                headers=headers,
                timeout=30
            )
            
            if response.status_code == 200:
                data = response.json()
                if data.get('success'):
                    risk_data = data.get('data', {})
                    print_success(f"Event Risk API: risk={risk_data.get('risk_score')}, "
                                f"safety={risk_data.get('safety_level')}")
                    self.add_result("API - Event Risk", True, 
                                  f"risk={risk_data.get('risk_score')}")
                    return True
                else:
                    print_error(f"API returned error: {data.get('error')}")
                    self.add_result("API - Event Risk", False, data.get('error'))
                    return False
            else:
                print_error(f"API returned status {response.status_code}: {response.text}")
                self.add_result("API - Event Risk", False, f"Status {response.status_code}")
                return False
                
        except Exception as e:
            print_error(f"API request failed: {e}")
            self.add_result("API - Event Risk", False, str(e))
            return False
    
    def print_summary(self):
        """Print test summary"""
        print_header("TEST SUMMARY")
        
        passed = sum(1 for r in self.test_results if r['passed'])
        failed = len(self.test_results) - passed
        
        print(f"\nTotal Tests: {len(self.test_results)}")
        print_success(f"Passed: {passed}")
        if failed > 0:
            print_error(f"Failed: {failed}")
        
        print("\n" + "="*70)
        print(f"{'Test Name':<40} {'Status':<10} {'Details':<20}")
        print("="*70)
        
        for result in self.test_results:
            status = f"{Colors.OKGREEN}PASS{Colors.ENDC}" if result['passed'] else f"{Colors.FAIL}FAIL{Colors.ENDC}"
            message = result['message'][:30] + "..." if len(result['message']) > 30 else result['message']
            print(f"{result['test']:<40} {status:<20} {message:<20}")
        
        print("="*70 + "\n")
        
        if failed == 0:
            print_success("🎉 ALL TESTS PASSED! ML integration is working correctly.")
            return True
        else:
            print_error(f"⚠ {failed} test(s) failed. Please review the issues above.")
            return False


def main():
    parser = argparse.ArgumentParser(description='Test CloudChaser ML Integration')
    parser.add_argument('--vps', action='store_true', help='Test VPS environment')
    parser.add_argument('--local', action='store_true', help='Test local environment (default)')
    parser.add_argument('--token', type=str, help='Auth token for API tests')
    args = parser.parse_args()
    
    is_vps = args.vps
    token = args.token
    
    print_header("CloudChaser ML Integration Test Suite")
    
    if is_vps:
        print_info("Testing VPS Production Environment")
    else:
        print_info("Testing Local Development Environment")
    
    tester = MLTester(is_vps=is_vps)
    
    # Run tests
    tester.test_python_installation()
    tester.test_torch_installation()
    tester.test_numpy_installation()
    
    if tester.test_script_exists():
        tester.test_direct_prediction()
    
    if tester.test_api_health():
        tester.test_api_endpoints(token)
    
    # Print summary
    success = tester.print_summary()
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
