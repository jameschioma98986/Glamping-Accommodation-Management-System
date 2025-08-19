# Glamping Accommodation Management System

A comprehensive smart contract system built on the Stacks blockchain for managing glamping and outdoor accommodation facilities. This system provides transparent, secure, and efficient management of bookings, maintenance, environmental monitoring, safety protocols, and conservation partnerships.

## System Overview

The Glamping Accommodation Management System consists of five interconnected smart contracts that work together to provide a complete solution for outdoor accommodation management:

### 1. Accommodation Core Contract (`accommodation-core.clar`)
- **Purpose**: Central registry and management of accommodation units
- **Features**:
    - Register and manage different types of glamping accommodations (tents, cabins, RVs, etc.)
    - Track accommodation specifications, capacity, and amenities
    - Manage pricing structures and availability calendars
    - Handle accommodation ownership and operator permissions

### 2. Booking Management Contract (`booking-management.clar`)
- **Purpose**: Handle guest reservations and booking lifecycle
- **Features**:
    - Create, modify, and cancel bookings
    - Manage guest information and preferences
    - Process payments and refunds
    - Track booking status and history
    - Handle group bookings and special requests

### 3. Maintenance & Environmental Contract (`maintenance-environmental.clar`)
- **Purpose**: Track facility maintenance and environmental impact
- **Features**:
    - Schedule and track maintenance tasks
    - Monitor environmental metrics (water usage, waste, energy consumption)
    - Generate sustainability reports
    - Manage maintenance staff assignments
    - Track equipment and supply inventory

### 4. Safety & Emergency Contract (`safety-emergency.clar`)
- **Purpose**: Coordinate guest safety and emergency response
- **Features**:
    - Maintain emergency contact information
    - Track safety equipment and inspections
    - Log incident reports and responses
    - Manage evacuation procedures
    - Coordinate with local emergency services

### 5. Conservation Partnership Contract (`conservation-partnership.clar`)
- **Purpose**: Support sustainable tourism and conservation efforts
- **Features**:
    - Partner with conservation organizations
    - Track conservation contributions and impact
    - Manage eco-tourism programs
    - Monitor wildlife and habitat protection
    - Generate conservation impact reports

## Key Benefits

### For Accommodation Operators
- **Transparent Operations**: All transactions and data stored on blockchain
- **Automated Processes**: Smart contracts handle routine operations
- **Cost Efficiency**: Reduced administrative overhead
- **Trust Building**: Immutable records build guest confidence
- **Compliance**: Built-in environmental and safety monitoring

### For Guests
- **Transparent Pricing**: No hidden fees or surprise charges
- **Secure Bookings**: Blockchain-secured reservations
- **Environmental Impact**: Clear visibility into sustainability efforts
- **Safety Assurance**: Verified safety protocols and emergency procedures
- **Conservation Support**: Direct contribution to conservation efforts

### For Conservation Partners
- **Verified Impact**: Immutable records of conservation contributions
- **Transparent Funding**: Clear tracking of conservation fund usage
- **Data Sharing**: Access to environmental monitoring data
- **Partnership Management**: Streamlined collaboration processes

## Technical Architecture

### Data Types and Structures

The system uses several key data structures:

- **Accommodation**: Properties, amenities, capacity, pricing
- **Booking**: Guest details, dates, payment status, special requests
- **Maintenance Task**: Type, priority, assigned staff, completion status
- **Environmental Metric**: Type, value, timestamp, location
- **Safety Incident**: Type, severity, response actions, resolution
- **Conservation Project**: Partner, funding, impact metrics, timeline

### Security Features

- **Access Control**: Role-based permissions for different user types
- **Data Integrity**: Immutable blockchain storage prevents tampering
- **Privacy Protection**: Sensitive guest data properly encrypted
- **Audit Trail**: Complete history of all system interactions
- **Emergency Overrides**: Authorized emergency access when needed

### Integration Capabilities

- **Payment Systems**: Support for various payment methods
- **External APIs**: Weather, emergency services, conservation databases
- **IoT Devices**: Environmental sensors, security systems
- **Mobile Apps**: Guest and staff mobile applications
- **Reporting Tools**: Analytics and compliance reporting

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) v18+ - For running tests
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with contracts

### Installation

1. Clone the repository:
   \`\`\`bash
   git clone <repository-url>
   cd glamping-accommodation-system
   \`\`\`

2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Check contract syntax:
   \`\`\`bash
   npm run clarinet:check
   \`\`\`

4. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

### Development Workflow

1. **Contract Development**: Write and test contracts in the `contracts/` directory
2. **Testing**: Use Vitest for comprehensive testing of contract functionality
3. **Deployment**: Deploy contracts to Stacks testnet/mainnet
4. **Integration**: Connect frontend applications and external systems

## Contract Interactions

### Basic Usage Examples

#### Register an Accommodation
```clarity
(contract-call? .accommodation-core register-accommodation 
  "Luxury Safari Tent" 
  u4 
  (list "WiFi" "Private Bathroom" "Deck") 
  u150)
