# Public Health Emergency Supply Chain Management System

A comprehensive blockchain-based system for managing medical supply chains during public health emergencies, built on the Stacks blockchain using Clarity smart contracts.

## System Overview

This system consists of five interconnected smart contracts that work together to ensure efficient management and distribution of critical medical supplies during health emergencies:

### 1. Medical Supply Inventory Tracking Contract (`medical-inventory.clar`)
- Tracks stockpiles of critical medical equipment (masks, ventilators, PPE, medications)
- Monitors supply levels and expiration dates
- Provides real-time inventory status
- Supports multiple supply types and locations

### 2. Emergency Procurement Coordination Contract (`emergency-procurement.clar`)
- Rapidly sources medical supplies during health crises
- Manages supplier relationships and contracts
- Handles emergency purchase orders
- Tracks procurement status and delivery timelines

### 3. Distribution Logistics Optimization Contract (`distribution-logistics.clar`)
- Efficiently delivers supplies to hospitals and healthcare facilities
- Optimizes delivery routes and schedules
- Tracks shipment status and delivery confirmations
- Manages priority-based distribution

### 4. Supply Chain Vulnerability Assessment Contract (`vulnerability-assessment.clar`)
- Identifies potential disruptions to medical supply chains
- Monitors supplier reliability and risk factors
- Provides early warning systems for supply shortages
- Tracks historical performance data

### 5. International Supply Coordination Contract (`international-coordination.clar`)
- Facilitates sharing of medical resources between countries
- Manages international aid and supply requests
- Coordinates cross-border logistics
- Tracks international supply commitments

## Key Features

- **Real-time Tracking**: Monitor supply levels, locations, and status in real-time
- **Emergency Response**: Rapid procurement and distribution during health crises
- **Risk Management**: Proactive identification of supply chain vulnerabilities
- **International Cooperation**: Seamless coordination between countries and organizations
- **Transparency**: Immutable record of all supply chain activities
- **Efficiency**: Optimized logistics and distribution algorithms

## Contract Architecture

Each contract is designed to be:
- **Autonomous**: Functions independently without cross-contract dependencies
- **Secure**: Implements proper access controls and validation
- **Scalable**: Handles large volumes of supply chain data
- **Transparent**: All operations are recorded on the blockchain

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Usage Examples

### Adding Medical Supplies to Inventory
\`\`\`clarity
(contract-call? .medical-inventory add-supply
"N95-MASKS"
u10000
"Hospital-A"
u1735689600) ;; expiration timestamp
\`\`\`

### Creating Emergency Procurement Order
\`\`\`clarity
(contract-call? .emergency-procurement create-order
"VENTILATORS"
u50
"Supplier-XYZ"
u1000000) ;; price in microSTX
\`\`\`

### Scheduling Supply Distribution
\`\`\`clarity
(contract-call? .distribution-logistics schedule-delivery
"ORDER-001"
"Hospital-B"
u1735689600) ;; delivery timestamp
\`\`\`

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- Supply management operations
- Emergency procurement workflows
- Distribution logistics
- Vulnerability assessments
- International coordination

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue in the repository.
