
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-FACILITY (err u2))
(define-constant ERR-INVALID-ASSESSMENT (err u3))
(define-constant ERR-INVALID-SCORE (err u4))

(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    facility-type: (string-ascii 50),
    manager: principal,
    registration-date: uint
  }
)

(define-map sanitation-assessments
  { assessment-id: uint }
  {
    facility-id: uint,
    assessment-date: uint,
    cleanliness-score: uint,
    pest-control-score: uint,
    documentation-score: uint,
    overall-status: (string-ascii 20)
  }
)

(define-map validation-records
  { validation-id: uint }
  {
    assessment-id: uint,
    validator: principal,
    validation-date: uint,
    cleaning-effectiveness: uint,
    approved: bool
  }
)

(define-data-var facility-counter uint u0)
(define-data-var assessment-counter uint u0)
(define-data-var validation-counter uint u0)

(define-public (register-facility
  (name (string-ascii 100))
  (location (string-ascii 100))
  (facility-type (string-ascii 50))
)
  (begin
    (let (
      (facility-id (var-get facility-counter))
    )
      (map-insert facilities
        { facility-id: facility-id }
        {
          name: name,
          location: location,
          facility-type: facility-type,
          manager: tx-sender,
          registration-date: u0
        }
      )
      (var-set facility-counter (+ facility-id u1))
      (ok facility-id)
    )
  )
)

(define-public (conduct-sanitation-assessment
  (facility-id uint)
  (cleanliness uint)
  (pest-control uint)
  (documentation uint)
)
  (begin
    (asserts! (is-some (map-get? facilities { facility-id: facility-id })) ERR-INVALID-FACILITY)
    (asserts! (<= cleanliness u100) ERR-INVALID-SCORE)
    (asserts! (<= pest-control u100) ERR-INVALID-SCORE)
    (asserts! (<= documentation u100) ERR-INVALID-SCORE)
    (let (
      (assessment-id (var-get assessment-counter))
      (avg-score (/ (+ cleanliness (+ pest-control documentation)) u3))
    )
      (map-insert sanitation-assessments
        { assessment-id: assessment-id }
        {
          facility-id: facility-id,
          assessment-date: u0,
          cleanliness-score: cleanliness,
          pest-control-score: pest-control,
          documentation-score: documentation,
          overall-status: "pending-validation"
        }
      )
      (var-set assessment-counter (+ assessment-id u1))
      (ok assessment-id)
    )
  )
)

(define-public (validate-cleaning
  (assessment-id uint)
  (effectiveness uint)
  (approved bool)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? sanitation-assessments { assessment-id: assessment-id })) ERR-INVALID-ASSESSMENT)
    (asserts! (<= effectiveness u100) ERR-INVALID-SCORE)
    (let (
      (validation-id (var-get validation-counter))
    )
      (map-insert validation-records
        { validation-id: validation-id }
        {
          assessment-id: assessment-id,
          validator: tx-sender,
          validation-date: u0,
          cleaning-effectiveness: effectiveness,
          approved: approved
        }
      )
      (var-set validation-counter (+ validation-id u1))
      (ok validation-id)
    )
  )
)

(define-public (develop-training-program (facility-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? facilities { facility-id: facility-id })) ERR-INVALID-FACILITY)
    (ok true)
  )
)

(define-read-only (get-facility (facility-id uint))
  (map-get? facilities { facility-id: facility-id })
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? sanitation-assessments { assessment-id: assessment-id })
)

(define-read-only (get-validation (validation-id uint))
  (map-get? validation-records { validation-id: validation-id })
)

(define-read-only (get-facility-count)
  (ok (var-get facility-counter))
)

(define-read-only (get-assessment-count)
  (ok (var-get assessment-counter))
)

