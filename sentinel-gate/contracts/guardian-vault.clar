;; Sentinel Gate - Guardian Vault Contract
;; An advanced access control list system for managing permissions
;; across different resources and user roles with time-based access

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid-role (err u102))
(define-constant err-resource-not-found (err u103))
(define-constant err-access-expired (err u104))
(define-constant err-role-already-assigned (err u105))
(define-constant err-invalid-duration (err u106))
(define-constant max-role-level u5)

;; Role definitions
(define-constant role-admin u1)
(define-constant role-moderator u2)
(define-constant role-user u3)
(define-constant role-viewer u4)
(define-constant role-guest u5)

;; Data Variables
(define-data-var emergency-mode bool false)
(define-data-var default-access-duration uint u8760) ;; 1 year in hours

;; Data Maps
(define-map resources uint {
    name: (string-ascii 50),
    description: (string-ascii 200),
    required-role: uint,
    owner: principal,
    created-at: uint,
    active: bool
})

(define-map user-roles {user: principal, resource-id: uint} {
    role: uint,
    granted-by: principal,
    granted-at: uint,
    expires-at: uint,
    active: bool
})

(define-map global-admins principal bool)
(define-map resource-counter uint uint)
(define-map access-logs {user: principal, resource-id: uint, timestamp: uint} {
    action: (string-ascii 20),
    success: bool,
    role-used: uint
})

;; Private Functions
(define-private (is-global-admin (user principal))
    (or 
        (is-eq user contract-owner)
        (default-to false (map-get? global-admins user))
    )
)

(define-private (get-user-role (user principal) (resource-id uint))
    (let ((user-role-data (map-get? user-roles {user: user, resource-id: resource-id})))
        (if (is-some user-role-data)
            (let ((role-info (unwrap-panic user-role-data)))
                (if (and 
                        (get active role-info)
                        (> (get expires-at role-info) block-height))
                    (some (get role role-info))
                    none))
            none))
)

(define-private (role-has-permission (user-role uint) (required-role uint))
    (<= user-role required-role)
)

(define-private (log-access (user principal) (resource-id uint) (action (string-ascii 20)) (success bool) (role-used uint))
    (map-set access-logs {user: user, resource-id: resource-id, timestamp: block-height} {
        action: action,
        success: success,
        role-used: role-used
    })
)

;; Public Functions
(define-public (create-resource (name (string-ascii 50)) (description (string-ascii 200)) (required-role uint))
    (let ((resource-id (+ (default-to u0 (map-get? resource-counter u0)) u1)))
        (asserts! (not (var-get emergency-mode)) err-unauthorized)
        (asserts! (<= required-role max-role-level) err-invalid-role)
        (asserts! (is-global-admin tx-sender) err-unauthorized)
        
        (map-set resources resource-id {
            name: name,
            description: description,
            required-role: required-role,
            owner: tx-sender,
            created-at: block-height,
            active: true
        })
        
        (map-set resource-counter u0 resource-id)
        (ok resource-id))
)

(define-public (grant-role (user principal) (resource-id uint) (role uint) (duration-hours uint))
    (let (
        (resource (unwrap! (map-get? resources resource-id) err-resource-not-found))
        (expires-at (+ block-height (* duration-hours u1))) ;; Simplified: 1 block = 1 hour
    )
    (asserts! (not (var-get emergency-mode)) err-unauthorized)
    (asserts! (<= role max-role-level) err-invalid-role)
    (asserts! (> duration-hours u0) err-invalid-duration)
    (asserts! (or (is-global-admin tx-sender) (is-eq tx-sender (get owner resource))) err-unauthorized)
    
    ;; Check if user already has a role for this resource
    (asserts! (is-none (get-user-role user resource-id)) err-role-already-assigned)
    
    (map-set user-roles {user: user, resource-id: resource-id} {
        role: role,
        granted-by: tx-sender,
        granted-at: block-height,
        expires-at: expires-at,
        active: true
    })
    
    (log-access user resource-id "grant-role" true role)
    (ok true))
)

(define-public (revoke-role (user principal) (resource-id uint))
    (let ((resource (unwrap! (map-get? resources resource-id) err-resource-not-found)))
        (asserts! (not (var-get emergency-mode)) err-unauthorized)
        (asserts! (or (is-global-admin tx-sender) (is-eq tx-sender (get owner resource))) err-unauthorized)
        
        (map-delete user-roles {user: user, resource-id: resource-id})
        (log-access user resource-id "revoke-role" true u0)
        (ok true))
)

(define-public (access-resource (resource-id uint) (action (string-ascii 20)))
    (let (
        (resource (unwrap! (map-get? resources resource-id) err-resource-not-found))
        (user-role (get-user-role tx-sender resource-id))
    )
    (asserts! (not (var-get emergency-mode)) err-unauthorized)
    (asserts! (get active resource) err-resource-not-found)
    
    (match user-role
        role-value (begin
            (asserts! (role-has-permission role-value (get required-role resource)) err-unauthorized)
            (log-access tx-sender resource-id action true role-value)
            (ok true))
        (begin
            (log-access tx-sender resource-id action false u0)
            err-unauthorized)))
)

;; Admin Functions
(define-public (add-global-admin (admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set global-admins admin true)
        (ok true))
)

(define-public (remove-global-admin (admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete global-admins admin)
        (ok true))
)

(define-public (toggle-emergency-mode)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set emergency-mode (not (var-get emergency-mode)))
        (ok (var-get emergency-mode)))
)

(define-public (deactivate-resource (resource-id uint))
    (let ((resource (unwrap! (map-get? resources resource-id) err-resource-not-found)))
        (asserts! (or (is-global-admin tx-sender) (is-eq tx-sender (get owner resource))) err-unauthorized)
        (map-set resources resource-id (merge resource {active: false}))
        (ok true))
)

;; Read-only Functions
(define-read-only (get-resource-details (resource-id uint))
    (map-get? resources resource-id)
)

(define-read-only (check-access (user principal) (resource-id uint))
    (let (
        (resource (map-get? resources resource-id))
        (user-role (get-user-role user resource-id))
    )
    (match resource
        resource-data (match user-role
            role-value {
                has-access: (role-has-permission role-value (get required-role resource-data)),
                user-role: role-value,
                required-role: (get required-role resource-data)
            }
            {
                has-access: false,
                user-role: u0,
                required-role: (get required-role resource-data)
            })
        {has-access: false, user-role: u0, required-role: u0}))
)

(define-read-only (get-user-permissions (user principal) (resource-id uint))
    (map-get? user-roles {user: user, resource-id: resource-id})
)

(define-read-only (is-admin (user principal))
    (is-global-admin user)
)

(define-read-only (get-emergency-status)
    (var-get emergency-mode)
)

(define-read-only (get-total-resources)
    (default-to u0 (map-get? resource-counter u0))
)