# Condiment Packet Drawer Entropy Study

A blockchain-based research initiative modeling the spontaneous organization of hoarded sauce packets and the psychological phenomena surrounding condiment collection behavior.

## Overview

The Condiment Packet Drawer Entropy Study leverages smart contracts to scientifically track and analyze the irrational optimism surrounding expired condiments and the mathematical relationship between packet accumulation and actual usage patterns.

## Project Description

Models the spontaneous organization of hoarded sauce packets through two interconnected smart contracts that explore the fascinating psychology and mathematics of condiment hoarding behavior.

## Smart Contracts

### 1. Expiration Date Optimism Bias

**Purpose:** Tracks faith that '2018' soy sauce is 'probably fine'

This contract analyzes the cognitive bias that leads individuals to maintain optimistic beliefs about the safety and quality of condiment packets well past their expiration dates. It records instances of optimistic assessments, tracks the age of packets, and measures the confidence levels associated with consuming expired condiments.

**Key Features:**
- Records packet expiration dates and discovery dates
- Tracks optimism scores and confidence levels
- Maintains a registry of packet types and their perceived longevity
- Calculates the "probably fine" coefficient
- Provides statistical analysis of optimism patterns

### 2. Packet to Usage Ratio Calculator

**Purpose:** Divides collection size by times actually used (approaches infinity)

This contract implements the mathematical principle that as condiment packet collections grow, the ratio of packets to actual usage approaches infinity. It tracks collection sizes, usage events, and calculates the ever-expanding gap between accumulation and consumption.

**Key Features:**
- Maintains running totals of packet inventories
- Records usage events with timestamps
- Calculates packet-to-usage ratios
- Tracks accumulation rates over time
- Provides insights into hoarding patterns
- Generates mathematical models of collection growth

## Architecture

Both contracts are designed to work independently without cross-contract calls or trait dependencies. Each contract maintains its own state and provides a complete set of functions for data management and analysis.

### Data Structures

- **Maps:** Store packet information, usage records, and user statistics
- **Variables:** Track global counters, totals, and system parameters
- **Constants:** Define system limits and calculation parameters

## Use Cases

1. **Behavioral Research:** Study the psychology of optimism bias in everyday decisions
2. **Statistical Analysis:** Analyze hoarding patterns and usage behaviors
3. **Educational Tool:** Demonstrate mathematical concepts like limits and ratios
4. **Social Commentary:** Explore consumer behavior and wastefulness patterns
5. **Data Collection:** Build datasets for further research on condiment consumption

## Technical Stack

- **Language:** Clarity
- **Platform:** Stacks Blockchain
- **Development Tool:** Clarinet
- **Testing Framework:** Clarinet testing suite

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/zakarimuhammad21584-hub/Condiment-Packet-Drawer-Entropy-Study.git

# Navigate to the project directory
cd Condiment-Packet-Drawer-Entropy-Study

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Deploying Contracts

```bash
# Deploy to development environment
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

### Interacting with Contracts

Each contract provides public functions for:
- Adding new data entries
- Querying statistics
- Calculating ratios and metrics
- Retrieving historical records

## Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Project Structure

```
Condiment-Packet-Drawer-Entropy-Study/
├── contracts/
│   ├── expiration-date-optimism-bias.clar
│   └── packet-to-usage-ratio-calculator.clar
├── tests/
│   ├── expiration-date-optimism-bias.test.ts
│   └── packet-to-usage-ratio-calculator.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Research Applications

This project serves as a foundation for:
- Behavioral economics research
- Consumer psychology studies
- Mathematical modeling of hoarding behaviors
- Blockchain-based data collection systems
- Educational demonstrations of statistical concepts

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for:
- Bug fixes
- Feature enhancements
- Documentation improvements
- Test coverage expansion

## License

MIT License - feel free to use this project for research, education, or entertainment purposes.

## Acknowledgments

- Inspired by the universal human experience of condiment drawer chaos
- Built on the Stacks blockchain platform
- Developed using Clarinet development tools

## Contact

For questions, suggestions, or collaboration opportunities, please open an issue on GitHub.

---

*"The number of sauce packets in your drawer is directly proportional to the number of times you've said 'I'll definitely use these.'"*
