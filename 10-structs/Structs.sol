// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title StructExamples
 * @notice Demonstrates how to use structs in Solidity
 * @dev Structs allow you to create custom data types with multiple properties
 */
contract StructExamples {
    // Define a Student struct
    struct Student {
        uint256 id;
        string name;
        uint256 age;
        uint256[] grades;
        bool isEnrolled;
    }

    // Define a Book struct
    struct Book {
        string title;
        string author;
        uint256 year;
        bool isAvailable;
    }

    // State variables
    Student[] public students;
    mapping(uint256 => Student) public studentById;
    mapping(address => Book[]) public userBooks;
    uint256 public studentCount;

    // Events
    event StudentAdded(uint256 indexed id, string name);
    event StudentUpdated(uint256 indexed id, string name);
    event GradeAdded(uint256 indexed studentId, uint256 grade);
    event BookAdded(address indexed user, string title);

    /**
     * @notice Adds a new student
     * @param _name Student's name
     * @param _age Student's age
     * @return studentId The ID of the newly created student
     */
    function addStudent(string memory _name, uint256 _age) public returns (uint256 studentId) {
        studentCount++;
        studentId = studentCount;

        // Method 1: Create struct and then push
        Student memory newStudent = Student({
            id: studentId,
            name: _name,
            age: _age,
            grades: new uint256[](0),
            isEnrolled: true
        });

        students.push(newStudent);
        studentById[studentId] = newStudent;

        emit StudentAdded(studentId, _name);
        return studentId;
    }

    /**
     * @notice Updates a student's information
     * @param _id Student ID
     * @param _name New name
     * @param _age New age
     */
    function updateStudent(uint256 _id, string memory _name, uint256 _age) public {
        require(_id > 0 && _id <= studentCount, "Invalid student ID");
        
        Student storage student = studentById[_id];
        student.name = _name;
        student.age = _age;

        emit StudentUpdated(_id, _name);
    }

    /**
     * @notice Adds a grade for a student
     * @param _studentId Student ID
     * @param _grade Grade to add
     */
    function addGrade(uint256 _studentId, uint256 _grade) public {
        require(_studentId > 0 && _studentId <= studentCount, "Invalid student ID");
        require(_grade <= 100, "Grade must be between 0 and 100");

        studentById[_studentId].grades.push(_grade);
        emit GradeAdded(_studentId, _grade);
    }

    /**
     * @notice Gets a student's information
     * @param _id Student ID
     * @return id Student ID
     * @return name Student name
     * @return age Student age
     * @return isEnrolled Enrollment status
     */
    function getStudent(uint256 _id) public view returns (
        uint256 id,
        string memory name,
        uint256 age,
        bool isEnrolled
    ) {
        require(_id > 0 && _id <= studentCount, "Invalid student ID");
        Student memory student = studentById[_id];
        return (student.id, student.name, student.age, student.isEnrolled);
    }

    /**
     * @notice Gets a student's grades
     * @param _id Student ID
     * @return Array of grades
     */
    function getStudentGrades(uint256 _id) public view returns (uint256[] memory) {
        require(_id > 0 && _id <= studentCount, "Invalid student ID");
        return studentById[_id].grades;
    }

    /**
     * @notice Calculates average grade for a student
     * @param _id Student ID
     * @return Average grade
     */
    function calculateAverage(uint256 _id) public view returns (uint256) {
        require(_id > 0 && _id <= studentCount, "Invalid student ID");
        uint256[] memory grades = studentById[_id].grades;
        
        if (grades.length == 0) {
            return 0;
        }

        uint256 sum = 0;
        for (uint256 i = 0; i < grades.length; i++) {
            sum += grades[i];
        }

        return sum / grades.length;
    }

    /**
     * @notice Adds a book to user's collection
     * @param _title Book title
     * @param _author Book author
     * @param _year Publication year
     */
    function addBook(string memory _title, string memory _author, uint256 _year) public {
        Book memory newBook = Book({
            title: _title,
            author: _author,
            year: _year,
            isAvailable: true
        });

        userBooks[msg.sender].push(newBook);
        emit BookAdded(msg.sender, _title);
    }

    /**
     * @notice Gets all books for a user
     * @param _user User address
     * @return Array of books
     */
    function getUserBooks(address _user) public view returns (Book[] memory) {
        return userBooks[_user];
    }

    /**
     * @notice Gets the total number of students
     * @return Total student count
     */
    function getTotalStudents() public view returns (uint256) {
        return students.length;
    }
}

/**
 * @title NestedStructs
 * @notice Demonstrates nested structs and complex data structures
 */
contract NestedStructs {
    struct Address {
        string street;
        string city;
        string country;
        uint256 zipCode;
    }

    struct Person {
        string name;
        uint256 age;
        Address homeAddress;
        Address workAddress;
    }

    mapping(address => Person) public people;

    /**
     * @notice Registers a person with their addresses
     */
    function registerPerson(
        string memory _name,
        uint256 _age,
        string memory _homeStreet,
        string memory _homeCity,
        string memory _homeCountry,
        uint256 _homeZip
    ) public {
        Address memory homeAddr = Address({
            street: _homeStreet,
            city: _homeCity,
            country: _homeCountry,
            zipCode: _homeZip
        });

        people[msg.sender] = Person({
            name: _name,
            age: _age,
            homeAddress: homeAddr,
            workAddress: Address("", "", "", 0)  // Empty work address
        });
    }

    /**
     * @notice Gets a person's home city
     */
    function getHomeCity(address _person) public view returns (string memory) {
        return people[_person].homeAddress.city;
    }
}
