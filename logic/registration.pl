% Filename: registration.pl
% Description: Prolog knowledge base and rules for the university registration system
% Author: Jayden Goins
% Date Modified: 12/04/2026
%
% Load in SWI-Prolog with: ?- [registration].

% -----------------------------------------------------------------------------
% Students
% -----------------------------------------------------------------------------
student(s001, alice).
student(s002, bob).
student(s003, charlie).
student(s004, diana).

% -----------------------------------------------------------------------------
% Courses: course(CourseID, CourseName, Credits).
% -----------------------------------------------------------------------------
course(cs101, introduction_to_programming, 3).
course(cs102, data_structures, 3).
course(cs201, computer_organization, 3).
course(cs202, programming_languages, 3).
course(cs301, operating_systems, 3).
course(cs302, artificial_intelligence, 3).
course(cs303, machine_learning, 3).
course(math101, college_mathematics, 3).
course(math201, linear_algebra, 3).
course(web101, web_development, 3).

% -----------------------------------------------------------------------------
% Immediate prerequisites: prerequisite(Course, RequiredCourse).
% -----------------------------------------------------------------------------
prerequisite(cs102, cs101).
prerequisite(cs201, cs101).
prerequisite(cs202, cs102).
prerequisite(cs301, cs102).
prerequisite(cs301, cs201).
prerequisite(cs302, cs102).
prerequisite(cs302, math201).
prerequisite(cs303, cs302).
prerequisite(cs303, math201).
prerequisite(math201, math101).

% -----------------------------------------------------------------------------
% Recorded grades: grade(StudentID, CourseID, NumericalGrade).
% -----------------------------------------------------------------------------
grade(s001, cs101, 95).
grade(s001, cs102, 85).
grade(s001, math101, 90).
grade(s001, math201, 80).

grade(s002, cs101, 75).
grade(s002, math101, 65).
grade(s002, cs102, 55).

grade(s003, cs101, 88).
grade(s003, cs102, 92).
grade(s003, cs201, 85).
grade(s003, math101, 78).
grade(s003, math201, 90).

grade(s004, cs101, 50).
grade(s004, math101, 70).

% -----------------------------------------------------------------------------
% Logical rules
% -----------------------------------------------------------------------------

% A student passes a course with a recorded grade of at least 60.
passed(Student, Course) :-
    student(Student, _),
    course(Course, _, _),
    grade(Student, Course, Grade),
    Grade >= 60.

% A student fails a course with a recorded grade below 60.
failed(Student, Course) :-
    student(Student, _),
    course(Course, _, _),
    grade(Student, Course, Grade),
    Grade < 60.

% A course has at least one immediate prerequisite.
has_prerequisite(Course) :-
    prerequisite(Course, _).

% Find an immediate prerequisite the student has not passed.
missing_prerequisite(Student, Course, Prerequisite) :-
    student(Student, _),
    course(Course, _, _),
    prerequisite(Course, Prerequisite),
    \+ passed(Student, Prerequisite).

% Eligibility requires known student/course, no prior passing grade,
% and no missing immediate prerequisites.
eligible(Student, Course) :-
    student(Student, _),
    course(Course, _, _),
    \+ passed(Student, Course),
    \+ missing_prerequisite(Student, Course, _).

% Two different students are classmates if both have a grade in a common course.
classmate(Student1, Student2) :-
    student(Student1, _),
    student(Student2, _),
    Student1 \= Student2,
    grade(Student1, Course, _),
    grade(Student2, Course, _).

% Recursive prerequisite closure: direct prerequisites are the base case;
% the recursive clause follows a prerequisite's own prerequisite chain.
required_before(Course, Prerequisite) :-
    prerequisite(Course, Prerequisite).
required_before(Course, Prerequisite) :-
    prerequisite(Course, Intermediate),
    required_before(Intermediate, Prerequisite).

% Useful example queries:
% ?- passed(s001, cs101).
% ?- failed(s002, cs102).
% ?- eligible(s001, cs302).
% ?- missing_prerequisite(s002, cs302, X).
% ?- required_before(cs303, X).
% ?- eligible(s001, X).
% ?- classmate(s001, s003).
