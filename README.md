# 🍎 SmartFood Security Contract

A comprehensive blockchain-based food security management platform. Track food supply chains, coordinate distributions, manage donations, and ensure food access through transparent governance and community collaboration.

## 🌾 Features

- **👥 Multi-Participant System**: Suppliers, Distributors, NGOs, and Beneficiaries with role-based access
- **🍕 Food Inventory Management**: Track food items with expiry, location, and nutritional information
- **📦 Distribution Coordination**: Organize food distributions with beneficiary tracking
- **🆘 Emergency Response**: Special emergency distribution capabilities
- **💝 Donation System**: Tax-deductible food donations with value tracking
- **📋 Request Management**: Community food requests with approval workflows
- **📊 Reputation System**: Build trust through verified participation and contributions
- **⏰ Expiry Tracking**: Automated food expiry monitoring and alerts

## 🚚 How It Works

### Platform Participation
1. **💳 Registration**: Pay 5,000 µSTX fee to join with participant type selection
2. **📍 Location Mapping**: Provide location for regional coordination
3. **⭐ Reputation Building**: Start with 100 reputation points
4. **🎯 Role-based Activities**: Engage based on your food security role

### Food Supply Chain
- **🏪 Inventory Addition**: Suppliers add food items with detailed information
- **⏰ Expiry Management**: Automated tracking of food expiration dates
- **💝 Donation Process**: Convert food items to tax-deductible donations
- **📦 Distribution Assignment**: Allocate food to community distributions
- **🔍 Quality Assurance**: Nutritional value and safety tracking

### Distribution Management
- **📋 Distribution Creation**: Organize community food distribution events
- **🆘 Emergency Mode**: Special handling for urgent food security situations
- **👥 Beneficiary Tracking**: Record food received by community members
- **⭐ Satisfaction Rating**: Beneficiaries rate distribution quality
- **📊 Impact Measurement**: Track food distributed and people served

### Community Support
- **📝 Request System**: Community members request specific food assistance
- **✅ Approval Process**: Review and approve food assistance requests
- **🤝 Collaborative Response**: Multiple participants can fulfill requests
- **🎯 Urgency Levels**: Priority handling for critical food needs

## 🔧 Contract Functions

### Participant Management

#### `register-participant`
Join the SmartFood Security platform.
```clarity
(register-participant name participant-type location contact-info)
```
- **name**: Participant's name (max 256 chars)
- **participant-type**: Role - "Supplier", "Distributor", "NGO", "Beneficiary"
- **location**: Geographic location (max 128 chars)
- **contact-info**: Contact details (max 128 chars)
- **registration-fee**: 5,000 µSTX required
- **initial-reputation**: 100 points

### Food Inventory Operations

#### `add-food-item`
Add food items to the platform inventory.
```clarity
(add-food-item name category quantity unit expiry-blocks location nutritional-value price-per-unit)
```
- **name**: Food item name (max 256 chars)
- **category**: Food category (max 64 chars)
- **quantity**: Available quantity
- **unit**: Measurement unit (max 32 chars)
- **expiry-blocks**: Blocks until expiration
- **location**: Storage location (max 128 chars)
- **nutritional-value**: Nutrition score (1-100)
- **price-per-unit**: Value per unit in µSTX

#### `donate-food`
Convert food items to charitable donations.
```clarity
(donate-food food-id quantity-donated tax-deductible)
```
- **food-id**: Food item to donate
- **quantity-donated**: Amount to donate
- **tax-deductible**: Eligible for tax deduction
- Increases donor reputation by 20 points

### Distribution Management

#### `create-food-distribution`
Organize community food distribution events.
```clarity
(create-food-distribution title description location target-beneficiaries duration-blocks emergency-distribution)
```
- **title**: Distribution event title (max 256 chars)
- **description**: Event details (max 512 chars)
- **location**: Distribution location (max 128 chars)
- **target-beneficiaries**: Expected number of people to serve
- **duration-blocks**: Event duration in blocks
- **emergency-distribution**: Mark as emergency response

#### `assign-food-to-distribution`
Allocate food items to distribution events.
```clarity
(assign-food-to-distribution distribution-id food-id quantity-assigned)
```
- **distribution-id**: Target distribution event
- **food-id**: Food item to allocate
- **quantity-assigned**: Amount to reserve
- Only distribution organizer can assign food
- Validates food availability and expiry

#### `distribute-food-to-beneficiary`
Record food distribution to beneficiaries.
```clarity
(distribute-food-to-beneficiary distribution-id beneficiary food-items total-quantity)
```
- **distribution-id**: Distribution event ID
- **beneficiary**: Registered beneficiary principal
- **food-items**: List of up to 10 food item IDs
- **total-quantity**: Total amount distributed
- Awards 10 reputation points to organizer

### Request & Approval System

#### `create-food-request`
Request food assistance from the community.
```clarity
(create-food-request food-category quantity-needed urgency-level reason location)
```
- **food-category**: Type of food needed (max 64 chars)
- **quantity-needed**: Amount requested
- **urgency-level**: Priority level (1-5 scale)
- **reason**: Explanation for request (max 512 chars)
- **location**: Request location (max 128 chars)

#### `approve-food-request`
Approve community food assistance requests.
```clarity
(approve-food-request request-id)
```
- **request-id**: Request to approve
- Any registered participant can approve requests
- Records approver for accountability

### Quality & Feedback

#### `rate-distribution`
Rate the quality of food distribution events.
```clarity
(rate-distribution distribution-id rating)
```
- **distribution-id**: Distribution to rate
- **rating**: Satisfaction score (1-10 scale)
- Only beneficiaries who received food can rate

#### `complete-distribution`
Mark distribution events as completed.
```clarity
(complete-distribution distribution-id)
```
- Only distribution organizer can complete
- Changes status from "active" to "completed"

### Platform Management

#### `verify-participant`
Verify participant authenticity (admin only).
```clarity
(verify-participant participant-principal)
```
- Awards 50 reputation points for verification

#### `deactivate-participant`
Deactivate participant account (admin only).
```clarity
(deactivate-participant participant-principal)
```

### Query Functions

#### `get-participant`
Retrieve participant profile and activity history.

#### `get-food-item`
Get detailed food item information and availability.

#### `get-distribution`
View distribution event details and statistics.

#### `get-food-request`
Access food assistance request information.

#### `get-platform-stats`
Get comprehensive platform metrics and statistics.

#### `check-food-expiry`
Verify if food items are still within expiry date.

## 🛠️ Usage Examples

### Register as Food Supplier
```bash
clarinet console
(contract-call? .smartfood-security register-participant 
  "Fresh Farms Co." 
  "Supplier" 
  "California, USA" 
  "contact@freshfarms.com")
```

### Add Food to Inventory
```bash
(contract-call? .smartfood-security add-food-item 
  "Organic Apples" 
  "Fruits" 
  u500 
  "kg" 
  u1440 
  "Warehouse A" 
  u85 
  u300)
```

### Create Emergency Distribution
```bash
(contract-call? .smartfood-security create-food-distribution 
  "Hurricane Relief Food Distribution" 
  "Emergency food assistance for hurricane victims in affected areas" 
  "Community Center, Miami" 
  u200 
  u720 
  true)
```

### Assign Food to Distribution
```bash
(contract-call? .smartfood-security assign-food-to-distribution 
  u1 
  u1 
  u100)
```

### Distribute Food to Beneficiary
```bash
(contract-call? .smartfood-security distribute-food-to-beneficiary 
  u1 
  'SP2BENEFICIARY...PRINCIPAL 
  (list u1 u2 u3) 
  u50)
```

### Create Food Request
```bash
(contract-call? .smartfood-security create-food-request 
  "Protein" 
  u20 
  u4 
  "Family of 4 needs protein sources due to job loss" 
  "Downtown District")
```

### Donate Food
```bash
(contract-call? .smartfood-security donate-food 
  u1 
  u50 
  true)
```

### Check Food Expiry
```bash
(contract-call? .smartfood-security check-food-expiry u1)
```

### Rate Distribution
```bash
(contract-call? .smartfood-security rate-distribution u1 u9)
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Installation
```bash
git clone <repository>
cd SmartFood-Security-Contract-
clarinet check
```

### Testing
```bash
npm install
npm test
```

## 📖 Contract Details

- **Contract Name**: `smartfood-security`
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Lines of Code**: 407
- **Registration Fee**: 5,000 µSTX
- **Emergency Threshold**: 100 (configurable)
- **Initial Reputation**: 100 points
- **Max Food Items per Distribution**: 10
- **Rating Scale**: 1-10 (10 = excellent)
- **Urgency Scale**: 1-5 (5 = critical)

## 🛡️ Security Features

- ✅ Participant verification for all critical functions
- ✅ One-time registration per participant
- ✅ Food ownership validation (only suppliers can manage their food)
- ✅ Distribution organizer authorization
- ✅ Expiry date validation for food assignments
- ✅ Beneficiary registration verification
- ✅ Rating system limited to actual beneficiaries
- ✅ Admin controls for participant verification and deactivation
- ✅ Quantity validation (cannot exceed available amounts)
- ✅ Status checks for active distributions

## 💰 Economics & Governance

### Platform Revenue Sources
1. **Registration Fees**: 5,000 µSTX per new participant
2. **Platform Growth**: Expanding participant network
3. **Food Value Tracking**: Transparent donation value recording
4. **Impact Measurement**: Quantifiable social impact metrics

### Food Security Economics
- **Donation Incentives**: Reputation bonuses for food donors (+20 points)
- **Distribution Rewards**: Reputation for successful distributions (+10 points)
- **Verification Benefits**: Verified participants gain +50 reputation points
- **Tax Deductible Donations**: Support for tax-deductible charitable giving

### Reputation System
- **Base Score**: 100 points for new participants
- **Donation Bonus**: 20 points per food donation
- **Distribution Bonus**: 10 points per successful distribution
- **Verification Bonus**: 50 points for platform verification
- **Trust Building**: Higher reputation indicates more reliable participants

## 🍎 Food Security Use Cases

### Community Food Programs
- **🏪 Food Banks**: Digital inventory management and distribution tracking
- **🏫 School Programs**: Coordinate school meal programs and nutrition tracking
- **👵 Senior Centers**: Manage food assistance for elderly communities
- **🏠 Homeless Shelters**: Track meals provided and nutritional outcomes

### Emergency Response
- **🌪️ Disaster Relief**: Rapid food distribution during natural disasters
- **🚨 Crisis Management**: Coordinate emergency food assistance programs
- **📞 Urgent Requests**: Priority handling for critical food security needs
- **🤝 Multi-Agency Coordination**: Collaboration between NGOs and government

### Supply Chain Management
- **🚚 Logistics Tracking**: Monitor food movement from suppliers to beneficiaries
- **⏰ Expiry Management**: Prevent food waste through expiry date monitoring
- **📊 Quality Assurance**: Nutritional value tracking and food safety
- **💝 Donation Integration**: Seamless conversion of surplus to donations

### Participant Categories
- **🏪 Suppliers**: Farmers, food manufacturers, grocery stores
- **🚚 Distributors**: Logistics companies, food banks, NGOs
- **🏛️ NGOs**: Non-profit organizations, community groups
- **👥 Beneficiaries**: Individuals and families needing food assistance

## 📊 Platform Analytics

Track key food security metrics:
- Total registered participants by type and geographic distribution
- Food inventory levels by category, location, and expiry status
- Distribution events organized and completion rates
- Beneficiaries served and satisfaction ratings
- Food requests submitted, approved, and fulfilled
- Donation values and tax-deductible amounts
- Platform reputation scores and participant verification rates

## 🌟 Impact & Outcomes

### Food Security Benefits
- **Hunger Reduction**: Direct measurement of people fed and meals provided
- **Waste Reduction**: Efficient distribution prevents food waste
- **Transparency**: Blockchain-verified food assistance claims
- **Coordination**: Improved collaboration between food security organizations

### Economic Benefits
- **Cost Efficiency**: Reduced overhead through digital coordination
- **Resource Optimization**: Better allocation of food resources
- **Donation Tracking**: Verifiable tax-deductible donation records
- **Impact Measurement**: Quantifiable social return on investment

### Social Impact
- **Community Building**: Stronger networks between food security participants
- **Dignified Assistance**: Respectful, organized food distribution processes
- **Accessibility**: Improved access to food assistance for vulnerable populations
- **Education**: Increased awareness of food security issues and solutions

## 🚀 Future Enhancements

- **🌐 Global Network**: Connect food security platforms worldwide
- **📱 Mobile Application**: Smartphone interface for participants and beneficiaries
- **🤖 AI Optimization**: Machine learning for food distribution optimization
- **📊 Nutritional Analytics**: Advanced tracking of dietary outcomes
- **🔗 Government Integration**: API connections with social services
- **📍 GPS Tracking**: Real-time location tracking for food deliveries
- **🏥 Health Integration**: Connection with healthcare providers for dietary needs

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `clarinet check`
5. Submit a pull request

## 📄 License

This project is open source. See LICENSE file for details.

## 🆘 Support

For questions or assistance:
- Create an issue on GitHub
- Join our food security community
- Contact platform administrators
- Emergency food assistance hotline

---

*Ensuring food security through blockchain-powered community collaboration* 🍎🤝
