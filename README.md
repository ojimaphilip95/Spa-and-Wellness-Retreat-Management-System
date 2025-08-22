# Spa and Wellness Retreat Management System

A comprehensive blockchain-based management system for spa and wellness retreats built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a complete solution for managing spa and wellness retreat operations, including booking coordination, treatment scheduling, guest preference tracking, staff certification, and wellness education programs.

## Core Features

### 1. Booking Management
- **Guest Registration**: Secure guest profile creation and management
- **Booking Coordination**: Real-time availability checking and reservation management
- **Package Customization**: Flexible treatment packages with custom pricing
- **Payment Processing**: Transparent pricing and payment tracking

### 2. Treatment Scheduling
- **Service Catalog**: Comprehensive treatment and service offerings
- **Staff Assignment**: Automated staff scheduling based on certifications
- **Resource Management**: Equipment and facility booking coordination
- **Time Slot Management**: Optimized scheduling to prevent conflicts

### 3. Guest Preferences & Wellness Tracking
- **Preference Profiles**: Detailed guest preference and health information storage
- **Wellness Goals**: Goal setting and progress tracking system
- **Treatment History**: Complete treatment and service history
- **Personalized Recommendations**: AI-driven treatment suggestions

### 4. Staff Certification Management
- **Certification Tracking**: Staff qualification and certification management
- **Service Authorization**: Role-based access to different treatments
- **Performance Metrics**: Staff performance and guest satisfaction tracking
- **Training Programs**: Continuing education and skill development

### 5. Wellness Education Programs
- **Educational Content**: Wellness tips, lifestyle coaching materials
- **Program Enrollment**: Guest enrollment in wellness education programs
- **Progress Tracking**: Learning progress and achievement tracking
- **Certification Awards**: Guest wellness achievement recognition

## Smart Contract Architecture

The system consists of five main Clarity smart contracts:

1. **booking-management.clar** - Core booking and reservation functionality
2. **treatment-scheduling.clar** - Treatment scheduling and staff assignment
3. **guest-preferences.clar** - Guest profiles and wellness tracking
4. **staff-certification.clar** - Staff management and certification tracking
5. **wellness-education.clar** - Educational programs and content management

## Data Structures

### Guest Profile
- Guest ID (unique identifier)
- Personal information (name, contact details)
- Health preferences and restrictions
- Wellness goals and progress metrics
- Treatment history and preferences

### Booking Record
- Booking ID and guest reference
- Treatment package details
- Scheduled dates and times
- Payment status and pricing
- Special requirements and notes

### Treatment Service
- Service ID and description
- Duration and pricing information
- Required staff certifications
- Equipment and facility requirements
- Availability and scheduling constraints

### Staff Member
- Staff ID and personal information
- Certification levels and specializations
- Availability schedule
- Performance ratings and reviews
- Training history and achievements

## Security Features

- **Access Control**: Role-based permissions for different user types
- **Data Privacy**: Encrypted storage of sensitive guest information
- **Payment Security**: Secure payment processing and refund management
- **Audit Trail**: Complete transaction and activity logging
- **Fraud Prevention**: Automated detection of suspicious activities

## Installation and Setup

1. **Prerequisites**
    - Clarinet CLI installed
    - Node.js and npm/yarn
    - Stacks wallet for testing

2. **Project Setup**
   \`\`\`bash
   git clone <repository-url>
   cd spa-wellness-management
   npm install
   \`\`\`

3. **Contract Deployment**
   \`\`\`bash
   clarinet check
   clarinet test
   clarinet deploy --testnet
   \`\`\`

## Testing

The project includes comprehensive test suites using Vitest:

\`\`\`bash
npm test                 # Run all tests
npm run test:watch      # Run tests in watch mode
npm run test:coverage   # Generate coverage report
\`\`\`

## Usage Examples

### Making a Booking
```clarity
;; Create a new booking for a guest
(contract-call? .booking-management create-booking
  u1                    ;; guest-id
  u101                  ;; treatment-package-id
  u1640995200          ;; start-timestamp
  u1641081600          ;; end-timestamp
  u50000000            ;; payment-amount
)
