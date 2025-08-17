# Building Information Modeling (BIM) and Project Management System

A comprehensive blockchain-based Building Information Modeling (BIM) and Project Management system built with Clarity smart contracts on the Stacks blockchain. This system provides transparent, immutable, and efficient management of construction projects from planning to completion.

## 🏗️ System Overview

The BIM system consists of five interconnected smart contracts that manage different aspects of construction project lifecycle:

- **BIM Core** - Project registration, building components, and design change management
- **Project Timeline** - Milestone tracking, scheduling, and payment management
- **Bidding System** - Transparent contractor selection and bid evaluation
- **Quality Monitoring** - Certifications, inspections, and performance tracking
- **Material Tracking** - Supply chain management and inventory control

## 🚀 Key Features

### Project Management
- **Project Registration** - Create and manage construction projects with detailed specifications
- **Building Components** - Track individual building elements with specifications and status
- **Design Change Management** - Immutable record of design modifications with approval workflows
- **Permission System** - Role-based access control for project stakeholders

### Timeline & Milestones
- **Milestone-Based Payments** - Automated payment releases upon milestone completion
- **Dependency Management** - Track task dependencies and critical path
- **Progress Monitoring** - Real-time project completion tracking
- **Schedule Management** - Timeline creation and deadline monitoring

### Transparent Bidding
- **Contractor Qualification** - Verification and rating system for contractors
- **Open Bidding Process** - Transparent submission and evaluation of bids
- **Multi-Criteria Evaluation** - Technical, financial, timeline, and experience scoring
- **Contract Awards** - Secure and transparent contractor selection

### Quality Assurance
- **Quality Certifications** - Issue and track compliance certifications
- **Building Inspections** - Schedule and record inspection results
- **Performance Metrics** - Monitor building performance indicators
- **Issue Tracking** - Report and resolve quality issues
- **Maintenance Scheduling** - Preventive maintenance planning

### Supply Chain Management
- **Material Specifications** - Define detailed material requirements
- **Supplier Management** - Verify and rate material suppliers
- **Inventory Control** - Track material stock levels and usage
- **Supply Chain Traceability** - End-to-end material tracking
- **Sustainability Metrics** - Carbon footprint and sustainability scoring

## 📋 Contract Architecture

### BIM Core Contract (`bim-core.clar`)
The foundation contract that manages:
- Project creation and metadata
- Building component specifications
- Design change requests and approvals
- User permissions and access control

**Key Functions:**
- `create-project` - Register new construction project
- `add-building-component` - Add components to project
- `request-design-change` - Submit design modification requests
- `approve-design-change` - Approve pending design changes
- `grant-permission` - Manage user access rights

### Project Timeline Contract (`project-timeline.clar`)
Manages project scheduling and milestone-based payments:
- Timeline creation and management
- Milestone definition and tracking
- Payment release automation
- Progress monitoring

**Key Functions:**
- `create-project-timeline` - Set up project schedule
- `add-milestone` - Define project milestones
- `complete-milestone` - Mark milestones as complete
- `release-milestone-payment` - Process milestone payments
- `add-timeline-dependency` - Set task dependencies

### Bidding System Contract (`bidding-system.clar`)
Facilitates transparent contractor selection:
- Contractor registration and verification
- Bid opportunity creation
- Bid submission and evaluation
- Contract awards

**Key Functions:**
- `register-contractor` - Register as project contractor
- `create-bid-opportunity` - Post bidding opportunities
- `submit-bid` - Submit project bids
- `evaluate-bid` - Score and evaluate bids
- `award-contract` - Award contracts to winning bidders

### Quality Monitoring Contract (`quality-monitoring.clar`)
Ensures construction quality and compliance:
- Quality certifications
- Building inspections
- Performance monitoring
- Issue tracking and resolution

**Key Functions:**
- `issue-quality-certification` - Issue compliance certificates
- `schedule-inspection` - Plan building inspections
- `complete-inspection` - Record inspection results
- `report-quality-issue` - Report quality problems
- `resolve-quality-issue` - Close quality issues

### Material Tracking Contract (`material-tracking.clar`)
Manages supply chain and materials:
- Material specifications
- Supplier management
- Inventory tracking
- Supply chain traceability

**Key Functions:**
- `create-material-specification` - Define material requirements
- `register-supplier` - Register material suppliers
- `add-to-inventory` - Add materials to inventory
- `record-material-usage` - Track material consumption
- `create-supply-chain-record` - Record supply chain data

## 🛠️ Technical Requirements

### Development Environment
- **Clarity Version**: 2.4
- **Node.js**: 18+
- **Testing Framework**: Vitest
- **Package Manager**: npm

### Dependencies
\`\`\`json
{
"vitest": "^1.0.0",
"@vitest/coverage-v8": "^1.0.0",
"typescript": "^5.0.0"
}
\`\`\`

## 📦 Installation & Setup

### 1. Clone the Repository
\`\`\`bash
git clone <repository-url>
cd bim-project-management
\`\`\`

### 2. Install Dependencies
\`\`\`bash
npm install
\`\`\`

### 3. Run Tests
\`\`\`bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:coverage
\`\`\`

### 4. Deploy Contracts
\`\`\`bash
# Check contract syntax
npm run clarinet:check

# Run Clarinet tests
npm run clarinet:test
\`\`\`

## 🔧 Usage Examples

### Creating a New Project
```clarity
(create-project 
  "Downtown Office Complex"
  "123 Main Street, Downtown"
  "Commercial"
  u5000000
  "50-story mixed-use development with retail and office space"
)
