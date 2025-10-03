/**
 * Java Basics - Understanding the Fundamentals
 * This file covers the core concepts you need to know
 */

// 1. CLASS DECLARATION
// Every Java program must have at least one class
// The class name must match the filename (01_Basics.java -> class 01_Basics)
public class Basics {
    
    // 2. MAIN METHOD - Entry point of the program
    // This is where execution begins when you run: java Basics
    public static void main(String[] args) {
        System.out.println("=== JAVA BASICS EXPLAINED ===\n");
        
        // 3. VARIABLES AND DATA TYPES
        explainVariables();
        
        // 4. OPERATORS
        explainOperators();
        
        // 5. CONTROL STRUCTURES
        explainControlStructures();
        
        // 6. METHODS
        explainMethods();
        
        // 7. ARRAYS
        explainArrays();
        
        // 8. STRING MANIPULATION
        explainStrings();
    }
    
    // 3. VARIABLES AND DATA TYPES
    public static void explainVariables() {
        System.out.println("--- VARIABLES AND DATA TYPES ---");
        
        // Primitive data types (store actual values)
        byte smallNumber = 127;           // 8-bit: -128 to 127
        short mediumNumber = 32767;       // 16-bit: -32,768 to 32,767
        int number = 2147483647;         // 32-bit: -2^31 to 2^31-1 (most common)
        long bigNumber = 9223372036854775807L; // 64-bit: -2^63 to 2^63-1
        
        float decimal = 3.14f;           // 32-bit floating point
        double preciseDecimal = 3.14159265359; // 64-bit floating point (more precise)
        
        char letter = 'A';               // Single character (16-bit Unicode)
        boolean isTrue = true;           // true or false
        
        // Reference data types (store references to objects)
        String text = "Hello World";     // String is a class, not primitive
        Integer wrapperInt = 42;         // Wrapper class for int
        
        System.out.println("byte: " + smallNumber);
        System.out.println("short: " + mediumNumber);
        System.out.println("int: " + number);
        System.out.println("long: " + bigNumber);
        System.out.println("float: " + decimal);
        System.out.println("double: " + preciseDecimal);
        System.out.println("char: " + letter);
        System.out.println("boolean: " + isTrue);
        System.out.println("String: " + text);
        System.out.println("Integer wrapper: " + wrapperInt);
        System.out.println();
    }
    
    // 4. OPERATORS
    public static void explainOperators() {
        System.out.println("--- OPERATORS ---");
        
        int a = 10;
        int b = 3;
        
        // Arithmetic operators
        System.out.println("Arithmetic Operators:");
        System.out.println("a = " + a + ", b = " + b);
        System.out.println("Addition: " + a + " + " + b + " = " + (a + b));
        System.out.println("Subtraction: " + a + " - " + b + " = " + (a - b));
        System.out.println("Multiplication: " + a + " * " + b + " = " + (a * b));
        System.out.println("Division: " + a + " / " + b + " = " + (a / b));
        System.out.println("Modulus (remainder): " + a + " % " + b + " = " + (a % b));
        
        // Increment/Decrement
        System.out.println("\nIncrement/Decrement:");
        int x = 5;
        System.out.println("Original x: " + x);
        System.out.println("x++ (post-increment): " + x++); // Use then increment
        System.out.println("After x++: " + x);
        System.out.println("++x (pre-increment): " + ++x); // Increment then use
        System.out.println("After ++x: " + x);
        
        // Comparison operators
        System.out.println("\nComparison Operators:");
        System.out.println("a == b: " + (a == b));     // Equal to
        System.out.println("a != b: " + (a != b));     // Not equal to
        System.out.println("a > b: " + (a > b));       // Greater than
        System.out.println("a < b: " + (a < b));       // Less than
        System.out.println("a >= b: " + (a >= b));     // Greater than or equal
        System.out.println("a <= b: " + (a <= b));     // Less than or equal
        
        // Logical operators
        System.out.println("\nLogical Operators:");
        boolean p = true;
        boolean q = false;
        System.out.println("p = " + p + ", q = " + q);
        System.out.println("p && q (AND): " + (p && q));     // Both must be true
        System.out.println("p || q (OR): " + (p || q));      // At least one true
        System.out.println("!p (NOT): " + (!p));             // Opposite of p
        System.out.println();
    }
    
    // 5. CONTROL STRUCTURES
    public static void explainControlStructures() {
        System.out.println("--- CONTROL STRUCTURES ---");
        
        // If-else statements
        System.out.println("If-Else Statements:");
        int score = 85;
        
        if (score >= 90) {
            System.out.println("Grade: A");
        } else if (score >= 80) {
            System.out.println("Grade: B");
        } else if (score >= 70) {
            System.out.println("Grade: C");
        } else {
            System.out.println("Grade: F");
        }
        
        // Switch statement
        System.out.println("\nSwitch Statement:");
        int day = 3;
        switch (day) {
            case 1:
                System.out.println("Monday");
                break;
            case 2:
                System.out.println("Tuesday");
                break;
            case 3:
                System.out.println("Wednesday");
                break;
            default:
                System.out.println("Other day");
        }
        
        // Loops
        System.out.println("\nLoops:");
        
        // For loop
        System.out.println("For loop (1 to 5):");
        for (int i = 1; i <= 5; i++) {
            System.out.print(i + " ");
        }
        System.out.println();
        
        // While loop
        System.out.println("While loop (countdown from 3):");
        int count = 3;
        while (count > 0) {
            System.out.print(count + " ");
            count--;
        }
        System.out.println();
        
        // Do-while loop
        System.out.println("Do-while loop (executes at least once):");
        int num = 1;
        do {
            System.out.print(num + " ");
            num++;
        } while (num <= 3);
        System.out.println("\n");
    }
    
    // 6. METHODS
    public static void explainMethods() {
        System.out.println("--- METHODS ---");
        
        // Method calls
        int result1 = add(5, 3);
        int result2 = multiply(4, 6);
        double result3 = divide(10.0, 2.0);
        
        System.out.println("add(5, 3) = " + result1);
        System.out.println("multiply(4, 6) = " + result2);
        System.out.println("divide(10.0, 2.0) = " + result3);
        
        // Method with no return value (void)
        printMessage("Hello from method!");
        
        // Method overloading (same name, different parameters)
        System.out.println("add(2, 3) = " + add(2, 3));
        System.out.println("add(2.5, 3.5) = " + add(2.5, 3.5));
        System.out.println("add(1, 2, 3) = " + add(1, 2, 3));
        System.out.println();
    }
    
    // Helper methods
    public static int add(int a, int b) {
        return a + b;
    }
    
    public static double add(double a, double b) {
        return a + b;
    }
    
    public static int add(int a, int b, int c) {
        return a + b + c;
    }
    
    public static int multiply(int a, int b) {
        return a * b;
    }
    
    public static double divide(double a, double b) {
        if (b != 0) {
            return a / b;
        } else {
            System.out.println("Error: Division by zero!");
            return 0;
        }
    }
    
    public static void printMessage(String message) {
        System.out.println("Message: " + message);
    }
    
    // 7. ARRAYS
    public static void explainArrays() {
        System.out.println("--- ARRAYS ---");
        
        // Array declaration and initialization
        int[] numbers = {1, 2, 3, 4, 5};
        String[] fruits = {"Apple", "Banana", "Orange"};
        
        // Accessing array elements (index starts at 0)
        System.out.println("First number: " + numbers[0]);
        System.out.println("Last fruit: " + fruits[fruits.length - 1]);
        
        // Array length
        System.out.println("Numbers array length: " + numbers.length);
        
        // Iterating through arrays
        System.out.println("Numbers array:");
        for (int i = 0; i < numbers.length; i++) {
            System.out.print(numbers[i] + " ");
        }
        System.out.println();
        
        // Enhanced for loop (for-each)
        System.out.println("Fruits array:");
        for (String fruit : fruits) {
            System.out.print(fruit + " ");
        }
        System.out.println();
        
        // Creating arrays with specific size
        int[] newArray = new int[3];
        newArray[0] = 10;
        newArray[1] = 20;
        newArray[2] = 30;
        
        System.out.println("New array:");
        for (int num : newArray) {
            System.out.print(num + " ");
        }
        System.out.println("\n");
    }
    
    // 8. STRING MANIPULATION
    public static void explainStrings() {
        System.out.println("--- STRING MANIPULATION ---");
        
        String text = "Hello World";
        
        // String methods
        System.out.println("Original text: " + text);
        System.out.println("Length: " + text.length());
        System.out.println("Uppercase: " + text.toUpperCase());
        System.out.println("Lowercase: " + text.toLowerCase());
        System.out.println("Contains 'World': " + text.contains("World"));
        System.out.println("Starts with 'Hello': " + text.startsWith("Hello"));
        System.out.println("Ends with 'World': " + text.endsWith("World"));
        
        // String concatenation
        String firstName = "John";
        String lastName = "Doe";
        String fullName = firstName + " " + lastName;
        System.out.println("Full name: " + fullName);
        
        // String formatting
        String formatted = String.format("Name: %s, Age: %d", "Alice", 25);
        System.out.println("Formatted: " + formatted);
        
        // String comparison
        String str1 = "Hello";
        String str2 = "Hello";
        String str3 = new String("Hello");
        
        System.out.println("str1 == str2: " + (str1 == str2));           // Reference comparison
        System.out.println("str1.equals(str2): " + str1.equals(str2));   // Content comparison
        System.out.println("str1 == str3: " + (str1 == str3));           // Different objects
        System.out.println("str1.equals(str3): " + str1.equals(str3));   // Same content
        
        System.out.println("\n=== END OF BASICS ===");
    }
}
