
# ElectraNav — Intelligent Electric Vehicle Mobile Platform

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=flat-square&logo=flask&logoColor=white)
![Machine Learning](https://img.shields.io/badge/Machine_Learning-FF6F00?style=flat-square)
![Digital Twin](https://img.shields.io/badge/Digital_Twin-6366F1?style=flat-square)
![REST API](https://img.shields.io/badge/REST_API-2563EB?style=flat-square)
![Research](https://img.shields.io/badge/Research_Project-ElectraNav-0D9488?style=flat-square)

## About

**ElectraNav** is an intelligent electric vehicle mobile application designed to support battery-aware mission planning, energy prediction, charging optimization, comparative route intelligence, digital twin analytics and adaptive decision support.

Built using Flutter and Dart, the application extends the capabilities of the ElectraNav web platform into a mobile environment through a centralized intelligence backend. It enables users to plan EV journeys, evaluate route feasibility, monitor virtual battery conditions, identify charging opportunities and analyze historical mission performance.

The platform brings navigation, battery intelligence, environmental awareness and mission-level analytics together within a unified mobile experience focused on intelligent and sustainable electric mobility.

## Key Features

| Feature | Description |
|---|---|
| Intelligent Trip Planning | Battery-aware journey planning with distance, duration and energy estimation. |
| Comparative Route Intelligence | Evaluation of alternative routes using multiple mission parameters. |
| ML Energy Prediction | Backend-supported Random Forest energy prediction. |
| Battery Intelligence | Estimated energy consumption, remaining capacity, range and battery health analytics. |
| Charging Station Intelligence | Route-based charging station discovery and recommendations. |
| Charging Optimization | Estimated charging requirements, duration and cost analysis. |
| Digital Twin Analytics | Virtual battery representation with operational and diagnostic indicators. |
| Climate Intelligence | Environmental condition assessment for EV missions. |
| Road Risk Intelligence | Contextual evaluation of route and traffic-related risks. |
| Adaptive Decision Support | Mission recommendations based on battery, route and charging parameters. |
| Mission Replay | Historical mission reconstruction and performance visualization. |
| Automated PDF Reporting | Generation, preview, saving and sharing of analytical mission reports. |

## Innovation & Research Contributions

ElectraNav extends conventional mobile EV navigation through an integrated mission intelligence framework.

- Unified mobile EV mission intelligence.
- Machine learning-supported energy prediction services.
- Battery-aware and multi-criteria route evaluation.
- Virtual battery digital twin and diagnostic analytics.
- Integrated charging feasibility and risk assessment.
- Context-aware mission recommendations.
- Historical mission reconstruction and replay.
- Automated and shareable analytical PDF reports.
- Cross-platform intelligence integration through a centralized backend.
- Extensible architecture for connected vehicles and intelligent mobility ecosystems.

The primary research contribution is the coordinated integration of EV intelligence capabilities within a unified web and mobile architecture, supporting decision-making across the electric vehicle mission lifecycle.

## System Architecture

```mermaid
flowchart TD
    A[Flutter Mobile Application] --> B[Provider State Management]
    B --> C[REST API Service Layer]
    C <-->|JSON Communication| D[Centralized Flask Backend]

    D --> E[Route and Energy Intelligence]
    D --> F[Battery and Charging Intelligence]
    D --> G[Digital Twin and Mission Analytics]

    E --> H[Adaptive Decision Support]
    F --> H
    G --> H

    H --> I[Mobile Dashboards and Recommendations]
    I --> J[PDF Reporting and Mission Insights]

    K[(Datasets and ML Models)] <--> D
    L[OSRM and External Services] <--> D
```

The mobile application uses a layered architecture that separates presentation, state management and API communication. Computational intelligence and mission analysis are coordinated through the centralized Flask backend, while Flutter provides interactive dashboards, visualizations and analytical reports.

## Application Screenshots

### Dashboard & Mission Planning

| Dashboard | Intelligent Trip Planning | Trip Analysis |
|:---:|:---:|:---:|
| <img src="screenshots/dashboard.png" width="240"/> | <img src="screenshots/plan-trip.png" width="240"/> | <img src="screenshots/trip-analysis.png" width="240"/> |

### Route, Battery & Charging Intelligence

| Comparative Routes | Digital Twin | Charging Stations |
|:---:|:---:|:---:|
| <img src="screenshots/compare-routes.png" width="240"/> | <img src="screenshots/digital-twin.png" width="240"/> | <img src="screenshots/charging-stations.png" width="240"/> |

### Mission Analytics & Reporting

| Battery Analytics | Mission Replay | PDF Mission Report |
|:---:|:---:|:---:|
| <img src="screenshots/battery-analytics.png" width="240"/> | <img src="screenshots/mission-replay.png" width="240"/> | <img src="screenshots/pdf-report.png" width="240"/> |

## Technology Stack

| Category | Technologies |
|---|---|
| Mobile Framework | Flutter |
| Programming Language | Dart |
| Mobile Platform | Android |
| State Management | Provider |
| User Interface | Flutter Material Design |
| API Communication | REST API, HTTP, JSON |
| Backend | Python, Flask |
| Machine Learning | Scikit-learn, Random Forest, Joblib |
| Routing Intelligence | OSRM, OpenStreetMap, Nominatim |
| Geospatial Processing | Shapely |
| Data Processing | Pandas, NumPy |
| Reporting | PDF Generation, Preview and Sharing |
| Cloud Backend | Render |
| Version Control | Git, GitHub |

## Backend & Intelligence Integration

ElectraNav communicates with a centralized Flask backend through REST APIs to access routing, energy prediction, charging intelligence, battery analytics and mission-level decision-support services.

The backend coordinates machine learning models, geospatial datasets, environmental indicators and mission records, while the mobile application presents the processed results through interactive and user-friendly interfaces.

This architecture separates computational intelligence from mobile presentation, supporting maintainability and future platform expansion.

## Digital Twin & Battery Intelligence

The Digital Twin module provides a virtual representation of electric vehicle battery conditions through operational indicators such as state of charge, state of health, voltage, current, temperature and estimated energy consumption.

These indicators support battery condition visualization, mission feasibility assessment and intelligent decision support. The current implementation represents a software-based virtual battery environment rather than a physically synchronized vehicle digital twin.

## Automated Mission Reporting

ElectraNav provides analytical PDF reports that consolidate important mission information, including:

- Route distance and estimated travel duration.
- Predicted energy consumption and battery feasibility.
- Charging recommendations and estimated requirements.
- Mission risk indicators and analytical insights.
- Decision-support recommendations.
- Mission performance summaries.

Generated reports can be previewed, saved and shared directly through the mobile application.

## Research & Experimental Evaluation

The application has been evaluated through representative EV mission scenarios covering:

- Mobile trip planning and route visualization.
- Comparative route evaluation.
- Battery feasibility and energy analysis.
- Charging station discovery and recommendations.
- Digital twin visualization.
- Historical mission replay.
- PDF report generation and sharing.
- Mobile-to-backend API integration.

These evaluations demonstrate the functional integration of the mobile intelligence modules. Further real-world vehicle testing is required to establish physical battery synchronization, prediction accuracy and operational charging reliability.

## Future Scope

- Real-time EV telemetry integration.
- IoT-enabled and connected vehicle digital twins.
- Predictive battery maintenance.
- Live charging station occupancy and availability.
- Advanced multi-objective route optimization.
- Personalized and adaptive EV recommendations.
- Fleet management and enterprise mobility intelligence.
- Cross-platform expansion to iOS.
- Integration with vehicle manufacturers and charging networks.

## Companion Web Platform

ElectraNav Mobile is part of the ElectraNav Electric Vehicle Intelligence ecosystem, which includes a web application and centralized intelligence backend.

[ElectraNav Web Platform](https://github.com/nikhilmurugan/ElectraNav-web)

## Author

**Nikhil Murugan D P**

Developed as an academic research and innovation project focused on intelligent electric mobility, digital twin analytics and adaptive decision-support systems.

## License

All rights reserved unless otherwise specified.

---
<p align="center">
  <b>ElectraNav — Intelligent Mobility. Informed Decisions. Sustainable Journeys.</b>
</p>