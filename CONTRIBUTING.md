# Contributing to CloudChaser

Thank you for your interest in contributing to CloudChaser! This document provides guidelines for contributing to this private repository.

---

## 🔒 Access & Permissions

This is a **private repository**. Contributions are limited to authorized team members only.

### Authorized Contributors
- Core development team members
- NASA Space Apps Challenge 2025 team
- Explicitly invited collaborators

If you believe you should have access but don't, please contact: **admin@cloudchaser.app**

---

## 🌿 Branch Strategy

We follow a **Git Flow** workflow:

### Main Branches
- `main` - Production-ready code
- `develop` - Integration branch for features

### Supporting Branches
- `feature/*` - New features
- `bugfix/*` - Bug fixes
- `hotfix/*` - Urgent production fixes
- `release/*` - Release preparation

### Branch Naming Convention

```
feature/ai-date-suggestions
feature/weather-integration
bugfix/calendar-overflow
bugfix/confidence-scoring
hotfix/api-timeout
release/v1.0.0
```

---

## 🔄 Development Workflow

### 1. Create a Feature Branch

```bash
# Update develop branch
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/your-feature-name
```

### 2. Make Your Changes

- Write clean, readable code
- Follow the project's coding standards
- Add comments for complex logic
- Update documentation as needed

### 3. Test Your Changes

**Backend (Laravel):**
```bash
cd backend
php artisan test
```

**Frontend (Flutter):**
```bash
cd frontend
flutter test
```

### 4. Commit Your Changes

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```bash
git add .
git commit -m "feat: add confidence-based scoring system"
```

**Commit Types:**
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code formatting (no logic change)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks
- `perf:` - Performance improvements

**Examples:**
```
feat: implement AI date optimization algorithm
fix: resolve calendar render overflow issue
docs: update API documentation for weather endpoints
style: format weather_service.dart with dartfmt
refactor: extract risk calculation to separate service
test: add unit tests for ML model service
chore: update dependencies to latest versions
perf: optimize database queries with eager loading
```

### 5. Push Your Branch

```bash
git push origin feature/your-feature-name
```

### 6. Create a Pull Request

1. Go to GitHub repository
2. Click "New Pull Request"
3. Select `develop` as base branch
4. Select your feature branch as compare branch
5. Fill out PR template:
   - **Title:** Clear, descriptive summary
   - **Description:** What changed and why
   - **Testing:** How you tested the changes
   - **Screenshots:** If UI changes
   - **Related Issues:** Reference any issues

### 7. Code Review

- Wait for at least one approval
- Address review comments
- Make requested changes in new commits
- Re-request review when ready

### 8. Merge

Once approved:
- Squash and merge (for clean history)
- Delete feature branch after merge

---

## 📝 Coding Standards

### Backend (Laravel/PHP)

**PSR-12 Coding Standard:**
```php
<?php

namespace App\Services;

use App\Models\Weather;
use Illuminate\Support\Facades\Cache;

class WeatherService
{
    /**
     * Calculate risk score for given weather conditions.
     *
     * @param  array  $weather
     * @return float
     */
    public function calculateRisk(array $weather): float
    {
        $tempRisk = $this->getTemperatureRisk($weather['temperature']);
        $humidityRisk = $this->getHumidityRisk($weather['humidity']);
        
        return ($tempRisk + $humidityRisk) / 2;
    }
}
```

**Best Practices:**
- Use type hints for parameters and return types
- Write docblocks for all public methods
- Keep methods focused (Single Responsibility)
- Use dependency injection
- Follow Laravel naming conventions

### Frontend (Flutter/Dart)

**Effective Dart Guidelines:**
```dart
/// Calculates the confidence score based on risk level.
///
/// Returns a score between 10 and 95, where higher values
/// indicate better weather conditions for the activity.
int calculateConfidence(double risk) {
  final baseConfidence = (1.0 - risk) * 85 + 10;
  return baseConfidence.clamp(10.0, 95.0).round();
}

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    this.onTap,
  });

  final Weather weather;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(weather.condition),
        subtitle: Text('${weather.temperature}°C'),
        onTap: onTap,
      ),
    );
  }
}
```

**Best Practices:**
- Use `const` constructors where possible
- Extract widgets for reusability
- Use meaningful variable names
- Follow Flutter widget naming (e.g., `BuildContext context`)
- Format code with `dart format`

---

## 🧪 Testing Requirements

### Backend Tests

**Required:**
- Unit tests for services and models
- Feature tests for API endpoints
- Minimum 80% code coverage

```bash
# Run tests with coverage
php artisan test --coverage --min=80
```

### Frontend Tests

**Required:**
- Widget tests for UI components
- Unit tests for services and utilities
- Integration tests for critical flows

```bash
# Run tests with coverage
flutter test --coverage
```

---

## 📋 Pull Request Template

```markdown
## Description
Brief description of the changes

## Type of Change
- [ ] Bug fix (non-breaking change which fixes an issue)
- [ ] New feature (non-breaking change which adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] Documentation update

## How Has This Been Tested?
- [ ] Unit tests
- [ ] Integration tests
- [ ] Manual testing

## Checklist
- [ ] My code follows the style guidelines of this project
- [ ] I have performed a self-review of my own code
- [ ] I have commented my code, particularly in hard-to-understand areas
- [ ] I have made corresponding changes to the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix is effective or that my feature works
- [ ] New and existing unit tests pass locally with my changes

## Screenshots (if applicable)
Add screenshots to help explain your changes

## Related Issues
Fixes #(issue number)
```

---

## 🚀 Release Process

### 1. Version Numbering

We follow [Semantic Versioning](https://semver.org/):

```
MAJOR.MINOR.PATCH
```

- **MAJOR:** Incompatible API changes
- **MINOR:** New features (backward-compatible)
- **PATCH:** Bug fixes (backward-compatible)

### 2. Release Checklist

```bash
# Create release branch
git checkout -b release/v1.1.0 develop

# Update version numbers
# - backend/config/app.php
# - frontend/pubspec.yaml
# - package.json files

# Update CHANGELOG.md

# Run full test suite
cd backend && php artisan test
cd ../frontend && flutter test

# Commit changes
git commit -am "chore: bump version to 1.1.0"

# Merge to main
git checkout main
git merge --no-ff release/v1.1.0

# Tag the release
git tag -a v1.1.0 -m "Version 1.1.0"

# Push everything
git push origin main --tags

# Merge back to develop
git checkout develop
git merge --no-ff release/v1.1.0
git push origin develop

# Delete release branch
git branch -d release/v1.1.0
```

---

## 📞 Communication

### Channels

- **GitHub Issues:** Bug reports and feature requests
- **Pull Requests:** Code review and discussions
- **Team Email:** dev@cloudchaser.app
- **Slack/Discord:** Real-time team communication (if applicable)

### Reporting Bugs

Use GitHub Issues with this template:

```markdown
**Describe the bug**
A clear and concise description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

**Expected behavior**
A clear and concise description of what you expected to happen.

**Screenshots**
If applicable, add screenshots to help explain your problem.

**Environment:**
 - OS: [e.g. iOS, Android, Windows]
 - Browser [if web]: [e.g. chrome, safari]
 - Version [e.g. 1.0.0]

**Additional context**
Add any other context about the problem here.
```

---

## ⚖️ Code of Conduct

### Our Standards

- **Be respectful** - Respect differing viewpoints and experiences
- **Be collaborative** - Work together towards common goals
- **Be professional** - Maintain professionalism in all interactions
- **Be constructive** - Provide helpful feedback and suggestions

### Unacceptable Behavior

- Harassment or discriminatory language
- Personal attacks or insults
- Publishing others' private information
- Trolling or deliberately disruptive behavior

---

## 📚 Resources

- [Laravel Best Practices](https://github.com/alexeymezenin/laravel-best-practices)
- [Flutter Style Guide](https://github.com/flutter/flutter/wiki/Style-guide-for-Flutter-repo)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Semantic Versioning](https://semver.org/)

---

## 🙏 Thank You

Thank you for contributing to CloudChaser! Your efforts help make outdoor event planning smarter and more reliable for everyone.

---

**Questions?** Contact the team at dev@cloudchaser.app

**CloudChaser Team - NASA Space Apps Challenge 2025 Davao City** 🇵🇭
