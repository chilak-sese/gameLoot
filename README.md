# gameLoot

A Clarity smart contract for minting in-game items as NFTs on the Stacks blockchain, enabling true decentralized ownership and permissionless transfer across different virtual environments.

## Overview

gameLoot provides a robust infrastructure for game developers to create, manage, and enable trading of in-game items as non-fungible tokens (NFTs). By leveraging blockchain technology, players gain genuine ownership of their virtual assets, which can be transferred, traded, or used across multiple gaming platforms and virtual environments.

## Features

- **NFT-based Game Items**: Mint in-game items as SIP-009 compliant NFTs
- **Rich Metadata Support**: Store comprehensive item attributes including name, type, rarity, and power levels
- **Five Item Types**: Support for Weapons, Armor, Potions, Artifacts, and Materials
- **Rarity System**: Five-tier rarity classification (Common, Uncommon, Rare, Epic, Legendary)
- **Decentralized Ownership**: True player ownership with permissionless transfers
- **Burn Mechanism**: Item owners can destroy their NFTs when needed
- **Custom Token URIs**: Flexible metadata hosting with customizable base URIs
- **On-chain Metadata**: Critical item attributes stored directly on the blockchain
- **Block Height Tracking**: Timestamp each item with its creation block height

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Standard**: SIP-009 NFT Trait (partial implementation)
- **Contract Name**: gameLoot
- **Version**: 1.0.0

### Item Types

| Type | Value | Description |
|------|-------|-------------|
| WEAPON | 1 | Offensive items and equipment |
| ARMOR | 2 | Defensive items and equipment |
| POTION | 3 | Consumable items |
| ARTIFACT | 4 | Special and unique items |
| MATERIAL | 5 | Crafting components |

### Rarity Levels

| Rarity | Value | Description |
|--------|-------|-------------|
| COMMON | 1 | Standard items |
| UNCOMMON | 2 | Slightly enhanced items |
| RARE | 3 | Hard to find items |
| EPIC | 4 | Very powerful items |
| LEGENDARY | 5 | Extremely rare and powerful items |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd gameLoot
```

2. Navigate to the contract directory:
```bash
cd gameLoot_contract
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a New Item

```clarity
;; Mint a legendary sword to a player
(contract-call? .gameLoot mint-item
    "Excalibur"                           ;; name
    u1                                     ;; item-type (WEAPON)
    u5                                     ;; rarity (LEGENDARY)
    u1000                                  ;; power
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
    "https://api.gameloot.io/metadata/1"   ;; token-uri
)
```

### Transferring an Item

```clarity
;; Transfer item #1 from current owner to new owner
(contract-call? .gameLoot transfer
    u1                                     ;; token-id
    tx-sender                              ;; sender (must be current owner)
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
)
```

### Burning an Item

```clarity
;; Destroy item #1 (caller must be the owner)
(contract-call? .gameLoot burn-item u1)
```

### Querying Item Information

```clarity
;; Get complete item metadata
(contract-call? .gameLoot get-item-metadata u1)

;; Get specific attributes
(contract-call? .gameLoot get-item-name u1)
(contract-call? .gameLoot get-item-type u1)
(contract-call? .gameLoot get-item-rarity u1)
(contract-call? .gameLoot get-item-power u1)

;; Get item owner
(contract-call? .gameLoot get-owner u1)

;; Get token URI
(contract-call? .gameLoot get-token-uri u1)

;; Check if token exists
(contract-call? .gameLoot token-exists u1)
```

## Contract Functions Documentation

### Public Functions

#### `mint-item`
Mints a new game item NFT with specified attributes.

**Parameters:**
- `name` (string-ascii 64): Item name
- `item-type` (uint): Item type (1-5)
- `rarity` (uint): Rarity level (1-5)
- `power` (uint): Item power/strength value
- `recipient` (principal): Address to receive the NFT
- `token-uri` (string-ascii 256): Metadata URI for the item

**Returns:** `(response uint uint)` - Token ID on success, error code on failure

**Validations:**
- Item type must be between 1 and 5
- Rarity must be between 1 and 5

#### `transfer`
Transfers an NFT from sender to recipient (SIP-009 compliant).

**Parameters:**
- `token-id` (uint): ID of the token to transfer
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)` - Success boolean or error code

**Validations:**
- Transaction sender must be the current owner

#### `burn-item`
Permanently destroys an NFT.

**Parameters:**
- `token-id` (uint): ID of the token to burn

**Returns:** `(response bool uint)` - Success boolean or error code

**Validations:**
- Transaction sender must be the token owner
- Token must exist

#### `set-base-uri`
Updates the base URI for token metadata (contract owner only).

**Parameters:**
- `new-base-uri` (string-ascii 256): New base URI

**Returns:** `(response bool uint)` - Success boolean or error code

**Validations:**
- Only contract owner can execute

### Read-Only Functions

#### `get-last-token-id`
Returns the most recently minted token ID.

**Returns:** `(response uint uint)` - Last token ID

#### `get-token-uri`
Returns the metadata URI for a specific token.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response (optional string-ascii 256) uint)` - Token URI or none

#### `get-owner`
Returns the owner of a specific token.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response (optional principal) uint)` - Owner address or none

#### `get-item-metadata`
Returns complete metadata for an item.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(optional {...})` - Metadata object containing name, item-type, rarity, power, and created-at

#### `get-item-name`
Returns the name of an item.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response string-ascii uint)` - Item name or error

#### `get-item-type`
Returns the type of an item.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response uint uint)` - Item type or error

#### `get-item-rarity`
Returns the rarity level of an item.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response uint uint)` - Rarity level or error

#### `get-item-power`
Returns the power level of an item.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `(response uint uint)` - Power level or error

#### `token-exists`
Checks if a token exists.

**Parameters:**
- `token-id` (uint): Token ID

**Returns:** `bool` - True if token exists, false otherwise

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner |
| u101 | err-not-token-owner | Action requires token ownership |
| u102 | err-token-exists | Token already exists |
| u103 | err-token-not-found | Token does not exist |
| u104 | err-invalid-item-type | Item type must be 1-5 |
| u105 | err-invalid-rarity | Rarity must be 1-5 |

## Deployment Guide

### Local Development (Devnet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .gameLoot mint-item "Test Sword" u1 u3 u100 tx-sender "https://test.uri/1")
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

**Warning:** Always test extensively on testnet before deploying to mainnet.

## Integration Guide

### For Game Developers

1. **Minting Items**: Integrate the `mint-item` function into your game's item creation system
2. **Item Transfer**: Use the `transfer` function for player-to-player trading
3. **Item Query**: Fetch item attributes using read-only functions to display in your UI
4. **Metadata**: Host detailed item metadata (images, descriptions, stats) at the token URI locations

### Example Integration Flow

```javascript
// Example using @stacks/transactions
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

async function mintGameItem(itemData) {
  const txOptions = {
    contractAddress: 'SP2...',
    contractName: 'gameLoot',
    functionName: 'mint-item',
    functionArgs: [
      stringAsciiCV(itemData.name),
      uintCV(itemData.itemType),
      uintCV(itemData.rarity),
      uintCV(itemData.power),
      principalCV(itemData.recipient),
      stringAsciiCV(itemData.tokenUri)
    ],
    network: new StacksMainnet(),
    // ... other options
  };

  const transaction = await makeContractCall(txOptions);
  return broadcastTransaction(transaction, network);
}
```

## Security Notes

### Access Control
- Only the contract deployer can update the base URI
- Only NFT owners can transfer or burn their items
- All ownership checks are enforced on-chain

### Validation
- Item type and rarity values are validated to ensure data integrity
- Token existence is verified before operations
- Sender authentication is required for transfers

### Best Practices
1. **Audit Before Deployment**: Have the contract audited by security professionals before mainnet deployment
2. **Immutable Metadata**: Consider storing critical metadata on-chain or using IPFS for immutability
3. **Test Thoroughly**: Test all functions extensively on testnet with various scenarios
4. **Monitor Contract**: Track contract interactions and watch for unusual patterns
5. **Backup Data**: Maintain off-chain backups of token metadata and ownership records
6. **Rate Limiting**: Implement rate limiting in your application layer to prevent spam minting
7. **URI Verification**: Validate token URIs point to legitimate metadata before minting

### Known Limitations
- Base URI can be changed by contract owner (consider implications for your use case)
- No built-in royalty mechanism (implement separately if needed)
- Token IDs are sequential and predictable
- No maximum supply limit (implement if needed)

## Use Cases

- **Gaming Ecosystems**: Enable cross-game item portability
- **Virtual Worlds**: Create tradeable virtual goods
- **Play-to-Earn Games**: Reward players with ownable assets
- **NFT Marketplaces**: List and trade in-game items
- **Gaming Guilds**: Manage shared item inventories
- **Esports Tournaments**: Award unique trophy items

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is. Please review and add appropriate licensing terms based on your requirements.

## Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [SIP-009 NFT Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-009/sip-009-nft-standard.md)
- [Stacks Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Discord](https://discord.gg/stacks)

## Support

For questions, issues, or feature requests, please open an issue in the repository or contact the development team.
