;; title: gameLoot
;; version: 1.0.0
;; summary: Mints in-game items as NFTs for true decentralized ownership
;; description: A smart contract for creating, managing, and transferring in-game items as NFTs.
;;              Enables permissionless transfer across different virtual environments.

;; traits
;; SIP-009 NFT trait

;; token definitions
(define-non-fungible-token game-item uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-item-type (err u104))
(define-constant err-invalid-rarity (err u105))

;; Item type constants
(define-constant ITEM-TYPE-WEAPON u1)
(define-constant ITEM-TYPE-ARMOR u2)
(define-constant ITEM-TYPE-POTION u3)
(define-constant ITEM-TYPE-ARTIFACT u4)
(define-constant ITEM-TYPE-MATERIAL u5)

;; Rarity constants
(define-constant RARITY-COMMON u1)
(define-constant RARITY-UNCOMMON u2)
(define-constant RARITY-RARE u3)
(define-constant RARITY-EPIC u4)
(define-constant RARITY-LEGENDARY u5)

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var base-token-uri (string-ascii 256) "https://api.gameloot.io/metadata/")

;; data maps
(define-map item-metadata
    uint
    {
        name: (string-ascii 64),
        item-type: uint,
        rarity: uint,
        power: uint,
        created-at: uint
    }
)

(define-map item-uris uint (string-ascii 256))

;; public functions

;; SIP-009 required functions
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (map-get? item-uris token-id))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? game-item token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? game-item token-id sender recipient)
    )
)

;; Mint a new game item NFT
(define-public (mint-item
    (name (string-ascii 64))
    (item-type uint)
    (rarity uint)
    (power uint)
    (recipient principal)
    (token-uri (string-ascii 256)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        ;; Validate item type
        (asserts! (and (>= item-type u1) (<= item-type u5)) err-invalid-item-type)
        ;; Validate rarity
        (asserts! (and (>= rarity u1) (<= rarity u5)) err-invalid-rarity)

        ;; Mint the NFT
        (try! (nft-mint? game-item token-id recipient))

        ;; Store metadata
        (map-set item-metadata token-id {
            name: name,
            item-type: item-type,
            rarity: rarity,
            power: power,
            created-at: stacks-block-height
        })

        ;; Store token URI
        (map-set item-uris token-id token-uri)

        ;; Update last token id
        (var-set last-token-id token-id)

        (ok token-id)
    )
)

;; Burn an item (destroy the NFT)
(define-public (burn-item (token-id uint))
    (let
        (
            (owner (unwrap! (nft-get-owner? game-item token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (nft-burn? game-item token-id owner)
    )
)

;; Update base URI (contract owner only)
(define-public (set-base-uri (new-base-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set base-token-uri new-base-uri))
    )
)

;; read only functions

;; Get item metadata
(define-read-only (get-item-metadata (token-id uint))
    (map-get? item-metadata token-id)
)

;; Get item name
(define-read-only (get-item-name (token-id uint))
    (ok (get name (unwrap! (map-get? item-metadata token-id) err-token-not-found)))
)

;; Get item type
(define-read-only (get-item-type (token-id uint))
    (ok (get item-type (unwrap! (map-get? item-metadata token-id) err-token-not-found)))
)

;; Get item rarity
(define-read-only (get-item-rarity (token-id uint))
    (ok (get rarity (unwrap! (map-get? item-metadata token-id) err-token-not-found)))
)

;; Get item power
(define-read-only (get-item-power (token-id uint))
    (ok (get power (unwrap! (map-get? item-metadata token-id) err-token-not-found)))
)

;; Check if token exists
(define-read-only (token-exists (token-id uint))
    (is-some (nft-get-owner? game-item token-id))
)
