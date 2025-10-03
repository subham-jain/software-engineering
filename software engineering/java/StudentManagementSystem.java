/**
 * Student Management System
 * A practical Java application demonstrating real-world development
 */

import java.util.*;
import java.io.*;
import java.util.stream.Collectors;

// 1. STUDENT CLASS - Core entity
class Student implements Serializable {
    private int id;
    private String name;
    private String email;
    private int age;
    private String major;
    private List<Course> courses;
    private double gpa;
    
    public Student(int id, String name, String email, int age, String major) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.age = age;
        this.major = major;
        this.courses = new ArrayList<>();
        this.gpa = 0.0;
    }
    
    // Getters and setters
    public int getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public int getAge() { return age; }
    public String getMajor() { return major; }
    public List<Course> getCourses() { return courses; }
    public double getGpa() { return gpa; }
    
    public void setName(String name) { this.name = name; }
    public void setEmail(String email) { this.email = email; }
    public void setAge(int age) { this.age = age; }
    public void setMajor(String major) { this.major = major; }
    
    // Business methods
    public void addCourse(Course course) {
        if (!courses.contains(course)) {
            courses.add(course);
            calculateGPA();
        }
    }
    
    public void removeCourse(Course course) {
        courses.remove(course);
        calculateGPA();
    }
    
    private void calculateGPA() {
        if (courses.isEmpty()) {
            gpa = 0.0;
            return;
        }
        
        double totalPoints = 0.0;
        int totalCredits = 0;
        
        for (Course course : courses) {
            if (course.getGrade() != null) {
                totalPoints += course.getGrade().getPoints() * course.getCredits();
                totalCredits += course.getCredits();
            }
        }
        
        if (totalCredits > 0) {
            gpa = totalPoints / totalCredits;
        }
    }
    
    @Override
    public String toString() {
        return String.format("Student{id=%d, name='%s', email='%s', age=%d, major='%s', gpa=%.2f, courses=%d}",
                           id, name, email, age, major, gpa, courses.size());
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        Student student = (Student) obj;
        return id == student.id;
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
}

// 2. COURSE CLASS
class Course implements Serializable {
    private String code;
    private String name;
    private int credits;
    private Grade grade;
    
    public Course(String code, String name, int credits) {
        this.code = code;
        this.name = name;
        this.credits = credits;
        this.grade = null;
    }
    
    // Getters and setters
    public String getCode() { return code; }
    public String getName() { return name; }
    public int getCredits() { return credits; }
    public Grade getGrade() { return grade; }
    
    public void setGrade(Grade grade) { this.grade = grade; }
    
    @Override
    public String toString() {
        return String.format("Course{code='%s', name='%s', credits=%d, grade=%s}",
                           code, name, credits, grade != null ? grade.name() : "Not graded");
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        Course course = (Course) obj;
        return Objects.equals(code, course.code);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(code);
    }
}

// 3. GRADE ENUM
enum Grade {
    A(4.0), A_MINUS(3.7), B_PLUS(3.3), B(3.0), B_MINUS(2.7),
    C_PLUS(2.3), C(2.0), C_MINUS(1.7), D_PLUS(1.3), D(1.0), F(0.0);
    
    private final double points;
    
    Grade(double points) {
        this.points = points;
    }
    
    public double getPoints() {
        return points;
    }
    
    @Override
    public String toString() {
        return name().replace("_", "-");
    }
}

// 4. STUDENT MANAGER - Business logic
class StudentManager {
    private Map<Integer, Student> students;
    private int nextId;
    
    public StudentManager() {
        this.students = new HashMap<>();
        this.nextId = 1;
    }
    
    // CRUD operations
    public Student addStudent(String name, String email, int age, String major) {
        Student student = new Student(nextId++, name, email, age, major);
        students.put(student.getId(), student);
        return student;
    }
    
    public Student getStudent(int id) {
        return students.get(id);
    }
    
    public List<Student> getAllStudents() {
        return new ArrayList<>(students.values());
    }
    
    public boolean updateStudent(int id, String name, String email, int age, String major) {
        Student student = students.get(id);
        if (student != null) {
            student.setName(name);
            student.setEmail(email);
            student.setAge(age);
            student.setMajor(major);
            return true;
        }
        return false;
    }
    
    public boolean deleteStudent(int id) {
        return students.remove(id) != null;
    }
    
    // Business operations
    public boolean enrollStudentInCourse(int studentId, String courseCode, String courseName, int credits) {
        Student student = students.get(studentId);
        if (student != null) {
            Course course = new Course(courseCode, courseName, credits);
            student.addCourse(course);
            return true;
        }
        return false;
    }
    
    public boolean gradeStudent(int studentId, String courseCode, Grade grade) {
        Student student = students.get(studentId);
        if (student != null) {
            for (Course course : student.getCourses()) {
                if (course.getCode().equals(courseCode)) {
                    course.setGrade(grade);
                    return true;
                }
            }
        }
        return false;
    }
    
    public List<Student> getStudentsByMajor(String major) {
        return students.values().stream()
                      .filter(student -> student.getMajor().equalsIgnoreCase(major))
                      .collect(Collectors.toList());
    }
    
    public List<Student> getTopStudents(int count) {
        return students.values().stream()
                      .sorted((s1, s2) -> Double.compare(s2.getGpa(), s1.getGpa()))
                      .limit(count)
                      .collect(Collectors.toList());
    }
    
    public double getAverageGPA() {
        if (students.isEmpty()) return 0.0;
        return students.values().stream()
                      .mapToDouble(Student::getGpa)
                      .average()
                      .orElse(0.0);
    }
}

// 5. FILE MANAGER - Data persistence
class FileManager {
    private static final String STUDENTS_FILE = "students.dat";
    
    public static void saveStudents(StudentManager manager) {
        try (ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream(STUDENTS_FILE))) {
            oos.writeObject(manager.getAllStudents());
            System.out.println("Students saved successfully to " + STUDENTS_FILE);
        } catch (IOException e) {
            System.err.println("Error saving students: " + e.getMessage());
        }
    }
    
    @SuppressWarnings("unchecked")
    public static void loadStudents(StudentManager manager) {
        try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(STUDENTS_FILE))) {
            List<Student> students = (List<Student>) ois.readObject();
            // Note: In a real application, you'd need to reconstruct the manager state
            System.out.println("Students loaded successfully from " + STUDENTS_FILE);
        } catch (IOException | ClassNotFoundException e) {
            System.out.println("No existing data found, starting with empty system");
        }
    }
}

// 6. USER INTERFACE
class UserInterface {
    private Scanner scanner;
    private StudentManager manager;
    
    public UserInterface() {
        this.scanner = new Scanner(System.in);
        this.manager = new StudentManager();
        FileManager.loadStudents(manager);
    }
    
    public void run() {
        System.out.println("=== STUDENT MANAGEMENT SYSTEM ===\n");
        
        while (true) {
            displayMenu();
            int choice = getIntInput("Enter your choice: ");
            
            switch (choice) {
                case 1:
                    addStudent();
                    break;
                case 2:
                    viewStudent();
                    break;
                case 3:
                    viewAllStudents();
                    break;
                case 4:
                    updateStudent();
                    break;
                case 5:
                    deleteStudent();
                    break;
                case 6:
                    enrollInCourse();
                    break;
                case 7:
                    gradeStudent();
                    break;
                case 8:
                    viewStudentsByMajor();
                    break;
                case 9:
                    viewTopStudents();
                    break;
                case 10:
                    viewStatistics();
                    break;
                case 0:
                    System.out.println("Saving data and exiting...");
                    FileManager.saveStudents(manager);
                    System.out.println("Goodbye!");
                    return;
                default:
                    System.out.println("Invalid choice. Please try again.");
            }
            
            System.out.println("\n" + "=".repeat(50) + "\n");
        }
    }
    
    private void displayMenu() {
        System.out.println("MAIN MENU:");
        System.out.println("1. Add Student");
        System.out.println("2. View Student");
        System.out.println("3. View All Students");
        System.out.println("4. Update Student");
        System.out.println("5. Delete Student");
        System.out.println("6. Enroll in Course");
        System.out.println("7. Grade Student");
        System.out.println("8. View Students by Major");
        System.out.println("9. View Top Students");
        System.out.println("10. View Statistics");
        System.out.println("0. Exit");
    }
    
    private void addStudent() {
        System.out.println("\n--- ADD STUDENT ---");
        String name = getStringInput("Enter name: ");
        String email = getStringInput("Enter email: ");
        int age = getIntInput("Enter age: ");
        String major = getStringInput("Enter major: ");
        
        Student student = manager.addStudent(name, email, age, major);
        System.out.println("Student added successfully: " + student);
    }
    
    private void viewStudent() {
        System.out.println("\n--- VIEW STUDENT ---");
        int id = getIntInput("Enter student ID: ");
        Student student = manager.getStudent(id);
        
        if (student != null) {
            System.out.println("Student Details:");
            System.out.println("  ID: " + student.getId());
            System.out.println("  Name: " + student.getName());
            System.out.println("  Email: " + student.getEmail());
            System.out.println("  Age: " + student.getAge());
            System.out.println("  Major: " + student.getMajor());
            System.out.println("  GPA: " + String.format("%.2f", student.getGpa()));
            System.out.println("  Courses: " + student.getCourses().size());
            
            if (!student.getCourses().isEmpty()) {
                System.out.println("  Course List:");
                for (Course course : student.getCourses()) {
                    System.out.println("    " + course);
                }
            }
        } else {
            System.out.println("Student not found with ID: " + id);
        }
    }
    
    private void viewAllStudents() {
        System.out.println("\n--- ALL STUDENTS ---");
        List<Student> students = manager.getAllStudents();
        
        if (students.isEmpty()) {
            System.out.println("No students found.");
        } else {
            for (Student student : students) {
                System.out.println(student);
            }
        }
    }
    
    private void updateStudent() {
        System.out.println("\n--- UPDATE STUDENT ---");
        int id = getIntInput("Enter student ID: ");
        
        if (manager.getStudent(id) != null) {
            String name = getStringInput("Enter new name (or press Enter to keep current): ");
            String email = getStringInput("Enter new email (or press Enter to keep current): ");
            String ageStr = getStringInput("Enter new age (or press Enter to keep current): ");
            String major = getStringInput("Enter new major (or press Enter to keep current): ");
            
            Student current = manager.getStudent(id);
            String newName = name.isEmpty() ? current.getName() : name;
            String newEmail = email.isEmpty() ? current.getEmail() : email;
            int newAge = ageStr.isEmpty() ? current.getAge() : Integer.parseInt(ageStr);
            String newMajor = major.isEmpty() ? current.getMajor() : major;
            
            if (manager.updateStudent(id, newName, newEmail, newAge, newMajor)) {
                System.out.println("Student updated successfully.");
            }
        } else {
            System.out.println("Student not found with ID: " + id);
        }
    }
    
    private void deleteStudent() {
        System.out.println("\n--- DELETE STUDENT ---");
        int id = getIntInput("Enter student ID: ");
        
        if (manager.deleteStudent(id)) {
            System.out.println("Student deleted successfully.");
        } else {
            System.out.println("Student not found with ID: " + id);
        }
    }
    
    private void enrollInCourse() {
        System.out.println("\n--- ENROLL IN COURSE ---");
        int id = getIntInput("Enter student ID: ");
        String code = getStringInput("Enter course code: ");
        String name = getStringInput("Enter course name: ");
        int credits = getIntInput("Enter course credits: ");
        
        if (manager.enrollStudentInCourse(id, code, name, credits)) {
            System.out.println("Student enrolled in course successfully.");
        } else {
            System.out.println("Student not found with ID: " + id);
        }
    }
    
    private void gradeStudent() {
        System.out.println("\n--- GRADE STUDENT ---");
        int id = getIntInput("Enter student ID: ");
        String code = getStringInput("Enter course code: ");
        
        System.out.println("Available grades:");
        Grade[] grades = Grade.values();
        for (int i = 0; i < grades.length; i++) {
            System.out.println((i + 1) + ". " + grades[i]);
        }
        
        int gradeChoice = getIntInput("Enter grade choice (1-" + grades.length + "): ");
        if (gradeChoice >= 1 && gradeChoice <= grades.length) {
            Grade grade = grades[gradeChoice - 1];
            if (manager.gradeStudent(id, code, grade)) {
                System.out.println("Grade assigned successfully.");
            } else {
                System.out.println("Student or course not found.");
            }
        } else {
            System.out.println("Invalid grade choice.");
        }
    }
    
    private void viewStudentsByMajor() {
        System.out.println("\n--- STUDENTS BY MAJOR ---");
        String major = getStringInput("Enter major: ");
        List<Student> students = manager.getStudentsByMajor(major);
        
        if (students.isEmpty()) {
            System.out.println("No students found in major: " + major);
        } else {
            System.out.println("Students in " + major + ":");
            for (Student student : students) {
                System.out.println("  " + student.getName() + " (ID: " + student.getId() + ")");
            }
        }
    }
    
    private void viewTopStudents() {
        System.out.println("\n--- TOP STUDENTS ---");
        int count = getIntInput("Enter number of top students to view: ");
        List<Student> topStudents = manager.getTopStudents(count);
        
        if (topStudents.isEmpty()) {
            System.out.println("No students found.");
        } else {
            System.out.println("Top " + count + " students by GPA:");
            for (int i = 0; i < topStudents.size(); i++) {
                Student student = topStudents.get(i);
                System.out.println((i + 1) + ". " + student.getName() + 
                                 " - GPA: " + String.format("%.2f", student.getGpa()));
            }
        }
    }
    
    private void viewStatistics() {
        System.out.println("\n--- STATISTICS ---");
        List<Student> students = manager.getAllStudents();
        
        System.out.println("Total Students: " + students.size());
        System.out.println("Average GPA: " + String.format("%.2f", manager.getAverageGPA()));
        
        if (!students.isEmpty()) {
            Student topStudent = manager.getTopStudents(1).get(0);
            System.out.println("Highest GPA: " + String.format("%.2f", topStudent.getGpa()) + 
                             " by " + topStudent.getName());
        }
    }
    
    // Helper methods
    private String getStringInput(String prompt) {
        System.out.print(prompt);
        return scanner.nextLine().trim();
    }
    
    private int getIntInput(String prompt) {
        while (true) {
            try {
                System.out.print(prompt);
                return Integer.parseInt(scanner.nextLine().trim());
            } catch (NumberFormatException e) {
                System.out.println("Please enter a valid number.");
            }
        }
    }
}

// 7. MAIN CLASS
public class StudentManagementSystem {
    public static void main(String[] args) {
        UserInterface ui = new UserInterface();
        ui.run();
    }
}
