/**
 * Object-Oriented Programming in Java
 * This file covers classes, objects, inheritance, polymorphism, and encapsulation
 */

// 1. BASIC CLASS AND OBJECT
class Animal {
    // Instance variables (attributes)
    private String name;        // Private - only accessible within this class
    protected int age;          // Protected - accessible in this class and subclasses
    public String species;      // Public - accessible from anywhere
    
    // Constructor - special method called when creating an object
    public Animal(String name, int age, String species) {
        this.name = name;       // 'this' refers to the current object
        this.age = age;
        this.species = species;
    }
    
    // Getter method (accessor)
    public String getName() {
        return name;
    }
    
    // Setter method (mutator)
    public void setName(String name) {
        this.name = name;
    }
    
    // Instance method
    public void makeSound() {
        System.out.println(name + " makes a sound");
    }
    
    // Method that can be overridden by subclasses
    public void eat() {
        System.out.println(name + " is eating");
    }
    
    // Static method - belongs to the class, not objects
    public static void animalInfo() {
        System.out.println("This is an Animal class");
    }
    
    // toString method - returns string representation of object
    @Override
    public String toString() {
        return "Animal{name='" + name + "', age=" + age + ", species='" + species + "'}";
    }
}

// 2. INHERITANCE - Dog extends Animal
class Dog extends Animal {
    private String breed;
    
    // Constructor calls parent constructor using super()
    public Dog(String name, int age, String breed) {
        super(name, age, "Canis");  // Call parent constructor
        this.breed = breed;
    }
    
    // Override parent method
    @Override
    public void makeSound() {
        System.out.println(getName() + " barks: Woof! Woof!");
    }
    
    // Override parent method
    @Override
    public void eat() {
        System.out.println(getName() + " eats dog food");
    }
    
    // New method specific to Dog
    public void wagTail() {
        System.out.println(getName() + " wags tail happily");
    }
    
    // Getter for breed
    public String getBreed() {
        return breed;
    }
    
    @Override
    public String toString() {
        return "Dog{name='" + getName() + "', age=" + age + ", species='" + species + 
               "', breed='" + breed + "'}";
    }
}

// 3. INTERFACE - defines a contract
interface Swimmable {
    void swim();           // Abstract method (no body)
    int getSwimSpeed();    // Abstract method
}

interface Flyable {
    void fly();
    int getFlyHeight();
}

// 4. MULTIPLE INTERFACE IMPLEMENTATION
class Duck extends Animal implements Swimmable, Flyable {
    private int swimSpeed;
    private int flyHeight;
    
    public Duck(String name, int age, int swimSpeed, int flyHeight) {
        super(name, age, "Anas");
        this.swimSpeed = swimSpeed;
        this.flyHeight = flyHeight;
    }
    
    @Override
    public void makeSound() {
        System.out.println(getName() + " quacks: Quack! Quack!");
    }
    
    @Override
    public void swim() {
        System.out.println(getName() + " is swimming at speed " + swimSpeed);
    }
    
    @Override
    public int getSwimSpeed() {
        return swimSpeed;
    }
    
    @Override
    public void fly() {
        System.out.println(getName() + " is flying at height " + flyHeight);
    }
    
    @Override
    public int getFlyHeight() {
        return flyHeight;
    }
}

// 5. ABSTRACT CLASS - cannot be instantiated directly
abstract class Vehicle {
    protected String brand;
    protected String model;
    protected int year;
    
    public Vehicle(String brand, String model, int year) {
        this.brand = brand;
        this.model = model;
        this.year = year;
    }
    
    // Abstract method - must be implemented by subclasses
    public abstract void startEngine();
    
    // Concrete method - has implementation
    public void displayInfo() {
        System.out.println("Brand: " + brand + ", Model: " + model + ", Year: " + year);
    }
}

// 6. CONCRETE CLASS IMPLEMENTING ABSTRACT CLASS
class Car extends Vehicle {
    private int numberOfDoors;
    
    public Car(String brand, String model, int year, int numberOfDoors) {
        super(brand, model, year);  // Call parent constructor
        this.numberOfDoors = numberOfDoors;
    }
    
    @Override
    public void startEngine() {
        System.out.println("Car engine started with key");
    }
    
    public void openTrunk() {
        System.out.println("Car trunk opened");
    }
}

// 7. ENCAPSULATION EXAMPLE
class BankAccount {
    private double balance;           // Private field
    private String accountNumber;     // Private field
    private static int accountCounter = 1000;  // Static field
    
    public BankAccount(double initialBalance) {
        this.balance = initialBalance;
        this.accountNumber = "ACC" + (++accountCounter);
    }
    
    // Public methods to interact with private fields
    public double getBalance() {
        return balance;
    }
    
    public String getAccountNumber() {
        return accountNumber;
    }
    
    public void deposit(double amount) {
        if (amount > 0) {
            balance += amount;
            System.out.println("Deposited: $" + amount);
        } else {
            System.out.println("Invalid deposit amount");
        }
    }
    
    public boolean withdraw(double amount) {
        if (amount > 0 && amount <= balance) {
            balance -= amount;
            System.out.println("Withdrawn: $" + amount);
            return true;
        } else {
            System.out.println("Invalid withdrawal amount or insufficient funds");
            return false;
        }
    }
    
    // Static method
    public static int getTotalAccounts() {
        return accountCounter - 1000;
    }
}

// 8. POLYMORPHISM EXAMPLE
class Shape {
    public double getArea() {
        return 0;
    }
    
    public void display() {
        System.out.println("This is a shape");
    }
}

class Circle extends Shape {
    private double radius;
    
    public Circle(double radius) {
        this.radius = radius;
    }
    
    @Override
    public double getArea() {
        return Math.PI * radius * radius;
    }
    
    @Override
    public void display() {
        System.out.println("This is a circle with radius " + radius);
    }
}

class Rectangle extends Shape {
    private double width;
    private double height;
    
    public Rectangle(double width, double height) {
        this.width = width;
        this.height = height;
    }
    
    @Override
    public double getArea() {
        return width * height;
    }
    
    @Override
    public void display() {
        System.out.println("This is a rectangle with width " + width + " and height " + height);
    }
}

// 9. MAIN CLASS TO DEMONSTRATE EVERYTHING
public class ObjectOriented {
    public static void main(String[] args) {
        System.out.println("=== OBJECT-ORIENTED PROGRAMMING IN JAVA ===\n");
        
        // 1. Creating objects and calling methods
        System.out.println("--- CREATING OBJECTS ---");
        Animal animal = new Animal("Generic Animal", 5, "Unknown");
        Dog dog = new Dog("Buddy", 3, "Golden Retriever");
        Duck duck = new Duck("Donald", 2, 10, 100);
        
        // Calling methods
        animal.makeSound();
        dog.makeSound();
        duck.makeSound();
        
        // 2. Demonstrating inheritance
        System.out.println("\n--- INHERITANCE ---");
        dog.eat();          // Inherited method
        dog.wagTail();      // Dog-specific method
        
        // 3. Polymorphism - same method, different behavior
        System.out.println("\n--- POLYMORPHISM ---");
        Animal[] animals = {animal, dog, duck};
        for (Animal a : animals) {
            a.makeSound();  // Each animal makes different sound
        }
        
        // 4. Interface implementation
        System.out.println("\n--- INTERFACES ---");
        duck.swim();
        duck.fly();
        
        // 5. Abstract classes
        System.out.println("\n--- ABSTRACT CLASSES ---");
        Car car = new Car("Toyota", "Camry", 2023, 4);
        car.displayInfo();
        car.startEngine();
        car.openTrunk();
        
        // 6. Encapsulation
        System.out.println("\n--- ENCAPSULATION ---");
        BankAccount account = new BankAccount(1000.0);
        System.out.println("Account: " + account.getAccountNumber());
        System.out.println("Balance: $" + account.getBalance());
        account.deposit(500.0);
        account.withdraw(200.0);
        System.out.println("New balance: $" + account.getBalance());
        System.out.println("Total accounts created: " + BankAccount.getTotalAccounts());
        
        // 7. Polymorphism with shapes
        System.out.println("\n--- SHAPE POLYMORPHISM ---");
        Shape[] shapes = {
            new Circle(5.0),
            new Rectangle(4.0, 6.0),
            new Circle(3.0)
        };
        
        for (Shape shape : shapes) {
            shape.display();
            System.out.println("Area: " + String.format("%.2f", shape.getArea()));
        }
        
        // 8. Static methods
        System.out.println("\n--- STATIC METHODS ---");
        Animal.animalInfo();
        
        // 9. toString method
        System.out.println("\n--- TO STRING ---");
        System.out.println(animal);
        System.out.println(dog);
        System.out.println(duck);
        
        System.out.println("\n=== END OF OBJECT-ORIENTED PROGRAMMING ===");
    }
}
