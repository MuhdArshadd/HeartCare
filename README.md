# ❤️ HEARTCARE: AI-DRIVEN MOBILE APPLICATION WITH CARDIOVASCULAR HEALTH ASSISTANT FOR NCD PREVENTION IN MALAYSIA

> **⚙️ Backend Architecture:** The custom Node.js REST API powering this application can be found [here](https://github.com/MuhdArshadd/heartcare-api).

HeartCare is an award-winning mobile application developed to assist users in monitoring key health indicators, logging symptoms, and receiving intelligent feedback to support cardiovascular wellness. Originally developed as a final year Software Engineering project at Universiti Teknikal Malaysia Melaka (UTeM), it focuses on early awareness and preventive care for Non-Communicable Diseases (NCDs) in Malaysia.

## 🏆 Recognition & Awards
* **🥇 Gold Award** - International Development, Research and Innovation Exhibition (iDRIVE) 2025, UTHM.
* **🥈 Silver Award** - InnoGEN Challenge 2026, UniKL.
* **🥈 Silver Award** - 1st World Innovation in STEM Competition (WINSTEM2025) 2025.

## ✨ Core Features
* **On-Device AI Risk Assessment:** Built-in diagnostic logic using a TensorFlow Lite model trained on public datasets (70,000 data entries) to assess cardiovascular risk levels natively on the device.
* **Family Mode Tracking & Pokes:** A custom real-time map interface (Google Maps API & Geolocator) allowing families to securely monitor the location of high-risk members and send instant push notifications (via FCM) to check in.
* **Smart Treatment Planner:** Organizes health plans across Diet, Exercise, Medication, and Supplements, featuring optional AI-generated recommendations backed by trusted clinical sources (leveraging OpenAI API File Search Tools).
* **Health Metric & Symptom Logging:** Manually track vital metrics (BP, Blood Glucose, BMI, Cholesterol) and log symptom severity over time.
* **In-App Assistant:** Integrated chatbot to provide support on heart health and app-related queries.

## 🛠️ Overall Project Tech Stack
HeartCare utilizes a modern, decoupled architecture separating the on-device AI and UI from the heavy cloud processing.
* **Frontend Application:** Flutter / Dart (State Management via Provider).
* **Backend Architecture:** Node.js, Express.js, and PostgreSQL hosted on Supabase.
* **Artificial Intelligence:** TensorFlow Lite (On-device offline predictions) & OpenAI API (Cloud-based contextual treatment generation).
* **Geospatial & Mapping:** Google Maps API.
* **Cloud & Notifications:** Firebase Cloud Messaging (FCM) & Local Notifications.

## 🎯 Target Audience
Designed primarily for individuals in **Malaysia** at risk of cardiovascular diseases, specifically middle-aged adults (30–65) and those with a family history of heart-related conditions.

---

### © Copyright & Intellectual Property
© 2025 Universiti Teknikal Malaysia Melaka (UTeM). All rights reserved. 

This work is officially registered under the Intellectual Property Corporation of Malaysia (MyIPO).
* **Notification Number:** CRLY2025M10255
* **Owner:** Universiti Teknikal Malaysia Melaka (UTeM)
* **Authors:** Muhammad Arshad Bin Mohamad Din, Ummi Raba'ah Binti Hashim

Unauthorized copying, distribution, or reuse of any part of this project is strictly prohibited.