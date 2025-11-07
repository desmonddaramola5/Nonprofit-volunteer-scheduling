;; Volunteer Scheduler Contract
;; Manages volunteer assignments, tracks hours, verifies certifications, coordinates training, and recognizes service milestones

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-shift-full (err u105))
(define-constant err-already-assigned (err u106))
(define-constant err-not-qualified (err u107))
(define-constant err-shift-completed (err u108))
(define-constant err-certification-expired (err u109))

;; Data Variables
(define-data-var next-org-id uint u1)
(define-data-var next-volunteer-id uint u1)
(define-data-var next-shift-id uint u1)
(define-data-var next-certification-id uint u1)

;; Data Maps

;; Organization profiles
(define-map organizations
  { org-id: uint }
  {
    name: (string-ascii 100),
    admin: principal,
    verified: bool,
    total-shifts: uint,
    active: bool
  }
)

;; Volunteer profiles
(define-map volunteers
  { volunteer-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    total-hours: uint,
    shifts-completed: uint,
    active: bool,
    registration-block: uint
  }
)

;; Volunteer skills
(define-map volunteer-skills
  { volunteer-id: uint, skill-name: (string-ascii 50) }
  { has-skill: bool }
)

;; Shifts
(define-map shifts
  { shift-id: uint }
  {
    org-id: uint,
    title: (string-ascii 100),
    required-volunteers: uint,
    assigned-volunteers: uint,
    hours: uint,
    start-block: uint,
    end-block: uint,
    completed: bool,
    cancelled: bool
  }
)

;; Shift requirements
(define-map shift-requirements
  { shift-id: uint, requirement: (string-ascii 50) }
  { required: bool }
)

;; Shift assignments
(define-map shift-assignments
  { shift-id: uint, volunteer-id: uint }
  {
    assigned: bool,
    completed: bool,
    hours-verified: bool,
    assignment-block: uint
  }
)

;; Certifications
(define-map certifications
  { certification-id: uint }
  {
    volunteer-id: uint,
    cert-type: (string-ascii 50),
    issued-block: uint,
    expiry-block: uint,
    verified: bool
  }
)

;; Volunteer certifications lookup
(define-map volunteer-certifications
  { volunteer-id: uint, cert-type: (string-ascii 50) }
  { certification-id: uint }
)

;; Service milestones
(define-map milestones
  { volunteer-id: uint, milestone-hours: uint }
  {
    achieved: bool,
    achievement-block: uint
  }
)

;; Principal to volunteer ID mapping
(define-map principal-to-volunteer
  { wallet: principal }
  { volunteer-id: uint }
)

;; Principal to organization ID mapping
(define-map principal-to-org
  { admin: principal }
  { org-id: uint }
)

;; Read-only functions

(define-read-only (get-organization (org-id uint))
  (map-get? organizations { org-id: org-id })
)

(define-read-only (get-volunteer (volunteer-id uint))
  (map-get? volunteers { volunteer-id: volunteer-id })
)

(define-read-only (get-volunteer-by-principal (wallet principal))
  (match (map-get? principal-to-volunteer { wallet: wallet })
    volunteer-info (map-get? volunteers { volunteer-id: (get volunteer-id volunteer-info) })
    none
  )
)

(define-read-only (get-shift (shift-id uint))
  (map-get? shifts { shift-id: shift-id })
)

(define-read-only (get-shift-assignment (shift-id uint) (volunteer-id uint))
  (map-get? shift-assignments { shift-id: shift-id, volunteer-id: volunteer-id })
)

(define-read-only (has-skill (volunteer-id uint) (skill-name (string-ascii 50)))
  (default-to false (get has-skill (map-get? volunteer-skills { volunteer-id: volunteer-id, skill-name: skill-name })))
)

(define-read-only (has-certification (volunteer-id uint) (cert-type (string-ascii 50)))
  (match (map-get? volunteer-certifications { volunteer-id: volunteer-id, cert-type: cert-type })
    cert-info 
      (match (map-get? certifications { certification-id: (get certification-id cert-info) })
        cert (and (get verified cert) (> (get expiry-block cert) block-height))
        false
      )
    false
  )
)

(define-read-only (get-milestone (volunteer-id uint) (milestone-hours uint))
  (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: milestone-hours })
)

;; Public functions

;; Register organization
(define-public (register-organization (name (string-ascii 100)))
  (let
    (
      (org-id (var-get next-org-id))
    )
    (asserts! (is-none (map-get? principal-to-org { admin: tx-sender })) err-already-exists)
    (map-set organizations
      { org-id: org-id }
      {
        name: name,
        admin: tx-sender,
        verified: false,
        total-shifts: u0,
        active: true
      }
    )
    (map-set principal-to-org { admin: tx-sender } { org-id: org-id })
    (var-set next-org-id (+ org-id u1))
    (ok org-id)
  )
)

;; Register volunteer
(define-public (register-volunteer (name (string-ascii 100)))
  (let
    (
      (volunteer-id (var-get next-volunteer-id))
    )
    (asserts! (is-none (map-get? principal-to-volunteer { wallet: tx-sender })) err-already-exists)
    (map-set volunteers
      { volunteer-id: volunteer-id }
      {
        wallet: tx-sender,
        name: name,
        total-hours: u0,
        shifts-completed: u0,
        active: true,
        registration-block: block-height
      }
    )
    (map-set principal-to-volunteer { wallet: tx-sender } { volunteer-id: volunteer-id })
    (var-set next-volunteer-id (+ volunteer-id u1))
    (ok volunteer-id)
  )
)

;; Add skill to volunteer
(define-public (add-volunteer-skill (volunteer-id uint) (skill-name (string-ascii 50)))
  (let
    (
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get wallet volunteer)) err-unauthorized)
    (map-set volunteer-skills
      { volunteer-id: volunteer-id, skill-name: skill-name }
      { has-skill: true }
    )
    (ok true)
  )
)

;; Create shift
(define-public (create-shift 
  (title (string-ascii 100))
  (required-volunteers uint)
  (hours uint)
  (start-block uint)
  (end-block uint)
  )
  (let
    (
      (shift-id (var-get next-shift-id))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
      (org (unwrap! (map-get? organizations { org-id: (get org-id org-info) }) err-not-found))
    )
    (asserts! (get active org) err-unauthorized)
    (asserts! (and (> required-volunteers u0) (> hours u0)) err-invalid-params)
    (asserts! (> end-block start-block) err-invalid-params)
    (map-set shifts
      { shift-id: shift-id }
      {
        org-id: (get org-id org-info),
        title: title,
        required-volunteers: required-volunteers,
        assigned-volunteers: u0,
        hours: hours,
        start-block: start-block,
        end-block: end-block,
        completed: false,
        cancelled: false
      }
    )
    (map-set organizations
      { org-id: (get org-id org-info) }
      (merge org { total-shifts: (+ (get total-shifts org) u1) })
    )
    (var-set next-shift-id (+ shift-id u1))
    (ok shift-id)
  )
)

;; Add requirement to shift
(define-public (add-shift-requirement (shift-id uint) (requirement (string-ascii 50)))
  (let
    (
      (shift (unwrap! (map-get? shifts { shift-id: shift-id }) err-not-found))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
    )
    (asserts! (is-eq (get org-id shift) (get org-id org-info)) err-unauthorized)
    (asserts! (not (get completed shift)) err-shift-completed)
    (map-set shift-requirements
      { shift-id: shift-id, requirement: requirement }
      { required: true }
    )
    (ok true)
  )
)

;; Assign volunteer to shift
(define-public (assign-to-shift (shift-id uint) (volunteer-id uint))
  (let
    (
      (shift (unwrap! (map-get? shifts { shift-id: shift-id }) err-not-found))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
      (existing-assignment (map-get? shift-assignments { shift-id: shift-id, volunteer-id: volunteer-id }))
    )
    (asserts! (is-eq tx-sender (get wallet volunteer)) err-unauthorized)
    (asserts! (get active volunteer) err-unauthorized)
    (asserts! (not (get completed shift)) err-shift-completed)
    (asserts! (not (get cancelled shift)) err-shift-completed)
    (asserts! (is-none existing-assignment) err-already-assigned)
    (asserts! (< (get assigned-volunteers shift) (get required-volunteers shift)) err-shift-full)
    (map-set shift-assignments
      { shift-id: shift-id, volunteer-id: volunteer-id }
      {
        assigned: true,
        completed: false,
        hours-verified: false,
        assignment-block: block-height
      }
    )
    (map-set shifts
      { shift-id: shift-id }
      (merge shift { assigned-volunteers: (+ (get assigned-volunteers shift) u1) })
    )
    (ok true)
  )
)

;; Complete shift and record hours
(define-public (complete-shift (shift-id uint) (volunteer-id uint))
  (let
    (
      (shift (unwrap! (map-get? shifts { shift-id: shift-id }) err-not-found))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
      (assignment (unwrap! (map-get? shift-assignments { shift-id: shift-id, volunteer-id: volunteer-id }) err-not-found))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
    )
    (asserts! (is-eq (get org-id shift) (get org-id org-info)) err-unauthorized)
    (asserts! (get assigned assignment) err-not-found)
    (asserts! (not (get completed assignment)) err-shift-completed)
    (map-set shift-assignments
      { shift-id: shift-id, volunteer-id: volunteer-id }
      (merge assignment { completed: true, hours-verified: true })
    )
    (let
      (
        (new-total-hours (+ (get total-hours volunteer) (get hours shift)))
      )
      (map-set volunteers
        { volunteer-id: volunteer-id }
        (merge volunteer {
          total-hours: new-total-hours,
          shifts-completed: (+ (get shifts-completed volunteer) u1)
        })
      )
      (check-and-award-milestones volunteer-id new-total-hours)
      (ok true)
    )
  )
)

;; Add certification to volunteer
(define-public (add-certification 
  (volunteer-id uint)
  (cert-type (string-ascii 50))
  (expiry-block uint)
  )
  (let
    (
      (certification-id (var-get next-certification-id))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get wallet volunteer)) err-unauthorized)
    (asserts! (> expiry-block block-height) err-invalid-params)
    (map-set certifications
      { certification-id: certification-id }
      {
        volunteer-id: volunteer-id,
        cert-type: cert-type,
        issued-block: block-height,
        expiry-block: expiry-block,
        verified: false
      }
    )
    (map-set volunteer-certifications
      { volunteer-id: volunteer-id, cert-type: cert-type }
      { certification-id: certification-id }
    )
    (var-set next-certification-id (+ certification-id u1))
    (ok certification-id)
  )
)

;; Verify certification (organization admin only)
(define-public (verify-certification (certification-id uint))
  (let
    (
      (cert (unwrap! (map-get? certifications { certification-id: certification-id }) err-not-found))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
    )
    (map-set certifications
      { certification-id: certification-id }
      (merge cert { verified: true })
    )
    (ok true)
  )
)

;; Cancel shift
(define-public (cancel-shift (shift-id uint))
  (let
    (
      (shift (unwrap! (map-get? shifts { shift-id: shift-id }) err-not-found))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
    )
    (asserts! (is-eq (get org-id shift) (get org-id org-info)) err-unauthorized)
    (asserts! (not (get completed shift)) err-shift-completed)
    (map-set shifts
      { shift-id: shift-id }
      (merge shift { cancelled: true })
    )
    (ok true)
  )
)

;; Mark shift as completed
(define-public (mark-shift-completed (shift-id uint))
  (let
    (
      (shift (unwrap! (map-get? shifts { shift-id: shift-id }) err-not-found))
      (org-info (unwrap! (map-get? principal-to-org { admin: tx-sender }) err-unauthorized))
    )
    (asserts! (is-eq (get org-id shift) (get org-id org-info)) err-unauthorized)
    (asserts! (not (get completed shift)) err-shift-completed)
    (asserts! (not (get cancelled shift)) err-shift-completed)
    (map-set shifts
      { shift-id: shift-id }
      (merge shift { completed: true })
    )
    (ok true)
  )
)

;; Private functions

(define-private (check-and-award-milestones (volunteer-id uint) (total-hours uint))
  (begin
    (if (and (>= total-hours u25) (is-none (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: u25 })))
      (map-set milestones { volunteer-id: volunteer-id, milestone-hours: u25 } { achieved: true, achievement-block: block-height })
      true
    )
    (if (and (>= total-hours u50) (is-none (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: u50 })))
      (map-set milestones { volunteer-id: volunteer-id, milestone-hours: u50 } { achieved: true, achievement-block: block-height })
      true
    )
    (if (and (>= total-hours u100) (is-none (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: u100 })))
      (map-set milestones { volunteer-id: volunteer-id, milestone-hours: u100 } { achieved: true, achievement-block: block-height })
      true
    )
    (if (and (>= total-hours u250) (is-none (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: u250 })))
      (map-set milestones { volunteer-id: volunteer-id, milestone-hours: u250 } { achieved: true, achievement-block: block-height })
      true
    )
    (if (and (>= total-hours u500) (is-none (map-get? milestones { volunteer-id: volunteer-id, milestone-hours: u500 })))
      (map-set milestones { volunteer-id: volunteer-id, milestone-hours: u500 } { achieved: true, achievement-block: block-height })
      true
    )
    true
  )
)


;; title: volunteer-scheduler
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

