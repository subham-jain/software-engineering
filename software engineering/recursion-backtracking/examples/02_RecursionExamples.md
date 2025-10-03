# 🚀 **Recursion Examples: Complete Implementation Guide**

## 🎯 **Learning by Example**

This document provides complete, working implementations of common recursive algorithms with step-by-step explanations, complexity analysis, and visual representations.

## 🔢 **Mathematical Functions**

### **1. Factorial Function**

#### **Basic Implementation**
```python
def factorial(n):
    """
    Calculate n! using recursion
    Base case: n <= 1 returns 1
    Recursive case: n * (n-1)!
    """
    # Base case
    if n <= 1:
        return 1
    
    # Recursive case
    return n * factorial(n - 1)

# Test cases
print(factorial(0))  # 1
print(factorial(1))  # 1
print(factorial(5))  # 120
print(factorial(10)) # 3628800
```

#### **Tail Recursion Optimization**
```python
def factorialTail(n, accumulator=1):
    """
    Tail-recursive factorial for better performance
    """
    if n <= 1:
        return accumulator
    return factorialTail(n - 1, n * accumulator)

# Test
print(factorialTail(5))  # 120
```

#### **Complexity Analysis**
- **Time Complexity:** O(n)
- **Space Complexity:** O(n) for basic, O(1) for tail recursion
- **Recursion Tree:**
```
factorial(5)
├── 5 * factorial(4)
│   ├── 4 * factorial(3)
│   │   ├── 3 * factorial(2)
│   │   │   ├── 2 * factorial(1)
│   │   │   │   └── 1 (base case)
│   │   │   └── 2 * 1 = 2
│   │   └── 3 * 2 = 6
│   └── 4 * 6 = 24
└── 5 * 24 = 120
```

### **2. Fibonacci Sequence**

#### **Basic Implementation (Inefficient)**
```python
def fibonacci(n):
    """
    Calculate nth Fibonacci number
    F(n) = F(n-1) + F(n-2)
    Base cases: F(0) = 0, F(1) = 1
    """
    if n <= 1:
        return n
    return fibonacci(n - 1) + fibonacci(n - 2)

# Test cases
print(fibonacci(0))  # 0
print(fibonacci(1))  # 1
print(fibonacci(5))  # 5
print(fibonacci(10)) # 55
```

#### **Optimized Tail Recursion**
```python
def fibonacciTail(n, a=0, b=1):
    """
    Tail-recursive Fibonacci with O(n) time complexity
    """
    if n == 0:
        return a
    if n == 1:
        return b
    return fibonacciTail(n - 1, b, a + b)

# Test
print(fibonacciTail(10))  # 55
```

#### **Complexity Analysis**
- **Time Complexity:** O(2^n) for basic, O(n) for tail recursion
- **Space Complexity:** O(n) for basic, O(1) for tail recursion
- **Why O(2^n)?** Each call creates 2 subcalls, leading to exponential growth

### **3. Power Function**

#### **Basic Implementation**
```python
def power(x, n):
    """
    Calculate x^n using recursion
    """
    if n == 0:
        return 1
    if n == 1:
        return x
    return x * power(x, n - 1)

# Test cases
print(power(2, 0))  # 1
print(power(2, 3))  # 8
print(power(5, 2))  # 25
```

#### **Optimized Implementation (Divide & Conquer)**
```python
def powerOptimized(x, n):
    """
    Calculate x^n using divide and conquer
    x^n = (x^(n/2))^2 if n is even
    x^n = x * (x^((n-1)/2))^2 if n is odd
    """
    if n == 0:
        return 1
    if n == 1:
        return x
    
    # Divide and conquer
    half_power = powerOptimized(x, n // 2)
    
    if n % 2 == 0:
        return half_power * half_power
    else:
        return x * half_power * half_power

# Test
print(powerOptimized(2, 10))  # 1024
```

#### **Complexity Analysis**
- **Basic:** O(n) time, O(n) space
- **Optimized:** O(log n) time, O(log n) space

## 📊 **Array Operations**

### **1. Array Sum**

#### **Index-Based Approach**
```python
def arraySum(arr, index=0):
    """
    Calculate sum of array elements using recursion
    """
    # Base case: reached end of array
    if index >= len(arr):
        return 0
    
    # Recursive case: current element + sum of rest
    return arr[index] + arraySum(arr, index + 1)

# Test cases
print(arraySum([1, 2, 3, 4, 5]))  # 15
print(arraySum([]))                # 0
print(arraySum([10]))              # 10
```

#### **Slice-Based Approach**
```python
def arraySumSlice(arr):
    """
    Calculate sum using array slicing
    """
    if len(arr) == 0:
        return 0
    return arr[0] + arraySumSlice(arr[1:])

# Test
print(arraySumSlice([1, 2, 3, 4, 5]))  # 15
```

#### **Complexity Analysis**
- **Time Complexity:** O(n)
- **Space Complexity:** O(n) - call stack depth
- **Note:** Slice approach creates new arrays, less efficient

### **2. Array Maximum**

#### **Index-Based Implementation**
```python
def arrayMax(arr, index=0):
    """
    Find maximum element in array using recursion
    """
    # Base case: single element
    if index == len(arr) - 1:
        return arr[index]
    
    # Recursive case: compare current with max of rest
    current = arr[index]
    max_rest = arrayMax(arr, index + 1)
    return max(current, max_rest)

# Test cases
print(arrayMax([1, 5, 3, 9, 2]))  # 9
print(arrayMax([10]))              # 10
print(arrayMax([3, 3, 3]))         # 3
```

#### **Divide & Conquer Approach**
```python
def arrayMaxDivideConquer(arr, left, right):
    """
    Find maximum using divide and conquer
    """
    # Base case: single element
    if left == right:
        return arr[left]
    
    # Base case: two elements
    if right - left == 1:
        return max(arr[left], arr[right])
    
    # Divide: find mid point
    mid = (left + right) // 2
    
    # Conquer: find max in left and right halves
    max_left = arrayMaxDivideConquer(arr, left, mid)
    max_right = arrayMaxDivideConquer(arr, mid + 1, right)
    
    # Combine: return maximum of two halves
    return max(max_left, max_right)

# Test
arr = [1, 5, 3, 9, 2, 8, 4, 7]
print(arrayMaxDivideConquer(arr, 0, len(arr) - 1))  # 9
```

### **3. Array Reverse**

#### **Index-Based Implementation**
```python
def reverseArray(arr, left, right):
    """
    Reverse array elements from left to right index
    """
    # Base case: left >= right (no more swapping needed)
    if left >= right:
        return
    
    # Swap elements at left and right
    arr[left], arr[right] = arr[right], arr[left]
    
    # Recursive case: move inward
    reverseArray(arr, left + 1, right - 1)

# Test
arr = [1, 2, 3, 4, 5]
reverseArray(arr, 0, len(arr) - 1)
print(arr)  # [5, 4, 3, 2, 1]
```

#### **String Reverse**
```python
def reverseString(s):
    """
    Reverse a string using recursion
    """
    if len(s) <= 1:
        return s
    
    return s[-1] + reverseString(s[:-1])

# Test
print(reverseString("hello"))  # "olleh"
print(reverseString(""))       # ""
print(reverseString("a"))      # "a"
```

## 🌳 **Tree Traversal**

### **Binary Tree Node Structure**
```python
class TreeNode:
    def __init__(self, value):
        self.value = value
        self.left = None
        self.right = None

# Create a sample tree
#       1
#      / \
#     2   3
#    / \
#   4   5

root = TreeNode(1)
root.left = TreeNode(2)
root.right = TreeNode(3)
root.left.left = TreeNode(4)
root.left.right = TreeNode(5)
```

### **1. Inorder Traversal (Left → Root → Right)**
```python
def inorderTraversal(node):
    """
    Inorder traversal: left subtree → root → right subtree
    """
    if node is None:
        return
    
    # Traverse left subtree
    inorderTraversal(node.left)
    
    # Process current node
    print(node.value, end=" ")
    
    # Traverse right subtree
    inorderTraversal(node.right)

# Test
print("Inorder traversal:", end=" ")
inorderTraversal(root)  # Output: 4 2 5 1 3
print()
```

### **2. Preorder Traversal (Root → Left → Right)**
```python
def preorderTraversal(node):
    """
    Preorder traversal: root → left subtree → right subtree
    """
    if node is None:
        return
    
    # Process current node
    print(node.value, end=" ")
    
    # Traverse left subtree
    preorderTraversal(node.left)
    
    # Traverse right subtree
    preorderTraversal(node.right)

# Test
print("Preorder traversal:", end=" ")
preorderTraversal(root)  # Output: 1 2 4 5 3
print()
```

### **3. Postorder Traversal (Left → Right → Root)**
```python
def postorderTraversal(node):
    """
    Postorder traversal: left subtree → right subtree → root
    """
    if node is None:
        return
    
    # Traverse left subtree
    postorderTraversal(node.left)
    
    # Traverse right subtree
    postorderTraversal(node.right)
    
    # Process current node
    print(node.value, end=" ")

# Test
print("Postorder traversal:", end=" ")
postorderTraversal(root)  # Output: 4 5 2 3 1
print()
```

### **4. Tree Height**
```python
def treeHeight(node):
    """
    Calculate height of binary tree
    Height of empty tree is -1, single node is 0
    """
    if node is None:
        return -1
    
    # Height = 1 + max(height of left subtree, height of right subtree)
    left_height = treeHeight(node.left)
    right_height = treeHeight(node.right)
    
    return 1 + max(left_height, right_height)

# Test
print(f"Tree height: {treeHeight(root)}")  # Output: 2
```

### **5. Tree Size (Number of Nodes)**
```python
def treeSize(node):
    """
    Calculate total number of nodes in tree
    """
    if node is None:
        return 0
    
    # Size = 1 (current node) + size of left subtree + size of right subtree
    return 1 + treeSize(node.left) + treeSize(node.right)

# Test
print(f"Tree size: {treeSize(root)}")  # Output: 5
```

## 🔍 **Search Algorithms**

### **1. Binary Search**
```python
def binarySearch(arr, target, left, right):
    """
    Binary search using recursion
    Array must be sorted
    """
    # Base case: element not found
    if left > right:
        return -1
    
    # Calculate middle index
    mid = (left + right) // 2
    
    # Base case: element found
    if arr[mid] == target:
        return mid
    
    # Recursive case: search left or right half
    if arr[mid] > target:
        return binarySearch(arr, target, left, mid - 1)
    else:
        return binarySearch(arr, target, mid + 1, right)

# Test
arr = [1, 3, 5, 7, 9, 11, 13, 15]
target = 7
result = binarySearch(arr, target, 0, len(arr) - 1)
print(f"Element {target} found at index: {result}")  # Output: 3
```

### **2. Linear Search**
```python
def linearSearch(arr, target, index=0):
    """
    Linear search using recursion
    """
    # Base case: reached end of array
    if index >= len(arr):
        return -1
    
    # Base case: element found
    if arr[index] == target:
        return index
    
    # Recursive case: search rest of array
    return linearSearch(arr, target, index + 1)

# Test
arr = [4, 2, 7, 1, 9, 3]
target = 7
result = linearSearch(arr, target)
print(f"Element {target} found at index: {result}")  # Output: 2
```

## 🎯 **Divide & Conquer Algorithms**

### **1. Merge Sort**
```python
def mergeSort(arr):
    """
    Sort array using merge sort (divide and conquer)
    """
    # Base case: array of 0 or 1 element is already sorted
    if len(arr) <= 1:
        return arr
    
    # Divide: split array into two halves
    mid = len(arr) // 2
    left_half = arr[:mid]
    right_half = arr[mid:]
    
    # Conquer: recursively sort both halves
    left_sorted = mergeSort(left_half)
    right_sorted = mergeSort(right_half)
    
    # Combine: merge sorted halves
    return merge(left_sorted, right_sorted)

def merge(left, right):
    """
    Merge two sorted arrays into one sorted array
    """
    result = []
    i = j = 0
    
    # Compare elements from both arrays and merge
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    
    # Add remaining elements
    result.extend(left[i:])
    result.extend(right[j:])
    
    return result

# Test
arr = [64, 34, 25, 12, 22, 11, 90]
sorted_arr = mergeSort(arr)
print(f"Original: {arr}")
print(f"Sorted: {sorted_arr}")
```

### **2. Quick Sort**
```python
def quickSort(arr, low, high):
    """
    Sort array using quick sort (divide and conquer)
    """
    if low < high:
        # Partition array and get pivot index
        pivot_index = partition(arr, low, high)
        
        # Recursively sort left and right parts
        quickSort(arr, low, pivot_index - 1)
        quickSort(arr, pivot_index + 1, high)

def partition(arr, low, high):
    """
    Partition array around pivot (last element)
    """
    pivot = arr[high]
    i = low - 1  # Index of smaller element
    
    for j in range(low, high):
        # If current element is smaller than pivot
        if arr[j] < pivot:
            i += 1
            arr[i], arr[j] = arr[j], arr[i]
    
    # Place pivot in correct position
    arr[i + 1], arr[high] = arr[high], arr[i + 1]
    return i + 1

# Test
arr = [64, 34, 25, 12, 22, 11, 90]
print(f"Original: {arr}")
quickSort(arr, 0, len(arr) - 1)
print(f"Sorted: {arr}")
```

## 📊 **Complexity Analysis Summary**

| Algorithm | Time Complexity | Space Complexity | Recursion Type |
|-----------|----------------|------------------|----------------|
| Factorial | O(n) | O(n) | Linear |
| Fibonacci (basic) | O(2^n) | O(n) | Binary |
| Fibonacci (tail) | O(n) | O(1) | Tail |
| Power (basic) | O(n) | O(n) | Linear |
| Power (optimized) | O(log n) | O(log n) | Divide & Conquer |
| Array Sum | O(n) | O(n) | Linear |
| Array Max | O(n) | O(n) | Linear |
| Binary Search | O(log n) | O(log n) | Divide & Conquer |
| Merge Sort | O(n log n) | O(n) | Divide & Conquer |
| Quick Sort | O(n log n) avg, O(n²) worst | O(log n) | Divide & Conquer |

## 💡 **Key Implementation Patterns**

### **1. Base Case First**
Always define your base case before the recursive case.

### **2. Parameter Progression**
Ensure parameters move toward the base case with each recursive call.

### **3. Result Combination**
Think about how to combine results from recursive calls.

### **4. Tail Recursion**
Consider tail recursion for better performance when possible.

### **5. Helper Functions**
Use helper functions for complex recursive logic.

---

## 🎉 **Recursion Examples Summary**

You now have:

✅ **Mathematical Functions:** Factorial, Fibonacci, Power  
✅ **Array Operations:** Sum, Max, Reverse  
✅ **Tree Traversal:** Inorder, Preorder, Postorder  
✅ **Search Algorithms:** Binary Search, Linear Search  
✅ **Sorting Algorithms:** Merge Sort, Quick Sort  
✅ **Complexity Analysis:** Time and space complexity for each algorithm  
✅ **Implementation Patterns:** Best practices and common approaches  

**Next Step:** Master backtracking fundamentals to solve constraint satisfaction problems! 🚀
