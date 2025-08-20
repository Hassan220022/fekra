class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    
    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    
    if (value.length < 2) {
      return 'Name must be at least 2 characters long';
    }
    
    if (value.length > 50) {
      return 'Name must be less than 50 characters';
    }
    
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(value)) {
      return 'Name can only contain letters and spaces';
    }
    
    return null;
  }

  // Idea title validation
  static String? validateIdeaTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Title is required';
    }
    
    if (value.length < 3) {
      return 'Title must be at least 3 characters long';
    }
    
    if (value.length > 100) {
      return 'Title must be less than 100 characters';
    }
    
    return null;
  }

  // Transcript validation
  static String? validateTranscript(String? value) {
    if (value == null || value.isEmpty) {
      return 'Transcript cannot be empty';
    }
    
    if (value.length < 10) {
      return 'Transcript must be at least 10 characters long';
    }
    
    if (value.length > 10000) {
      return 'Transcript is too long (maximum 10,000 characters)';
    }
    
    return null;
  }

  // Category name validation
  static String? validateCategoryName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Category name is required';
    }
    
    if (value.length < 2) {
      return 'Category name must be at least 2 characters long';
    }
    
    if (value.length > 30) {
      return 'Category name must be less than 30 characters';
    }
    
    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$'
    );
    
    if (!urlRegex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }
    
    return null;
  }

  // Audio file validation
  static String? validateAudioFile(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return 'Audio file is required';
    }
    
    final supportedExtensions = ['mp3', 'wav', 'm4a', 'aac', 'ogg'];
    final extension = filePath.split('.').last.toLowerCase();
    
    if (!supportedExtensions.contains(extension)) {
      return 'Unsupported audio format. Please use: ${supportedExtensions.join(', ')}';
    }
    
    return null;
  }

  // File size validation (in bytes)
  static String? validateFileSize(int? sizeInBytes, int maxSizeInMB) {
    if (sizeInBytes == null) {
      return 'File size information is missing';
    }
    
    final maxSizeInBytes = maxSizeInMB * 1024 * 1024;
    
    if (sizeInBytes > maxSizeInBytes) {
      return 'File size must be less than ${maxSizeInMB}MB';
    }
    
    return null;
  }

  // Duration validation
  static String? validateRecordingDuration(Duration? duration, Duration maxDuration) {
    if (duration == null) {
      return 'Recording duration is required';
    }
    
    if (duration.inSeconds < 1) {
      return 'Recording must be at least 1 second long';
    }
    
    if (duration > maxDuration) {
      final maxMinutes = maxDuration.inMinutes;
      return 'Recording must be less than $maxMinutes minutes';
    }
    
    return null;
  }

  // Generic required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Generic length validation
  static String? validateLength(String? value, String fieldName, int minLength, int maxLength) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters long';
    }
    
    if (value.length > maxLength) {
      return '$fieldName must be less than $maxLength characters';
    }
    
    return null;
  }
}