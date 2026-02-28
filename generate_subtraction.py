import random

def generate_subtraction_problems(total_count=975):
    problems = []
    
    # We want a mix similar to addition:
    # 1 digit (approx 75)
    # 2 digits (approx 150)
    # 3 digits (approx 225)
    # 4 digits (approx 225)
    # 5 digits (approx 175)
    # 6 digits (approx 125)
    
    counts = [75, 150, 225, 225, 175, 125]
    digits = [1, 2, 3, 4, 5, 6]
    
    for digit, count in zip(digits, counts):
        for _ in range(count):
            # Generate a and b such that a - b >= 0 (usually)
            # For educational purposes, usually top number is larger or equal.
            
            min_val = 10**(digit-1)
            max_val = 10**digit - 1
            
            if digit == 1:
                min_val = 1 # Avoid 0-0 mostly?
            
            a = random.randint(min_val, max_val)
            b = random.randint(min_val, a) # Ensure result is positive
            
            result = a - b
            problems.append((a, b, result))
            
    # Fill remaining if any mismatch due to rounding logic above
    while len(problems) < total_count:
        a = random.randint(1000, 9999)
        b = random.randint(100, a)
        problems.append((a, b, a - b))
        
    return problems[:total_count]


problems = generate_subtraction_problems()

# Organize into lessons (20 questions each)
QUESTIONS_PER_LESSON = 20
total_lessons = (len(problems) + QUESTIONS_PER_LESSON - 1) // QUESTIONS_PER_LESSON

# Generate Dart file
output = """import 'datos_ejercicios.dart'; // Import for EjercicioModelo

// 975 subtraction questions organized into lessons (20 questions each)
final Map<int, List<EjercicioModelo>> repositorioResta = {
"""

ex_id = 1
for lesson_num in range(1, total_lessons + 1):
    start_idx = (lesson_num - 1) * QUESTIONS_PER_LESSON
    end_idx = start_idx + QUESTIONS_PER_LESSON
    
    # 3-digit questions start roughly after index 225
    is_mc_lesson = start_idx >= 225 
    
    output += f"  // Lesson {lesson_num}\n"
    output += f"  {lesson_num}: [\n"
    
    for i in range(start_idx, end_idx):
        if i < len(problems):
            a, b, result = problems[i]
            mc_flag = "true" if is_mc_lesson else "false"
            output += f"    const EjercicioModelo(id: {ex_id}, a: {a}, b: {b}, resultado: {result}, isMultipleChoice: {mc_flag}),\n"
            ex_id += 1
    
    output += "  ],\n"

output += "};\n"

# Write to file
with open('lib/datos_resta.dart', 'w', encoding='utf-8') as f:
    f.write(output)

print(f"Generated lib/datos_resta.dart with {len(problems)} subtraction questions!")
