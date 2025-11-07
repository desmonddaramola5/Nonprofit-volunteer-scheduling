# Nonprofit Volunteer Scheduling Platform

A decentralized volunteer management system built on the Stacks blockchain, enabling nonprofit organizations to efficiently coordinate volunteer assignments, track service hours, manage certifications, and recognize meaningful contributions.

## Overview

This platform leverages blockchain technology to create a transparent, immutable, and efficient system for managing volunteer operations. Organizations can schedule shifts, volunteers can commit to assignments, and all parties benefit from verifiable records of service contributions and certifications.

## Key Features

### Volunteer Management
- **Shift Assignment**: Create and manage volunteer shifts with specific requirements and time slots
- **Hour Tracking**: Automatically track and verify hours contributed by volunteers
- **Certification Management**: Store and verify volunteer certifications and qualifications
- **Training Coordination**: Schedule and track completion of required training programs
- **Service Milestones**: Recognize and reward volunteers as they reach significant contribution milestones

### Transparency & Trust
- Immutable record of all volunteer hours and contributions
- Verifiable certification and training completion
- Transparent assignment and scheduling process
- Blockchain-based proof of service for volunteers

### Administrative Tools
- Organization registration and profile management
- Volunteer profile creation and skill tracking
- Shift scheduling with role-specific requirements
- Automated milestone detection and recognition
- Comprehensive reporting on volunteer activities

## Smart Contract: volunteer-scheduler

The `volunteer-scheduler` contract implements the core functionality of the platform:

### Core Functions

#### Organization Management
- Register nonprofit organizations
- Update organization profiles and contact information
- Manage organization status and verification

#### Volunteer Operations
- Register volunteers with skills and availability
- Update volunteer profiles and certifications
- Track certification expiration dates

#### Shift Management
- Create shifts with specific requirements (skills, certifications, hours)
- Assign volunteers to available shifts
- Track shift completion and status
- Cancel or reschedule shifts as needed

#### Hour Tracking
- Record volunteer hours upon shift completion
- Calculate cumulative service hours
- Generate verifiable service records
- Support hour verification by organization administrators

#### Certification System
- Add certifications to volunteer profiles
- Verify certification validity
- Track certification expiration dates
- Require specific certifications for shifts

#### Milestone Recognition
- Automatically detect service milestones (25, 50, 100, 250, 500+ hours)
- Issue recognition badges or tokens
- Maintain milestone achievement history
- Enable public recognition of volunteer contributions

## Technical Architecture

### Blockchain Platform
- Built on Stacks blockchain using Clarity smart contract language
- Leverages Bitcoin's security through Stacks' Proof of Transfer consensus
- Enables fast, low-cost transactions for volunteer operations

### Data Structures
- Organization profiles with verification status
- Volunteer profiles with skills and certification arrays
- Shift records with requirements and assignment tracking
- Hour logs with timestamps and verification
- Certification records with expiration tracking
- Milestone achievements with recognition levels

### Security Features
- Role-based access control (organizations vs volunteers)
- Owner-only administrative functions
- Certification expiration validation
- Shift assignment conflict prevention
- Immutable audit trail of all activities

## Use Cases

### For Nonprofit Organizations
1. **Event Staffing**: Schedule volunteers for fundraising events, food drives, or community programs
2. **Ongoing Programs**: Manage regular volunteer shifts for tutoring, meal services, or facility operations
3. **Specialized Services**: Match certified volunteers (medical, legal, technical) with appropriate opportunities
4. **Volunteer Recognition**: Automatically acknowledge and celebrate volunteer milestones

### For Volunteers
1. **Service Documentation**: Build verifiable record of volunteer experience
2. **Skill Development**: Track training completion and certification acquisition
3. **Flexible Scheduling**: Browse and commit to shifts matching availability and interests
4. **Achievement Recognition**: Earn recognition for reaching service milestones

### For the Ecosystem
1. **Grant Applications**: Organizations can provide verifiable volunteer engagement data
2. **Corporate Partnerships**: Companies can track employee volunteer hours
3. **Educational Credits**: Students can document service learning hours
4. **Community Impact**: Aggregate data shows community service contributions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for blockchain interactions
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/[username]/Nonprofit-volunteer-scheduling.git

# Navigate to project directory
cd Nonprofit-volunteer-scheduling

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development Workflow

1. **Contract Development**: Edit contracts in `contracts/` directory
2. **Syntax Validation**: Run `clarinet check` to verify Clarity syntax
3. **Testing**: Write tests in `tests/` directory using TypeScript
4. **Local Deployment**: Use `clarinet console` for interactive testing
5. **Testnet Deployment**: Deploy to Stacks testnet for integration testing

## Configuration

The project includes configuration files for different network environments:

- `settings/Devnet.toml` - Local development configuration
- `settings/Testnet.toml` - Stacks testnet configuration
- `settings/Mainnet.toml` - Stacks mainnet configuration

## Contract Deployment

### Testnet Deployment
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Testing

Run the test suite to verify contract functionality:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- volunteer-scheduler.test.ts

# Run with coverage
npm test -- --coverage
```

## Contributing

We welcome contributions from the community! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Standards
- Follow Clarity best practices
- Include comprehensive tests for new features
- Update documentation for API changes
- Ensure `clarinet check` passes before committing

## Security Considerations

- All volunteer hours are permanently recorded on the blockchain
- Certification data should not include sensitive personal information
- Organizations should verify volunteer identities through off-chain processes
- Private volunteer information should be stored off-chain with only references on-chain

## Roadmap

### Phase 1 (Current)
- [x] Core volunteer scheduling functionality
- [x] Hour tracking and verification
- [x] Basic certification management
- [x] Milestone recognition system

### Phase 2 (Planned)
- [ ] Advanced reporting and analytics
- [ ] Integration with existing volunteer management systems
- [ ] Mobile application for shift check-in
- [ ] NFT-based achievement badges

### Phase 3 (Future)
- [ ] Multi-organization coordination
- [ ] Volunteer marketplace for skill-based matching
- [ ] Reputation scoring system
- [ ] Grant funding tied to verified volunteer engagement

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Join our community discussions

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem. Special thanks to the nonprofit organizations and volunteers who provided input on platform requirements.

---

**Empowering nonprofits and volunteers through transparent, blockchain-based coordination.**
