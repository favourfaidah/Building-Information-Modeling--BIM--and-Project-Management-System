;; BIM Core Contract
;; Manages core building information modeling data, project registration, and design changes

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-PROJECT-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-DESIGN-NOT-FOUND (err u104))
(define-constant ERR-ALREADY-APPROVED (err u105))
(define-constant ERR-INSUFFICIENT-APPROVALS (err u106))

;; Data structures
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    location: (string-ascii 200),
    project-type: (string-ascii 50),
    total-budget: uint,
    created-at: uint,
    status: (string-ascii 20),
    description: (string-ascii 500)
  }
)

(define-map building-components
  { project-id: uint, component-id: uint }
  {
    component-type: (string-ascii 50),
    specifications: (string-ascii 1000),
    dimensions: (string-ascii 200),
    materials: (string-ascii 300),
    cost-estimate: uint,
    installation-date: (optional uint),
    status: (string-ascii 20)
  }
)

(define-map design-changes
  { project-id: uint, change-id: uint }
  {
    description: (string-ascii 1000),
    requested-by: principal,
    change-type: (string-ascii 50),
    cost-impact: int,
    timeline-impact: int,
    status: (string-ascii 20),
    created-at: uint,
    approved-by: (list 10 principal),
    required-approvals: uint
  }
)

(define-map project-permissions
  { project-id: uint, user: principal }
  {
    role: (string-ascii 20),
    permissions: (list 10 (string-ascii 30)),
    granted-by: principal,
    granted-at: uint
  }
)

;; Data variables
(define-data-var next-project-id uint u1)
(define-data-var next-component-id uint u1)
(define-data-var next-change-id uint u1)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-building-component (project-id uint) (component-id uint))
  (map-get? building-components { project-id: project-id, component-id: component-id })
)

(define-read-only (get-design-change (project-id uint) (change-id uint))
  (map-get? design-changes { project-id: project-id, change-id: change-id })
)

(define-read-only (get-user-permissions (project-id uint) (user principal))
  (map-get? project-permissions { project-id: project-id, user: user })
)

(define-read-only (has-permission (project-id uint) (user principal) (permission (string-ascii 30)))
  (match (get-user-permissions project-id user)
    user-perms (is-some (index-of (get permissions user-perms) permission))
    false
  )
)

(define-read-only (is-project-owner (project-id uint) (user principal))
  (match (get-project project-id)
    project (is-eq (get owner project) user)
    false
  )
)

(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

;; Private functions
(define-private (is-authorized (project-id uint) (user principal) (required-permission (string-ascii 30)))
  (or
    (is-project-owner project-id user)
    (has-permission project-id user required-permission)
  )
)

;; Public functions
(define-public (create-project
  (name (string-ascii 100))
  (location (string-ascii 200))
  (project-type (string-ascii 50))
  (total-budget uint)
  (description (string-ascii 500))
)
  (let ((project-id (var-get next-project-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (> total-budget u0) ERR-INVALID-INPUT)

    (map-set projects
      { project-id: project-id }
      {
        name: name,
        owner: tx-sender,
        location: location,
        project-type: project-type,
        total-budget: total-budget,
        created-at: block-height,
        status: "planning",
        description: description
      }
    )

    ;; Grant full permissions to project owner
    (map-set project-permissions
      { project-id: project-id, user: tx-sender }
      {
        role: "owner",
        permissions: (list "read" "write" "approve" "manage-users" "manage-budget"),
        granted-by: tx-sender,
        granted-at: block-height
      }
    )

    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

(define-public (add-building-component
  (project-id uint)
  (component-type (string-ascii 50))
  (specifications (string-ascii 1000))
  (dimensions (string-ascii 200))
  (materials (string-ascii 300))
  (cost-estimate uint)
)
  (let ((component-id (var-get next-component-id)))
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-authorized project-id tx-sender "write") ERR-NOT-AUTHORIZED)
    (asserts! (> (len component-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len specifications) u0) ERR-INVALID-INPUT)

    (map-set building-components
      { project-id: project-id, component-id: component-id }
      {
        component-type: component-type,
        specifications: specifications,
        dimensions: dimensions,
        materials: materials,
        cost-estimate: cost-estimate,
        installation-date: none,
        status: "planned"
      }
    )

    (var-set next-component-id (+ component-id u1))
    (ok component-id)
  )
)

(define-public (update-component-status
  (project-id uint)
  (component-id uint)
  (new-status (string-ascii 20))
  (installation-date (optional uint))
)
  (begin
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-authorized project-id tx-sender "write") ERR-NOT-AUTHORIZED)
    (asserts! (is-some (get-building-component project-id component-id)) ERR-INVALID-INPUT)

    (match (get-building-component project-id component-id)
      component (map-set building-components
        { project-id: project-id, component-id: component-id }
        (merge component {
          status: new-status,
          installation-date: installation-date
        })
      )
      false
    )
    (ok true)
  )
)

(define-public (request-design-change
  (project-id uint)
  (description (string-ascii 1000))
  (change-type (string-ascii 50))
  (cost-impact int)
  (timeline-impact int)
  (required-approvals uint)
)
  (let ((change-id (var-get next-change-id)))
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-authorized project-id tx-sender "write") ERR-NOT-AUTHORIZED)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> required-approvals u0) ERR-INVALID-INPUT)
    (asserts! (< required-approvals u11) ERR-INVALID-INPUT)

    (map-set design-changes
      { project-id: project-id, change-id: change-id }
      {
        description: description,
        requested-by: tx-sender,
        change-type: change-type,
        cost-impact: cost-impact,
        timeline-impact: timeline-impact,
        status: "pending",
        created-at: block-height,
        approved-by: (list),
        required-approvals: required-approvals
      }
    )

    (var-set next-change-id (+ change-id u1))
    (ok change-id)
  )
)

(define-public (approve-design-change (project-id uint) (change-id uint))
  (begin
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-authorized project-id tx-sender "approve") ERR-NOT-AUTHORIZED)

    (match (get-design-change project-id change-id)
      change (let ((current-approvals (get approved-by change))
                   (required-approvals (get required-approvals change)))
        (asserts! (is-eq (get status change) "pending") ERR-ALREADY-APPROVED)
        (asserts! (is-none (index-of current-approvals tx-sender)) ERR-ALREADY-APPROVED)

        (let ((new-approvals (unwrap! (as-max-len? (append current-approvals tx-sender) u10) ERR-INVALID-INPUT))
              (approval-count (len new-approvals))
              (new-status (if (>= approval-count required-approvals) "approved" "pending")))

          (map-set design-changes
            { project-id: project-id, change-id: change-id }
            (merge change {
              approved-by: new-approvals,
              status: new-status
            })
          )
          (ok new-status)
        )
      )
      ERR-DESIGN-NOT-FOUND
    )
  )
)

(define-public (grant-permission
  (project-id uint)
  (user principal)
  (role (string-ascii 20))
  (permissions (list 10 (string-ascii 30)))
)
  (begin
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-project-owner project-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len permissions) u0) ERR-INVALID-INPUT)

    (map-set project-permissions
      { project-id: project-id, user: user }
      {
        role: role,
        permissions: permissions,
        granted-by: tx-sender,
        granted-at: block-height
      }
    )
    (ok true)
  )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
  (begin
    (asserts! (is-some (get-project project-id)) ERR-PROJECT-NOT-FOUND)
    (asserts! (is-project-owner project-id tx-sender) ERR-NOT-AUTHORIZED)

    (match (get-project project-id)
      project (map-set projects
        { project-id: project-id }
        (merge project { status: new-status })
      )
      false
    )
    (ok true)
  )
)
