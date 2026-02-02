A peer-reviewed AI education platform built on Stacks blockchain where tutors create sessions, students participate, peers review content, and quality is maintained through a reputation-based system with token rewards.

## 🌟 Overview

TeachAI revolutionizes online education by creating a decentralized platform where:
- **Tutors** create and conduct educational sessions
- **Students** enroll and participate in learning experiences
- **Peers** review session quality to maintain educational standards
- **Quality control** is maintained through community-driven peer reviews
- **Token rewards** incentivize quality content and helpful reviews

## 🏗️ Architecture

The platform consists of a single Clarity smart contract that manages:

### Core Components
- **Tutor Registration**: Tutors stake tokens and register with specialties
- **Session Management**: Creation, enrollment, and completion of tutoring sessions
- **Payment Processing**: Automated fee distribution with platform commission
- **Peer Review System**: Community-driven quality assessment
- **Reputation System**: Dynamic scoring based on session performance
- **Reward Distribution**: Token incentives for quality reviews

### Data Structures
- `tutors`: Tutor profiles with reputation scores and earnings
- `students`: Student learning progress and preferences
- `tutoring-sessions`: Comprehensive session details and metrics
- `session-participants`: Enrollment and participation tracking
- `session-reviews`: Peer review data with quality ratings
- `session-content`: Content submissions with verification status

## 🚀 Features

### For Tutors
- **Stake-based Registration**: Tutors must stake tokens to ensure commitment
- **Session Creation**: Detailed session setup with subject, fee, and participant limits
- **Earnings Management**: Automatic payment collection and withdrawal system
- **Reputation Building**: Performance-based scoring system
- **Content Uploads**: Ability to attach educational materials

### For Students
- **Easy Enrollment**: Simple session enrollment with automatic payment
- **Progress Tracking**: Monitor learning journey and completion rates
- **Preference Management**: Set preferred subjects and track spending
- **Quality Assurance**: Benefit from peer-reviewed content

### For Reviewers
- **Quality Assessment**: Rate content quality, teaching effectiveness, and accuracy
- **Token Rewards**: Earn 25 STX for each quality review submitted
- **Community Building**: Contribute to platform quality standards
- **Voting System**: Vote on review helpfulness

## 💰 Economics

### Fee Structure
- **Platform Fee**: 5% of session fees
- **Review Rewards**: 25 STX per submitted review
- **Minimum Stakes**: 50 STX for tutor registration
- **Minimum Fees**: 100 STX per session

### Token Flow
1. Students pay session fees
2. Platform takes 5% commission
3. Remaining 95% goes to tutor balance
4. Reviewers earn 25 STX per review
5. Tutors withdraw earnings on demand

## 🛠️ Technical Implementation

### Smart Contract Functions

#### Registration Functions
- `register-tutor(specialties, stake-amount)`: Register as tutor with stake
- `register-student(preferred-subjects)`: Register as student

#### Session Management
- `create-session(...)`: Create new tutoring session
- `enroll-in-session(session-id)`: Enroll in existing session
- `complete-session(session-id)`: Mark session as completed

#### Review System
- `submit-review(...)`: Submit peer review for completed session
- `withdraw-earnings()`: Withdraw accumulated tutor earnings

#### Read-Only Functions
- `get-session(session-id)`: Retrieve session details
- `get-tutor(principal)`: Get tutor profile
- `get-student(principal)`: Get student profile
- `get-platform-stats()`: Platform-wide statistics

### Quality Controls
- **Validation**: Input validation for all user data
- **Access Control**: Function-level permissions
- **Anti-Spam**: Prevent duplicate enrollments and reviews
- **Rate Limiting**: Session participant limits
- **Stake Requirements**: Minimum stakes for platform integrity

## 🔧 Development Setup

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet)
- Node.js and npm
- Stacks wallet for testing

### Installation
```bash
# Clone and setup
git clone [repository-url]
cd teachai

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

### Testing
```bash
# Validate contract syntax
clarinet check

# Run unit tests
npm test

# Deploy to devnet
clarinet deploy --devnet
```

## 📊 Usage Examples

### Register as Tutor
```clarity
(contract-call? .tutoring-assistant register-tutor 
  "Mathematics, Calculus, Statistics" 
  u100)  ;; 100 STX stake
```

### Create Teaching Session
```clarity
(contract-call? .tutoring-assistant create-session
  "Advanced Calculus Fundamentals"
  "Deep dive into calculus concepts with practical examples"
  "Mathematics"
  u150    ;; 150 STX per student
  u10     ;; max 10 participants
  u120)   ;; 120 minute duration
```

### Enroll as Student
```clarity
(contract-call? .tutoring-assistant enroll-in-session u1)
```

### Submit Review
```clarity
(contract-call? .tutoring-assistant submit-review
  u1      ;; session id
  u8      ;; content quality (1-10)
  u9      ;; teaching effectiveness
  u8      ;; material accuracy
  "Excellent session with clear explanations")
```

## 🎯 Future Enhancements

- **Multi-Session Packages**: Bundle sessions for comprehensive courses
- **Advanced Analytics**: Detailed performance metrics and insights
- **Content Verification**: AI-assisted content quality assessment
- **Certification System**: Issue completion certificates as NFTs
- **Mentorship Programs**: Long-term tutor-student relationships
- **Integration APIs**: Connect with existing educational platforms

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit pull request with detailed description

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🔗 Links

- **Documentation**: [Platform Docs](./docs/)
- **Contract Address**: [To be deployed]
- **Website**: [TeachAI Platform]
- **Discord**: [Community Chat]

---

*Built with ❤️ using Clarity smart contracts on Stacks blockchain*