# Grader.ai - AI-Powered Career Counselling Platform

A comprehensive, cross-platform AI-powered career guidance and counselling platform that helps users discover their ideal career path through advanced personality assessments and personalized AI recommendations.

## 🎯 Overview

Grader.ai is a full-stack career counselling platform consisting of:

1. **Flutter Mobile/Desktop App** (`grader_ai_flutter/`) - Native cross-platform application for iOS, Android, and Web
2. **Python FastAPI Backend** (`main.py`) - RESTful API backend with web interface

## ✨ Key Features

### 🧠 Comprehensive Career Assessment
- **Multi-Factor Personality Analysis**:
  - **RIASEC Model** (24 questions) - Discover your career interests across 6 dimensions
  - **Big Five Personality** (20 questions) - Understand your personality traits
  - **MBTI Type Indicator** - Cognitive preferences and decision-making style
  - **Klimov Interest Test** - Work environment preferences
  - **Skills & Experience Assessment** (6 questions) - Education, skills, salary expectations, work-life balance

### 🤖 AI-Powered Recommendations
- **Personalized Career Suggestions** powered by OpenAI GPT-4
- **Match Score System** - See how well each profession fits your profile (Excellent/Good/Fair)
- **Detailed Profession Cards** with:
  - Salary estimates
  - Required skills
  - Growth potential
  - Pros & cons
  - Career path progression
  - Next steps and resources

### 📊 Advanced Visualizations
- **Radar Charts** for RIASEC and Big Five scores
- **Progress Indicators** for individual traits
- **Profession Comparison Widget** - Compare multiple careers side-by-side
- **Interactive Results Dashboard**

### 👤 User Profile & Progress
- Save favorite professions
- Track assessment history
- View detailed profession information
- Monitor career journey progress

## 🏗️ Architecture

### Flutter Application

**Clean Architecture** with clear separation of concerns:

```
lib/
├── core/                    # Core business logic
│   ├── config/             # API configuration
│   ├── services/           # Business logic services
│   ├── di/                 # Dependency injection (GetIt)
│   └── models/             # Data models
├── features/               # Feature modules (Clean Architecture)
│   ├── career/             # Career guidance feature
│   │   ├── data/          # Data sources (API, local)
│   │   ├── domain/        # Use cases, entities
│   │   └── presentation/  # BLoC, UI
│   └── profile/            # User profile feature
├── presentation/           # UI layer
│   ├── pages/             # Screen implementations
│   └── widgets/           # Reusable UI components
└── shared/                 # Shared resources
    ├── themes/            # App styling
    └── widgets/           # Common widgets
```

**Technology Stack:**
- **State Management**: BLoC (flutter_bloc)
- **Dependency Injection**: GetIt
- **Networking**: Dio + Retrofit
- **Storage**: SharedPreferences, Hive
- **Charts**: fl_chart
- **Authentication**: Firebase Auth
- **Database**: Cloud Firestore
- **In-App Purchases**: Premium subscription support

### Python Backend

FastAPI-based RESTful API with web interface:

```
├── main.py                 # FastAPI backend with endpoints
├── frontend.html          # Web interface
└── requirements.txt       # Python dependencies
```

**Key Endpoints:**
- `GET /career-assessment-questions` - Get assessment questions
- `POST /career-guidance` - Get personalized career guidance
- `POST /assess` - Analyze career-related audio transcripts

## 🚀 Quick Start

### Backend Setup

1. **Install dependencies:**
```bash
pip install -r requirements.txt
```

2. **Set up environment variables:**
```bash
export OPENAI_API_KEY="your-openai-api-key"
export GOOGLE_APPLICATION_CREDENTIALS="path-to-google-credentials.json"
```

3. **Run the backend:**
```bash
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

4. **Access web interface:**
Open http://localhost:8000 in your browser

### Flutter App Setup

See detailed instructions in [`grader_ai_flutter/README.md`](grader_ai_flutter/README.md)

**Quick start:**
```bash
cd grader_ai_flutter
flutter pub get
flutter run
```

## 📱 Platform Support

- ✅ **iOS** - Full native support with TestFlight ready
- ✅ **Android** - Full native support
- ✅ **Web** - Progressive Web App
- ✅ **macOS** - Desktop application
- ✅ **Linux** - Desktop application
- ✅ **Windows** - Desktop application

## 🛠️ Development

### Project Structure

```
.
├── grader_ai_flutter/      # Flutter cross-platform app
├── main.py                 # FastAPI backend
├── frontend.html           # Web frontend
├── requirements.txt        # Python dependencies
└── README.md              # This file
```

### Code Quality

- ✅ **0 Critical Errors** - Project compiles without errors
- ✅ **Clean Architecture** - Proper separation of concerns
- ✅ **Modern Flutter Practices** - BLoC, dependency injection
- ✅ **Type Safety** - Strong typing throughout
- ✅ **Responsive UI** - Beautiful, modern interface

### Running Code Analysis

```bash
# Flutter
cd grader_ai_flutter
flutter analyze

# Python (if you have tools installed)
pylint main.py
```

## 🔧 Configuration

### Required API Keys

- **OPENAI_API_KEY** - For GPT-4 career analysis
- **GOOGLE_APPLICATION_CREDENTIALS** - Optional, for Speech-to-Text
- **Firebase Configuration** - For authentication and data storage (included in app)

### Environment Setup

See [`grader_ai_flutter/env.example`](grader_ai_flutter/env.example) for Flutter configuration.

## 📖 Usage

### For Users

1. **Sign up / Sign in** via Firebase Authentication
2. **Take Career Assessment** - Complete 5-phase comprehensive test
3. **View Results** - See visual analysis of your personality and interests
4. **Explore Recommendations** - Browse personalized career suggestions
5. **Save Favorites** - Save interesting professions for later
6. **Track Progress** - Monitor your career journey

### For Developers

See [`grader_ai_flutter/CONTRIBUTING.md`](grader_ai_flutter/CONTRIBUTING.md) for contribution guidelines.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](grader_ai_flutter/LICENSE) file for details.

## 🙏 Acknowledgments

- **OpenAI** - GPT-4 API for career analysis
- **Google Cloud** - Speech-to-Text and Firebase services
- **Flutter Team** - Cross-platform framework

## 📞 Support

For issues and questions:
- Check the troubleshooting sections in respective README files
- Review API setup documentation
- Open an issue on GitHub

---

**© 2025 Grader.ai - Powered by OpenAI GPT-4 and Google Cloud**
