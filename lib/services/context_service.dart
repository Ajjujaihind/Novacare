class ContextService {
  static Map<String, dynamic> extractMedicalContext({required String message}) {
    final Map<String, dynamic> context = {};

    final lowerMessage = message.toLowerCase();

    final ageRegex = RegExp(r'\b(\d{1,3})\s*years\b', caseSensitive: false);
    final ageMatch = ageRegex.firstMatch(message);
    if (ageMatch != null) {
      context['age'] = ageMatch.group(1);
    } else if (lowerMessage.contains('allergies')) {
      context['allergies'] = "allergies";
    } else if (lowerMessage.contains('medications')) {
      context['medications'] = "medications";
    } else if (lowerMessage.contains('conditions')) {
      context['conditions'] = "conditions";
    } else if (lowerMessage.contains('symptoms')) {
      context['symptoms'] = "symptoms";
    } else if (lowerMessage.contains('sex')) {
      context['sex'] = "sex";
    } else if (lowerMessage.contains('gender')) {
      context['gender'] = "gender";
    } else if (lowerMessage.contains('male')) {
      context['male'] = "male";
    } else if (lowerMessage.contains('female')) {
      context['female'] = "female";
    } else if (lowerMessage.contains('transgender')) {
      context['transgender'] = "transgender";
    } else if (lowerMessage.contains('other')) {
      context['other'] = "other";
    } else if (lowerMessage.contains('height')) {
      context['height'] = "height";
    } else if (lowerMessage.contains('weight')) {
      context['weight'] = "weight";
    } else if (lowerMessage.contains('blood pressure')) {
      context['blood pressure'] = "blood pressure";
    } else if (lowerMessage.contains('cholesterol')) {
      context['cholesterol'] = "cholesterol";
    } else if (lowerMessage.contains('diabetes')) {
      context['diabetes'] = "diabetes";
    } else if (lowerMessage.contains('heart disease')) {
      context['heart disease'] = "heart disease";
    } else if (lowerMessage.contains('cancer')) {
      context['cancer'] = "cancer";
    } else if (lowerMessage.contains('asthma')) {
      context['asthma'] = "asthma";
    } else if (lowerMessage.contains('copd')) {
      context['copd'] = "copd";
    } else if (lowerMessage.contains('kidney disease')) {
      context['kidney disease'] = "kidney disease";
    } else if (lowerMessage.contains('liver disease')) {
      context['liver disease'] = "liver disease";
    } else if (lowerMessage.contains('thyroid disease')) {
      context['thyroid disease'] = "thyroid disease";
    } else if (lowerMessage.contains('arthritis')) {
      context['arthritis'] = "arthritis";
    } else if (lowerMessage.contains('osteoporosis')) {
      context['osteoporosis'] = "osteoporosis";
    } else if (lowerMessage.contains('anxiety')) {
      context['anxiety'] = "anxiety";
    } else if (lowerMessage.contains('depression')) {
      context['depression'] = "depression";
    } else if (lowerMessage.contains('bipolar disorder')) {
      context['bipolar disorder'] = "bipolar disorder";
    } else if (lowerMessage.contains('schizophrenia')) {
      context['schizophrenia'] = "schizophrenia";
    } else if (lowerMessage.contains('autism')) {
      context['autism'] = "autism";
    } else if (lowerMessage.contains('down syndrome')) {
      context['down syndrome'] = "down syndrome";
    } else if (lowerMessage.contains('cerebral palsy')) {
      context['cerebral palsy'] = "cerebral palsy";
    } else if (lowerMessage.contains('multiple sclerosis')) {
      context['multiple sclerosis'] = "multiple sclerosis";
    } else if (lowerMessage.contains('parkinson’s disease')) {
      context['parkinson’s disease'] = "parkinson’s disease";
    } else if (lowerMessage.contains('alzheimer’s disease')) {
      context['alzheimer’s disease'] = "alzheimer’s disease";
    } else if (lowerMessage.contains('dementia')) {
      context['dementia'] = "dementia";
    } else if (lowerMessage.contains('stroke')) {
      context['stroke'] = "stroke";
    } else if (lowerMessage.contains('heart attack')) {
      context['heart attack'] = "heart attack";
    } else if (lowerMessage.contains('heart failure')) {
      context['heart failure'] = "heart failure";
    } else if (lowerMessage.contains('heart murmur')) {
      context['heart murmur'] = "heart murmur";
    } else if (lowerMessage.contains('arrhythmia')) {
      context['arrhythmia'] = "arrhythmia";
    } 
  

    return context;
  }

static  Map<String, dynamic> mergeContext({
    required Map<String, dynamic> existingContext,
    required Map<String, dynamic> newContext,
  }) {
    newContext.forEach((key, value) {
      if (value != null) {
        existingContext[key] = value;
      }
    });
    return existingContext;
  }
}
