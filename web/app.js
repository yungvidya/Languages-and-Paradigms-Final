// Filename: app.js
// Description: Interactive student information and course eligibility behavior
// Author: Jayden Goins
// Date Modified: 12/04/2026

const students = [
  { id: "s001", name: "Alice", courses: ["CS101", "CS102", "MATH101", "MATH201"], grades: [95, 85, 90, 80] },
  { id: "s002", name: "Bob", courses: ["CS101", "MATH101", "CS102"], grades: [75, 65, 55] },
  { id: "s003", name: "Charlie", courses: ["CS101", "CS102", "CS201", "MATH101", "MATH201"], grades: [88, 92, 85, 78, 90] },
  { id: "s004", name: "Diana", courses: ["CS101", "MATH101"], grades: [50, 70] }
];

const courses = [
  { id: "CS101", name: "Introduction to Programming", credits: 3 },
  { id: "CS102", name: "Data Structures", credits: 3 },
  { id: "CS201", name: "Computer Organization", credits: 3 },
  { id: "CS202", name: "Programming Languages", credits: 3 },
  { id: "CS301", name: "Operating Systems", credits: 3 },
  { id: "CS302", name: "Artificial Intelligence", credits: 3 },
  { id: "CS303", name: "Machine Learning", credits: 3 },
  { id: "MATH101", name: "College Mathematics", credits: 3 },
  { id: "MATH201", name: "Linear Algebra", credits: 3 },
  { id: "WEB101", name: "Web Development", credits: 3 }
];

const prerequisites = {
  CS101: [],
  CS102: ["CS101"],
  CS201: ["CS101"],
  CS202: ["CS102"],
  CS301: ["CS102", "CS201"],
  CS302: ["CS102", "MATH201"],
  CS303: ["CS302", "MATH201"],
  MATH101: [],
  MATH201: ["MATH101"],
  WEB101: []
};

// Find a student by the selected student ID.
function getStudent(id) {
  return students.find((student) => student.id === id) || null;
}

// Convert a numerical grade to the project's grade-point scale.
function gradePoints(grade) {
  if (grade >= 90) return 4.0;
  if (grade >= 80) return 3.0;
  if (grade >= 70) return 2.0;
  if (grade >= 60) return 1.0;
  return 0.0;
}

// Calculate the arithmetic average of the numerical grades.
function calculateAverage(grades) {
  if (!Array.isArray(grades) || grades.length === 0) return 0;
  const total = grades.reduce((sum, grade) => sum + Number(grade), 0);
  return total / grades.length;
}

// GPA is credit-weighted. Failed grades remain attempted and count as 0 points.
function calculateGPA(grades, creditValues = []) {
  if (!Array.isArray(grades) || grades.length === 0) return 0;
  const credits = grades.map((_, index) => Number(creditValues[index] ?? 3));
  const qualityPoints = grades.reduce(
    (total, grade, index) => total + gradePoints(Number(grade)) * credits[index],
    0
  );
  const attemptedCredits = credits.reduce((total, credit) => total + credit, 0);
  return attemptedCredits === 0 ? 0 : qualityPoints / attemptedCredits;
}

function hasPassed(student, course) {
  const courseIndex = student.courses.indexOf(course);
  return courseIndex !== -1 && student.grades[courseIndex] >= 60;
}

function passedPrerequisites(student, course) {
  const required = prerequisites[course] || [];
  return required.filter((requiredCourse) => !hasPassed(student, requiredCourse));
}

// Return a result object so the UI can display a clear reason for the decision.
function checkEligibility(student, course) {
  if (!student || !courses.some((item) => item.id === course)) {
    return { eligible: false, reason: "Select a valid student and course." };
  }
  if (hasPassed(student, course)) {
    return { eligible: false, reason: `${student.name} has already passed ${course}. Courses already passed cannot be registered for again.` };
  }
  const missing = passedPrerequisites(student, course);
  if (missing.length > 0) {
    return { eligible: false, reason: `Missing prerequisite${missing.length > 1 ? "s" : ""}: ${missing.join(" and ")}.` , missing };
  }
  return { eligible: true, reason: `${student.name} has satisfied the requirements for ${course}.`, missing: [] };
}

function addMetric(container, label, value) {
  const metric = document.createElement("div");
  metric.className = "metric";
  const caption = document.createElement("span");
  caption.textContent = label;
  const amount = document.createElement("strong");
  amount.textContent = value;
  metric.appendChild(caption);
  metric.appendChild(amount);
  container.appendChild(metric);
}

function showInformation() {
  const studentId = document.querySelector("#student-select").value;
  const student = getStudent(studentId);
  const output = document.querySelector("#student-output");
  output.textContent = "";

  if (!student) {
    output.textContent = "Student not found.";
    return;
  }

  const gpa = calculateGPA(student.grades);
  const average = calculateAverage(student.grades);
  const summary = document.createElement("div");
  summary.className = "student-summary";
  addMetric(summary, "Student", student.name);
  addMetric(summary, "Average grade", average.toFixed(2));
  addMetric(summary, "GPA", gpa.toFixed(2));
  output.appendChild(summary);

  const heading = document.createElement("h3");
  heading.className = "record-title";
  heading.textContent = `Course grades for ${student.name} (${student.id})`;
  output.appendChild(heading);

  const tableWrap = document.createElement("div");
  tableWrap.className = "table-wrap";
  const table = document.createElement("table");
  const thead = document.createElement("thead");
  const headerRow = document.createElement("tr");
  ["Course", "Course name", "Grade", "Result"].forEach((headingText) => {
    const th = document.createElement("th");
    th.textContent = headingText;
    headerRow.appendChild(th);
  });
  thead.appendChild(headerRow);
  table.appendChild(thead);

  const tbody = document.createElement("tbody");
  student.courses.forEach((courseId, index) => {
    const course = courses.find((item) => item.id === courseId);
    const grade = student.grades[index];
    const row = document.createElement("tr");
    const values = [courseId, course ? course.name : "Unknown course", String(grade)];
    values.forEach((value) => {
      const cell = document.createElement("td");
      cell.textContent = value;
      row.appendChild(cell);
    });
    const resultCell = document.createElement("td");
    resultCell.textContent = grade >= 60 ? "Passed" : "Failed";
    resultCell.className = grade >= 60 ? "grade-pass" : "grade-fail";
    row.appendChild(resultCell);
    tbody.appendChild(row);
  });
  table.appendChild(tbody);
  tableWrap.appendChild(table);
  output.appendChild(tableWrap);

  let failed = student.courses.filter((courseId, index) => student.grades[index] < 60);
  const failedLine = document.createElement("p");
  failedLine.className = "failed-line";
  if (failed.length > 0) {
    failedLine.textContent = "Failed courses: ";
    const failedNames = document.createElement("strong");
    failedNames.textContent = failed.join(", ");
    failedLine.appendChild(failedNames);
  } else {
    failedLine.textContent = "Failed courses: None";
  }
  output.appendChild(failedLine);
}

function displayEligibility() {
  const studentId = document.querySelector("#eligibility-student").value;
  const courseId = document.querySelector("#course-select").value;
  const resultElement = document.querySelector("#eligibility-result");
  const student = getStudent(studentId);
  const result = checkEligibility(student, courseId);

  resultElement.textContent = "";
  resultElement.className = result.eligible ? "result-message success" : "result-message error";
  const status = document.createElement("strong");
  status.textContent = result.eligible ? "Eligible" : "Not eligible";
  const detail = document.createElement("span");
  detail.textContent = result.reason;
  resultElement.appendChild(status);
  resultElement.appendChild(detail);
}

// Keep the browser responsive; prevent form submission from refreshing the page.
document.querySelector("#student-form").addEventListener("submit", (event) => {
  event.preventDefault();
  showInformation();
});

document.querySelector("#eligibility-form").addEventListener("submit", (event) => {
  event.preventDefault();
  displayEligibility();
});

// Initialize the first student's information for a useful page on initial load.
showInformation();
