import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class CareerGuidanceService {
  static const String _baseUrl = 'https://api.openai.com/v1';
  static const String _model = 'gpt-4';

  Future<Map<String, dynamic>> analyzeCareerProfile({
    required Map<String, double> riasecScores,
    required Map<String, double> bigFiveScores,
    required String mbtiType,
    required String klimovType,
    Map<String, dynamic>? skillsExperience,
  }) async {
    try {
      final prompt = _buildAnalysisPrompt(
        riasecScores: riasecScores,
        bigFiveScores: bigFiveScores,
        mbtiType: mbtiType,
        klimovType: klimovType,
        skillsExperience: skillsExperience ?? {},
      );

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiConfig.openAiApiKey}',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional career counselor with expertise in RIASEC, Big Five, MBTI, and Klimov models. Provide detailed career analysis and recommendations based on assessment results.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 2000,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return _parseOpenAIResponse(content);
      } else {
        throw Exception('API request failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error in career guidance service: $e');
      // Fallback to mock data if API fails
      return _generateMockRecommendations(
        riasecScores: riasecScores,
        bigFiveScores: bigFiveScores,
        mbtiType: mbtiType,
        klimovType: klimovType,
        skillsExperience: skillsExperience ?? {},
      );
    }
  }

  String _buildAnalysisPrompt({
    required Map<String, double> riasecScores,
    required Map<String, double> bigFiveScores,
    required String mbtiType,
    required String klimovType,
    required Map<String, dynamic> skillsExperience,
  }) {
    final topRiasec = _getTopRiasecCodes(riasecScores);
    
    return '''
Analyze this career assessment profile and provide detailed recommendations:

RIASEC Scores (0-100):
${riasecScores.entries.map((e) => '${_getRiasecLabel(e.key)}: ${e.value.toInt()}%').join('\n')}

Top RIASEC Code: $topRiasec

Big Five Personality (0-100):
${bigFiveScores.entries.map((e) => '${_getBigFiveLabel(e.key)}: ${e.value.toInt()}%').join('\n')}

MBTI Type: $mbtiType
Klimov Type: $klimovType

Skills & Experience:
${skillsExperience.entries.map((e) => '${e.key.replaceAll('_', ' ').toUpperCase()}: ${e.value}').join('\n')}

Please provide:
1. Top 3-5 career recommendations with match percentages (considering their skills, experience, and preferences). Match percentages should be realistic (70-95%)
2. Required skills for each career (based on their current skills and what they need to learn)
3. Education requirements (considering their current education level)
4. Salary ranges (based on their experience level and expectations)
5. Pros and cons (tailored to their personality and preferences)
6. Career development insights (personalized based on their background)
7. Next steps (actionable steps considering their current situation)

IMPORTANT: Consider their skills, experience, education level, and preferences when making recommendations. Adjust recommendations to match their current capabilities and realistic career progression.

Format the response as JSON with this structure:
{
  "topRiasecCode": "$topRiasec",
  "riasecInterpretation": "Brief explanation of the top RIASEC code",
  "personalityInsights": "Analysis of Big Five traits for career success",
  "recommendations": [
    {
      "profession": "Job title",
      "description": "Brief description",
      "matchScore": 85.0,
      "requiredSkills": ["skill1", "skill2"],
      "educationLevel": "Bachelor's Degree",
      "salaryRange": r"\$50,000 - \$90,000",
      "pros": ["pro1", "pro2"],
      "cons": ["con1", "con2"]
    }
  ],
  "insights": [
    {
      "title": "Insight title",
      "description": "Insight description"
    }
  ],
  "nextSteps": [
    {
      "number": "1",
      "title": "Step title",
      "description": "Step description"
    }
  ]
}
''';
  }

  String _getTopRiasecCodes(Map<String, double> scores) {
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.take(3).map((e) => e.key).join('');
  }

  String _getRiasecLabel(String code) {
    switch (code) {
      case 'R': return 'Realistic';
      case 'I': return 'Investigative';
      case 'A': return 'Artistic';
      case 'S': return 'Social';
      case 'E': return 'Enterprising';
      case 'C': return 'Conventional';
      default: return code;
    }
  }

  String _getBigFiveLabel(String code) {
    switch (code) {
      case 'O': return 'Openness';
      case 'C': return 'Conscientiousness';
      case 'E': return 'Extraversion';
      case 'A': return 'Agreeableness';
      case 'N': return 'Neuroticism';
      default: return code;
    }
  }

  Map<String, dynamic> _parseOpenAIResponse(String content) {
    try {
      // Try to extract JSON from the response
      final jsonStart = content.indexOf('{');
      final jsonEnd = content.lastIndexOf('}') + 1;
      
      if (jsonStart != -1 && jsonEnd != -1) {
        final jsonContent = content.substring(jsonStart, jsonEnd);
        return jsonDecode(jsonContent);
      }
      
      // If no JSON found, return mock data
      throw Exception('No JSON found in response');
    } catch (e) {
      print('Failed to parse OpenAI response: $e');
      return _generateMockRecommendations(
        riasecScores: {},
        bigFiveScores: {},
        mbtiType: '',
        klimovType: '',
        skillsExperience: {},
      );
    }
  }

  Map<String, dynamic> _generateMockRecommendations({
    required Map<String, double> riasecScores,
    required Map<String, double> bigFiveScores,
    required String mbtiType,
    required String klimovType,
    required Map<String, dynamic> skillsExperience,
  }) {
    final topRiasec = _getTopRiasecCodes(riasecScores);
    final education = skillsExperience['education'] ?? 'Bachelor\'s Degree';
    final experience = skillsExperience['experience'] ?? '1-2 years';
    final workEnv = skillsExperience['work_environment'] ?? 'Flexible';
    
    // Adjust recommendations based on skills and experience
    final hasProgramming = (skillsExperience['technical_skills'] ?? '').toString().contains('Programming');
    final hasDesign = (skillsExperience['technical_skills'] ?? '').toString().contains('Design');
    final hasMarketing = (skillsExperience['technical_skills'] ?? '').toString().contains('Marketing');
    
    // Build personalized recommendations
    List<Map<String, dynamic>> recommendations = [];
    
    if (hasProgramming || topRiasec.contains('I')) {
      recommendations.add({
        'profession': 'Software Engineer',
        'description': 'Develop innovative software solutions and applications',
        'matchScore': _calculateMatchScore(87.0, experience, education),
        'requiredSkills': _getSkillsForExperience(['Programming', 'Problem Solving', 'Analytical Thinking', 'Teamwork'], experience),
        'educationLevel': education,
        'salaryRange': _getSalaryForExperience(r'\$60,000 - \$130,000', experience),
        'pros': ['High demand', 'Excellent salary', 'Creative work', workEnv == 'Remote' ? 'Remote-friendly' : 'Flexible options'],
        'cons': ['Long hours', 'Constant learning', 'High pressure'],
      });
    }
    
    if (topRiasec.contains('I') || topRiasec.contains('A')) {
      recommendations.add({
        'profession': 'Data Scientist',
        'description': 'Analyze complex data to drive business decisions',
        'matchScore': _calculateMatchScore(84.0, experience, education),
        'requiredSkills': _getSkillsForExperience(['Statistics', 'Machine Learning', 'Python/R', 'Business Acumen'], experience),
        'educationLevel': education == 'High School' ? 'Bachelor\'s Degree' : education,
        'salaryRange': _getSalaryForExperience(r'\$70,000 - \$140,000', experience),
        'pros': ['High impact', 'Growing field', 'Intellectual challenge'],
        'cons': ['Complex work', 'High expectations', 'Rapid changes'],
      });
    }
    
    if (topRiasec.contains('E') || topRiasec.contains('S')) {
      recommendations.add({
        'profession': 'Product Manager',
        'description': 'Lead product development and strategy',
        'matchScore': _calculateMatchScore(82.0, experience, education),
        'requiredSkills': _getSkillsForExperience(['Leadership', 'Communication', 'Strategic Thinking', 'User Research'], experience),
        'educationLevel': education,
        'salaryRange': _getSalaryForExperience(r'\$65,000 - \$120,000', experience),
        'pros': ['Leadership role', 'High visibility', 'Creative control'],
        'cons': ['High responsibility', 'Stressful', 'Many stakeholders'],
      });
    }
    
    if (hasDesign || topRiasec.contains('A')) {
      recommendations.add({
        'profession': 'UX/UI Designer',
        'description': 'Create intuitive and beautiful user experiences',
        'matchScore': _calculateMatchScore(79.0, experience, education),
        'requiredSkills': _getSkillsForExperience(['Design Thinking', 'Prototyping', 'User Research', 'Figma'], experience),
        'educationLevel': education,
        'salaryRange': _getSalaryForExperience(r'\$50,000 - \$110,000', experience),
        'pros': ['Creative work', 'User impact', 'Growing field', 'Portfolio-based'],
        'cons': ['Subjective feedback', 'Tight deadlines', 'Constant iteration'],
      });
    }
    
    if (hasMarketing || topRiasec.contains('E')) {
      recommendations.add({
        'profession': 'Digital Marketing Specialist',
        'description': 'Drive growth through digital channels and campaigns',
        'matchScore': _calculateMatchScore(76.0, experience, education),
        'requiredSkills': _getSkillsForExperience(['SEO', 'Social Media', 'Analytics', 'Content Creation'], experience),
        'educationLevel': education,
        'salaryRange': _getSalaryForExperience(r'\$45,000 - \$90,000', experience),
        'pros': ['Creative campaigns', 'Measurable results', 'Diverse channels'],
        'cons': ['Algorithm changes', 'Constant adaptation needed'],
      });
    }
    
    // Ensure at least 3 recommendations
    if (recommendations.length < 3) {
      recommendations.addAll([
        {
          'profession': 'Business Analyst',
          'description': 'Bridge business needs with technical solutions',
          'matchScore': _calculateMatchScore(75.0, experience, education),
          'requiredSkills': _getSkillsForExperience(['Analytics', 'Communication', 'Problem Solving'], experience),
          'educationLevel': education,
          'salaryRange': _getSalaryForExperience(r'\$55,000 - \$100,000', experience),
          'pros': ['Good balance', 'Stable career', 'Various industries'],
          'cons': ['May be less technical', 'Requires domain knowledge'],
        },
      ]);
    }
    
    return {
      'topRiasecCode': topRiasec.isNotEmpty ? topRiasec : 'IRE',
      'riasecInterpretation': 'Your profile shows strong ${_getTopTrait(riasecScores)} patterns, making you well-suited for ${_getCareerType(topRiasec)} careers.',
      'personalityInsights': _getPersonalizedInsights(bigFiveScores, skillsExperience),
      'recommendations': recommendations.take(5).toList(),
      'insights': [
        {
          'title': 'Technical Foundation',
          'description': 'Focus on building strong technical skills in your chosen field.',
        },
        {
          'title': 'Soft Skills Development',
          'description': 'Continue developing communication and leadership abilities.',
        },
        {
          'title': 'Continuous Learning',
          'description': 'Stay updated with industry trends and new technologies.',
        },
      ],
      'nextSteps': [
        {
          'number': '1',
          'title': 'Research Careers',
          'description': 'Learn more about the recommended professions and their requirements.',
        },
        {
          'number': '2',
          'title': 'Network',
          'description': 'Connect with professionals in your target field for guidance.',
        },
        {
          'number': '3',
          'title': 'Take Action',
          'description': 'Start working towards your career goals with concrete steps.',
        },
      ],
    };
  }

  double _calculateMatchScore(double baseScore, dynamic experience, dynamic education) {
    double adjustment = 0.0;
    
    // Adjust based on experience
    if (experience != null) {
      if (experience.toString().contains('10+')) adjustment += 5;
      else if (experience.toString().contains('5-10')) adjustment += 3;
      else if (experience.toString().contains('3-5')) adjustment += 1;
      else if (experience.toString().contains('No experience')) adjustment -= 5;
    }
    
    // Adjust based on education
    if (education != null) {
      if (education.toString().contains('PhD') || education.toString().contains('Master')) adjustment += 3;
      else if (education.toString().contains('High School')) adjustment -= 3;
    }
    
    return (baseScore + adjustment).clamp(65.0, 95.0);
  }

  List<String> _getSkillsForExperience(List<String> baseSkills, dynamic experience) {
    final skills = List<String>.from(baseSkills);
    if (experience != null && experience.toString().contains('No experience')) {
      skills.insert(0, 'Entry-level friendly');
      skills.insert(1, 'On-the-job training');
    }
    return skills;
  }

  String _getSalaryForExperience(String baseRange, dynamic experience) {
    if (experience == null) return baseRange;
    
    final exp = experience.toString();
    if (exp.contains('No experience') || exp.contains('1-2')) {
      return baseRange.replaceAll(RegExp(r'\$[\d,]+'), '\$30,000').replaceAll(RegExp(r'- \$[\d,]+'), ' - \$60,000');
    } else if (exp.contains('10+')) {
      return baseRange.replaceAll(RegExp(r'\$[\d,]+'), '\$100,000').replaceAll(RegExp(r'- \$[\d,]+'), ' - \$200,000');
    }
    return baseRange;
  }

  String _getTopTrait(Map<String, double> scores) {
    if (scores.isEmpty) return 'balanced';
    final sorted = scores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    switch (sorted.first.key) {
      case 'R': return 'practical and hands-on';
      case 'I': return 'analytical and investigative';
      case 'A': return 'creative and artistic';
      case 'S': return 'social and helping-oriented';
      case 'E': return 'enterprising and leadership-focused';
      case 'C': return 'conventional and organized';
      default: return 'balanced';
    }
  }

  String _getCareerType(String code) {
    if (code.contains('I')) return 'research and analytical';
    if (code.contains('A')) return 'creative and artistic';
    if (code.contains('E')) return 'business and leadership';
    if (code.contains('S')) return 'helping and social';
    return 'diverse';
  }

  String _getPersonalizedInsights(Map<String, double> bigFive, Map<String, dynamic> skills) {
    final insights = <String>[];
    
    if (bigFive['C'] != null && bigFive['C']! > 70) {
      insights.add('Your high conscientiousness suggests you thrive in structured environments with clear goals.');
    }
    
    if (bigFive['O'] != null && bigFive['O']! > 70) {
      insights.add('Your openness to experience makes you adaptable to new technologies and creative solutions.');
    }
    
    if (skills['work_environment'] != null) {
      final env = skills['work_environment'].toString();
      if (env.contains('Remote')) {
        insights.add('Your preference for remote work opens up opportunities in tech and digital-first companies.');
      }
    }
    
    return insights.isEmpty 
        ? 'Your balanced personality traits suggest adaptability and strong interpersonal skills, valuable in collaborative work environments.'
        : insights.join(' ');
  }
}
