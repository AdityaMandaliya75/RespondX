# Smart Emergency Response & Incident Reporting App

**Student ID:** [Enter your StudentID here]

## 1. Screenshots of all UI screens

### Home Screen
![Home Screen](screenshots/home_screen.png)

### Report Incident Screen
![Report Incident](screenshots/report_form.png)

### Success Dialog
![Success Dialog](screenshots/success_dialog.png)

### Incident List Screen
![Incident List](screenshots/incident_list.png)

### Admin Dashboard Screen
![Admin Dashboard](screenshots/admin_dashboard.png)

## 2. Description of Implemented Modules

1. **Incident Reporting Module:**
   - Provides a comprehensive form allowing users to input the incident title, detailed description, category, and priority level.
   - Includes a simulated GPS feature to automatically fetch and attach location coordinates to the report.
   - Includes form validation to ensure no empty or invalid reports are submitted.
   - Generates a unique RFC4122-compliant UUID for every reported incident.

2. **Incident Tracking Module:**
   - Displays a list of user-reported incidents in a clear, card-based UI.
   - Shows the current status (Reported, In Progress, Resolved) and the time of reporting.
   - Implements color-coded visual cues (e.g., Red for Critical, Orange for High) to quickly convey the urgency of an incident.

3. **Admin Management Module & Dashboard:**
   - A dedicated Admin screen showing critical statistics: Total incidents, Active vs Resolved cases, and Priority-wise distribution via a pie chart.
   - Admins can view all global incidents, assign themselves or others as responders, and dynamically update the incident status.

4. **Search & Filter Module:**
   - Provides a responsive text search to locate incidents by ID, title, or keywords.
   - Includes categorized filter chips to narrow down incidents by Status, Priority, and Category simultaneously.

5. **Offline Functionality Module:**
   - Utilizes Hive (a lightweight NoSQL local database) to store all reported incidents locally on the device.
   - Allows users to report incidents even without internet access. Reports are tagged with a "pending sync" indicator.
   - Integrates with the `connectivity_plus` package to monitor network state and automatically simulates a sync queue when the connection is restored.

## 3. Explanation of Priority Handling Logic

The application implements a robust priority handling system to ensure critical emergencies are surfaced immediately to responders and administrators.

- **Weight Assignment:** Each priority level is assigned a numeric weight (Critical = 4, High = 3, Medium = 2, Low = 1).
- **Dual-Factor Sorting:** When displaying the list of incidents, the `IncidentProvider` sorts the data using a two-pass algorithm. The primary sort is based on the descending order of the priority weight. In the event of a tie (e.g., two Critical incidents), the secondary sort falls back to the `reportedAt` timestamp, prioritizing the most recent incident.
- **Visual Urgency Cues:** Critical incidents are automatically highlighted in the UI using a pulsing red border and distinct glow effects. In the Admin Dashboard, the count of Critical incidents is prioritized visually, and a custom gradient is applied when critical cases exist.

## 4. Future Scope

- **Real Backend Integration:** Replacing the Hive-based mock sync with a real backend such as Firebase Firestore or a custom REST API to enable actual multi-user interactions and real-time push notifications.
- **True GPS and Maps:** Integrating Google Maps or Mapbox SDKs for precise pin-drop location sharing and routing capabilities for assigned responders.
- **Authentication & Roles:** Implementing secure JWT-based authentication with robust role-based access control (RBAC) to securely separate Users, Responders, and Administrators.
- **Multimedia Uploads:** Allowing users to attach photos or short video clips to their incident reports to give authorities better context.

## 5. Conclusion

The Smart Emergency Response App effectively addresses the common challenges of delayed reporting and lack of centralized emergency tracking. By employing a clean, modular Flutter architecture and a robust offline-first design pattern, the application ensures that users can report incidents instantaneously—even in areas with poor network coverage. The integration of intelligent priority handling and an actionable Admin Dashboard ensures that authorities can maintain real-time visibility, prioritize critical cases efficiently, and respond to campus or workplace emergencies in a structured, timely manner.
