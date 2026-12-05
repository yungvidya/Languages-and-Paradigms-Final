#lang racket
(require racket/format)
;; Filename: academic.rkt
;; Description: Functional academic-record analysis for the university registration system
;; Author: Jayden Goins
;; Date Modified: 12/04/2026

;; Each academic record is: (course-id numerical-grade credits)
(define alice-grades
  '((cs101 95 3)
    (cs102 85 3)
    (math101 90 3)
    (math201 80 3)))

(define bob-grades
  '((cs101 75 3)
    (math101 65 3)
    (cs102 55 3)))

(define charlie-grades
  '((cs101 88 3)
    (cs102 92 3)
    (cs201 85 3)
    (math101 78 3)
    (math201 90 3)))

(define diana-grades
  '((cs101 50 3)
    (math101 70 3)))

;; -----------------------------------------------------------------------------
;; Pure grade conversion functions
;; -----------------------------------------------------------------------------
(define (letter-grade grade)
  (cond
    [(>= grade 90) "A"]
    [(>= grade 80) "B"]
    [(>= grade 70) "C"]
    [(>= grade 60) "D"]
    [else "F"]))

(define (grade-points grade)
  (cond
    [(>= grade 90) 4.0]
    [(>= grade 80) 3.0]
    [(>= grade 70) 2.0]
    [(>= grade 60) 1.0]
    [else 0.0]))

;; -----------------------------------------------------------------------------
;; Recursive functions. These intentionally do not use map, filter, foldl,
;; length, sum, or explicit loops.
;; -----------------------------------------------------------------------------
(define (count-courses records)
  (if (null? records)
      0
      (+ 1 (count-courses (cdr records)))))

(define (total-credits records)
  (if (null? records)
      0
      (+ (third (car records))
         (total-credits (cdr records)))))

(define (earned-credits records)
  (cond
    [(null? records) 0]
    [(>= (second (car records)) 60)
     (+ (third (car records)) (earned-credits (cdr records)))]
    [else (earned-credits (cdr records))]))

;; -----------------------------------------------------------------------------
;; Higher-order list functions
;; -----------------------------------------------------------------------------
(define (extract-grades records)
  (map (lambda (record) (second record)) records))

(define (passed-courses records)
  (filter (lambda (record) (>= (second record) 60)) records))

(define (failed-courses records)
  (filter (lambda (record) (< (second record) 60)) records))

(define (honor-courses records)
  (filter (lambda (record) (>= (second record) 90)) records))

;; Separate helper makes calculate-average a composition of extraction and
;; a fold-based average calculation.
(define (average-grades grades)
  (if (null? grades)
      0
      (/ (foldl (lambda (grade total) (+ total grade)) 0 grades)
         (length grades))))

(define calculate-average
  (compose average-grades extract-grades))

(define (apply-to-grades func records)
  (map func (extract-grades records)))

;; -----------------------------------------------------------------------------
;; GPA uses grade-points, map, and foldl. Failed courses remain in the data
;; and contribute 0.0 points while their credits remain in the denominator.
;; -----------------------------------------------------------------------------
(define (calculate-gpa records)
  (if (null? records)
      0
      (let* ([weighted-points
              (map (lambda (record)
                     (* (grade-points (second record)) (third record)))
                   records)]
             [quality-points
              (foldl (lambda (points total) (+ total points))
                     0
                     weighted-points)]
             [attempted-credits
              (foldl (lambda (record total)
                       (+ total (third record)))
                     0
                     records)])
        (/ quality-points attempted-credits))))

(define (academic-standing records)
  (if (null? records)
      "No Records"
      (let ([gpa (calculate-gpa records)])
        (cond
          [(>= gpa 3.50) "Excellent"]
          [(>= gpa 3.00) "Good"]
          [(>= gpa 2.00) "Satisfactory"]
          [else "Academic Probation"]))))

(define (format-gpa records)
  (~r (calculate-gpa records) #:precision '(= 2)))

;; A compact summary procedure for trying the functions in the REPL.
(define (print-student-summary student-name records)
  (printf "~a\n" student-name)
  (printf "  Average: ~a\n" (~r (calculate-average records) #:precision '(= 2)))
  (printf "  GPA: ~a\n" (format-gpa records))
  (printf "  Earned credits: ~a\n" (earned-credits records))
  (printf "  Standing: ~a\n" (academic-standing records)))

;; Run these examples in DrRacket or the Racket REPL:
;; (calculate-average alice-grades)      ; 87.5
;; (calculate-gpa alice-grades)          ; 3.5
;; (calculate-gpa bob-grades)            ; 1.0
;; (calculate-gpa charlie-grades)        ; 3.2 from the stated grade-point policy
;; (calculate-gpa diana-grades)          ; 1.0
;; (count-courses '())                   ; 0
;; (total-credits '())                   ; 0
;; (earned-credits '())                  ; 0
;; (apply-to-grades (lambda (grade) (+ grade 5)) alice-grades)
;; (print-student-summary "Alice" alice-grades)
