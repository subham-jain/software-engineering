/**
 * Advanced Java Concepts
 * This file covers collections, exceptions, generics, lambda expressions, and file I/O
 */

import java.util.*;
import java.io.*;
import java.nio.file.*;
import java.util.stream.Collectors;

// 1. GENERICS - Type-safe collections and methods
class Box<T> {
    private T content;
    
    public Box(T content) {
        this.content = content;
    }
    
    public T getContent() {
        return content;
    }
    
    public void setContent(T content) {
        this.content = content;
    }
    
    public void display() {
        System.out.println("Box contains: " + content + " of type " + content.getClass().getSimpleName());
    }
}

// Generic method
class GenericUtils {
    public static <T> void printArray(T[] array) {
        for (T item : array) {
            System.out.print(item + " ");
        }
        System.out.println();
    }
    
    // Bounded generic - T must extend Number
    public static <T extends Number> double sum(T[] numbers) {
        double sum = 0.0;
        for (T number : numbers) {
            sum += number.doubleValue();
        }
        return sum;
    }
}

// 2. COLLECTIONS FRAMEWORK
class CollectionsDemo {
    public static void demonstrateCollections() {
        System.out.println("--- COLLECTIONS FRAMEWORK ---");
        
        // List - ordered collection with duplicates allowed
        List<String> names = new ArrayList<>();
        names.add("Alice");
        names.add("Bob");
        names.add("Charlie");
        names.add("Alice"); // Duplicates allowed
        
        System.out.println("ArrayList: " + names);
        System.out.println("Size: " + names.size());
        System.out.println("Contains 'Bob': " + names.contains("Bob"));
        
        // Set - no duplicates
        Set<String> uniqueNames = new HashSet<>(names);
        System.out.println("HashSet (no duplicates): " + uniqueNames);
        
        // TreeSet - sorted set
        Set<String> sortedNames = new TreeSet<>(names);
        System.out.println("TreeSet (sorted): " + sortedNames);
        
        // Map - key-value pairs
        Map<String, Integer> ages = new HashMap<>();
        ages.put("Alice", 25);
        ages.put("Bob", 30);
        ages.put("Charlie", 35);
        
        System.out.println("HashMap: " + ages);
        System.out.println("Alice's age: " + ages.get("Alice"));
        
        // Iterating through collections
        System.out.println("\nIterating through collections:");
        
        // List iteration
        System.out.println("Names (for-each):");
        for (String name : names) {
            System.out.print(name + " ");
        }
        System.out.println();
        
        // Map iteration
        System.out.println("Ages (key-value pairs):");
        for (Map.Entry<String, Integer> entry : ages.entrySet()) {
            System.out.println(entry.getKey() + " is " + entry.getValue() + " years old");
        }
        
        // Using Iterator
        System.out.println("Names (Iterator):");
        Iterator<String> iterator = names.iterator();
        while (iterator.hasNext()) {
            System.out.print(iterator.next() + " ");
        }
        System.out.println("\n");
    }
}

// 3. EXCEPTION HANDLING
class ExceptionDemo {
    public static void demonstrateExceptions() {
        System.out.println("--- EXCEPTION HANDLING ---");
        
        // Try-catch with specific exception
        try {
            int result = divide(10, 0);
            System.out.println("Result: " + result);
        } catch (ArithmeticException e) {
            System.out.println("Caught ArithmeticException: " + e.getMessage());
        }
        
        // Try-catch with multiple catch blocks
        try {
            String text = null;
            System.out.println("Text length: " + text.length());
        } catch (NullPointerException e) {
            System.out.println("Caught NullPointerException: " + e.getMessage());
        } catch (Exception e) {
            System.out.println("Caught general Exception: " + e.getMessage());
        }
        
        // Try-with-resources (automatic resource management)
        try (Scanner scanner = new Scanner("Hello World")) {
            while (scanner.hasNext()) {
                System.out.print(scanner.next() + " ");
            }
            System.out.println();
        } catch (Exception e) {
            System.out.println("Error reading: " + e.getMessage());
        }
        
        // Custom exception
        try {
            validateAge(-5);
        } catch (InvalidAgeException e) {
            System.out.println("Caught custom exception: " + e.getMessage());
        }
        
        System.out.println();
    }
    
    private static int divide(int a, int b) throws ArithmeticException {
        if (b == 0) {
            throw new ArithmeticException("Division by zero");
        }
        return a / b;
    }
    
    private static void validateAge(int age) throws InvalidAgeException {
        if (age < 0) {
            throw new InvalidAgeException("Age cannot be negative: " + age);
        }
        System.out.println("Valid age: " + age);
    }
}

// Custom exception class
class InvalidAgeException extends Exception {
    public InvalidAgeException(String message) {
        super(message);
    }
}

// 4. LAMBDA EXPRESSIONS AND FUNCTIONAL INTERFACES
@FunctionalInterface
interface MathOperation {
    int operate(int a, int b);
}

@FunctionalInterface
interface StringProcessor {
    String process(String input);
}

class LambdaDemo {
    public static void demonstrateLambdas() {
        System.out.println("--- LAMBDA EXPRESSIONS ---");
        
        // Lambda expressions
        MathOperation addition = (a, b) -> a + b;
        MathOperation multiplication = (a, b) -> a * b;
        MathOperation subtraction = (a, b) -> a - b;
        
        System.out.println("10 + 5 = " + addition.operate(10, 5));
        System.out.println("10 * 5 = " + multiplication.operate(10, 5));
        System.out.println("10 - 5 = " + subtraction.operate(10, 5));
        
        // Lambda with collections
        List<String> fruits = Arrays.asList("Apple", "Banana", "Orange", "Mango");
        
        // Using lambda with forEach
        System.out.println("Fruits (lambda forEach):");
        fruits.forEach(fruit -> System.out.print(fruit + " "));
        System.out.println();
        
        // Using lambda with filter and map
        System.out.println("Fruits starting with 'A':");
        fruits.stream()
              .filter(fruit -> fruit.startsWith("A"))
              .forEach(fruit -> System.out.print(fruit + " "));
        System.out.println();
        
        // Method reference
        System.out.println("Fruits (method reference):");
        fruits.forEach(System.out::print);
        System.out.println();
        
        // Lambda with StringProcessor
        StringProcessor upperCase = str -> str.toUpperCase();
        StringProcessor reverse = str -> new StringBuilder(str).reverse().toString();
        
        System.out.println("'hello' to uppercase: " + upperCase.process("hello"));
        System.out.println("'hello' reversed: " + reverse.process("hello"));
        
        System.out.println();
    }
}

// 5. FILE I/O
class FileIODemo {
    public static void demonstrateFileIO() {
        System.out.println("--- FILE I/O ---");
        
        try {
            // Writing to file
            String content = "Hello Java!\nThis is a test file.\nLearning Java is fun!";
            Path filePath = Paths.get("test.txt");
            
            Files.write(filePath, content.getBytes());
            System.out.println("File written successfully: " + filePath.toAbsolutePath());
            
            // Reading from file
            System.out.println("File contents:");
            List<String> lines = Files.readAllLines(filePath);
            for (String line : lines) {
                System.out.println("  " + line);
            }
            
            // File operations
            System.out.println("File exists: " + Files.exists(filePath));
            System.out.println("File size: " + Files.size(filePath) + " bytes");
            System.out.println("Is readable: " + Files.isReadable(filePath));
            System.out.println("Is writable: " + Files.isWritable(filePath));
            
            // Copy file
            Path copyPath = Paths.get("test_copy.txt");
            Files.copy(filePath, copyPath, StandardCopyOption.REPLACE_EXISTING);
            System.out.println("File copied to: " + copyPath.getFileName());
            
            // Clean up
            Files.deleteIfExists(copyPath);
            System.out.println("Copy file deleted");
            
        } catch (IOException e) {
            System.out.println("File I/O error: " + e.getMessage());
        }
        
        System.out.println();
    }
}

// 6. STREAMS API
class StreamsDemo {
    public static void demonstrateStreams() {
        System.out.println("--- STREAMS API ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Filtering
        System.out.println("Even numbers:");
        numbers.stream()
               .filter(n -> n % 2 == 0)
               .forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        // Mapping
        System.out.println("Squares of numbers:");
        numbers.stream()
               .map(n -> n * n)
               .forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        // Reducing
        int sum = numbers.stream().reduce(0, Integer::sum);
        System.out.println("Sum of all numbers: " + sum);
        
        // Collecting
        List<Integer> evenSquares = numbers.stream()
                                          .filter(n -> n % 2 == 0)
                                          .map(n -> n * n)
                                          .collect(Collectors.toList());
        System.out.println("Even squares collected: " + evenSquares);
        
        // Parallel streams
        long count = numbers.parallelStream()
                           .filter(n -> n > 5)
                           .count();
        System.out.println("Numbers greater than 5: " + count);
        
        System.out.println();
    }
}

// 7. MAIN CLASS
public class AdvancedConcepts {
    public static void main(String[] args) {
        System.out.println("=== ADVANCED JAVA CONCEPTS ===\n");
        
        // 1. Generics
        System.out.println("--- GENERICS ---");
        Box<String> stringBox = new Box<>("Hello Generics!");
        Box<Integer> intBox = new Box<>(42);
        
        stringBox.display();
        intBox.display();
        
        // Generic methods
        String[] stringArray = {"Hello", "World", "Java"};
        Integer[] intArray = {1, 2, 3, 4, 5};
        
        System.out.println("String array:");
        GenericUtils.printArray(stringArray);
        System.out.println("Integer array:");
        GenericUtils.printArray(intArray);
        System.out.println("Sum of integers: " + GenericUtils.sum(intArray));
        
        // 2. Collections
        CollectionsDemo.demonstrateCollections();
        
        // 3. Exceptions
        ExceptionDemo.demonstrateExceptions();
        
        // 4. Lambda expressions
        LambdaDemo.demonstrateLambdas();
        
        // 5. File I/O
        FileIODemo.demonstrateFileIO();
        
        // 6. Streams
        StreamsDemo.demonstrateStreams();
        
        System.out.println("=== END OF ADVANCED CONCEPTS ===");
    }
}
