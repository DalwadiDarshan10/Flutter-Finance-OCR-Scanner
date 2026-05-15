# 💳 Flutter Finance OCR Scanner

A production-grade Flutter application demonstrating an advanced, offline Optical Character Recognition (OCR) parsing pipeline. This project extracts highly sensitive Credit Card and Bank Passbook details from noisy real-world images using custom mathematical and heuristic parsing engines, completely bypassing the need for paid third-party banking APIs.

---

## 📖 Project Overview

This assignment demonstrates architectural scalability, advanced state management using **BLoC**, and complex string manipulation techniques. The core objective is to showcase how to reliably extract structured data (like Account Numbers and IFSC codes) from unstructured, raw ML Kit text blocks while elegantly handling extreme OCR misreads, variable lighting, and non-standard document layouts.

**Crucial Note:** ML Kit is strictly used *only* for raw text extraction. The actual intelligence—identifying which numbers belong to which fields, correcting typos, and validating the data—is **100% manually implemented**.

---

## ✨ Features

- **Credit/Debit Card Scanner:** Intelligently extracts Card Number, Expiry Date, and Cardholder Name.
- **Bank Passbook Scanner:** Identifies Account Holder Name, Account Number, and IFSC Code using an anchor-based search strategy.
- **Image Acquisition:** Supports high-resolution imports via both device Camera and Photo Gallery.
- **Luhn Algorithm Validation:** Custom mathematical verification to ensure extracted numbers are actual financial credentials, not random barcodes.
- **OCR Noise Normalization:** Preemptively corrects common ML misreads (e.g., `O` to `0`, `I` to `1`, `SBINO` to `SBIN0`).
- **Real-Time Validation UI:** Displays confidence badges and visual feedback during extraction.

---

## 📱 Screenshots

> **Note for Reviewer:** Place screenshots here.
> 
> *Suggested Placements:*
> 1. `Home Screen` showing selection options.
> 2. `Card Scanner Preview` with detected bounds.
> 3. `Passbook Result Screen` demonstrating parsed fields with high confidence.
> 4. `Error State` showing invalid document rejection.

*(Replace with actual markdown image links: `![Home](docs/home.png)`)*

---

## 🛠 Tech Stack

- **Framework:** Flutter (Dart)
- **Architecture:** Feature-First Clean Architecture
- **State Management:** BLoC (Business Logic Component)
- **Routing:** GoRouter
- **Testing:** Unit Testing (flutter_test)

### 📦 Libraries Used

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_bloc` | `^9.1.1` | Predictable, immutable state management |
| `equatable` | `^2.0.8` | Value-based equality for BLoC states |
| `google_mlkit_text_recognition` | `^0.13.0` | On-device raw text block extraction |
| `camera` | `^0.11.0` | Native camera control and frame capture |
| `image_picker` | `^1.2.2` | Gallery selection utility |
| `go_router` | `^17.2.3` | Declarative routing configuration |

---

## 🏗 Architecture Explanation

This application strictly adheres to a **Feature-First Clean Architecture**. By organizing code by feature rather than generic layers (like `models/` or `screens/`), the application naturally scales and prevents bloated, monolithic files. 

Each domain contains:
- **Presentation Layer:** Pure UI widgets utilizing `BlocBuilder` to reactively render immutable states.
- **Domain Layer:** Contains strictly-typed data entities (equipped with `Equatable`), parsers, and custom validators.
- **Data Layer:** Infrastructure services integrating with native plugins (ML Kit).

### 📂 Folder Structure

```text
lib/
├── core/
│   ├── constants/           # Colors, TextStyles, Regex Patterns
│   ├── errors/              # Failure models
│   ├── services/            # Preprocessing utilities
│   └── utils/               # Text cleaners, normalizers
├── features/
│   └── scanner/
│       ├── data/            # MLKitOcrService, ScannerRepositoryImpl
│       ├── domain/          # Entities (BankDetails), Parsers, LuhnValidator
│       └── presentation/    # BLoC, Screens, Overlay Widgets
└── main.dart
```

---

## 🧠 OCR Processing Flow

1. **Acquisition:** Image captured via Camera or Gallery.
2. **Raw Extraction:** `google_mlkit_text_recognition` scans the image and returns raw, unstructured text blocks.
3. **Normalization:** Custom `TextCleaner` sanitizes the text (fixes character confusion, strips non-ASCII noise).
4. **Parsing Engine:** Domain-specific parsers (Card or Passbook) analyze the sanitized text, locate anchors, and extract values.
5. **Validation:** Values are mathematically verified (Luhn check) or regex-validated.
6. **State Emission:** BLoC emits a `Success` state with confidence scores, rendering the UI.

---

### 💳 Card Parsing Logic

The `CardParser` isolates sequences of 13 to 19 digits. Because OCR aggressively concatenates strings incorrectly, the engine validates all identified blocks against the **Luhn Algorithm**. If valid, confidence is set to 100%. Expiry dates are identified via standardized `MM/YY` regex. The Cardholder Name uses a heuristic fallback, stripping out structural keywords (e.g., `VALID`, `THRU`, `VISA`) and targeting the longest surviving uppercase string.

### 🏦 Passbook Parsing Logic

The `PassbookParser` uses an advanced **Label → Nearby Value** anchor strategy. 
- **IFSC:** Searches for anchors like "IFSC" or "IFS CODE", scans the subsequent two lines, normalizes characters (forcing `O` to `0` at the 5th index), and applies a strict `[A-Z]{4}0[A-Z0-9]{6}` regex.
- **Account Number:** Locates "A/C" or "ACCOUNT NO", then validates numeric sequences using the Luhn check to differentiate the account number from a CIF number or phone number.
- **Name:** Rejects noise by filtering out common passbook keywords (`BRANCH`, `ROAD`, `INDIA`) and selects capitalized names between 2 and 4 words long.

---

## 🧮 Luhn Algorithm Explanation

**Manually implemented** within `luhn_validator.dart`. 
The Luhn algorithm (Modulus 10) is a checksum formula used to validate identification numbers.
1. Starting from the rightmost digit, double the value of every second digit.
2. If doubling results in a number greater than 9, subtract 9.
3. Sum all the digits.
4. If the total modulo 10 equals 0, the sequence is mathematically valid.
*This prevents the app from confusing phone numbers or barcodes with actual credit/bank cards.*

---

## 🛡 OCR Noise Handling Strategy

ML models frequently hallucinate characters based on lighting and font kerning. The custom `TextCleaner` acts as a firewall:
- **Character Normalization:** `|` or `¦` → `1`
- **Banking Typos:** `SBINO` → `SBIN0`, `SBI1` → `SBIN`
- **Spacing:** Collapses multiple spaces and erratic tabs into standard single spaces.
- **Artifacts:** Strips non-ASCII characters that result from blurry backgrounds.

### 🚧 Edge Cases Handled
- **Missing Fields:** Gracefully returns partial data with lowered confidence scores.
- **Multiple Numbers:** Luhn validation strictly filters out phone numbers or CIF codes when searching for Account/Card numbers.
- **Low Light/Blur:** Returns clear error states if the document is unreadable, prompting the user to retake.

---

## 🔄 State Management Explanation

**BLoC (flutter_bloc)** is used to guarantee predictable state transitions.
- **Events:** `PickImageEvent`, `ProcessImageEvent`, `ResetScannerEvent`.
- **States:** `ScannerInitial`, `ScannerLoading`, `ScannerSuccess` (holds `ParsedField` entities), `ScannerFailure`.
- **Why BLoC?** It completely decouples UI from the heavy, synchronous parsing logic, preventing UI freezes and ensuring the feature can be unit-tested without rendering widgets.

---

## 🧪 Testing Information

Comprehensive Unit Tests verify the parsing and validation logic without requiring a device emulator.

**Test Coverage:**
- `luhn_validator_test.dart`: Validates checksum math.
- `card_parser_test.dart`: Injects noisy text blocks and asserts correct card extraction.
- `passbook_parser_test.dart`: Verifies the anchor-based IFSC and Name extraction logic.

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK `^3.10.4`
- Android Studio / Xcode for device emulation

### How to Run

1. Clone the repository:
   ```bash
   git clone <repository_url>
   cd solulab_assignment
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

### Build APK Command
To generate a production-ready release APK:
```bash
flutter build apk --release
```

---

## 📌 Assumptions Made

- **Camera Quality:** Assumes device camera has auto-focus capabilities.
- **Document Layout:** Passbooks follow standard Indian layouts containing an 11-character IFSC code.
- **Names:** Name extraction relies on heuristics; extremely unusual formatting or severe OCR noise may reduce name confidence.

## ⚠️ Limitations

- **Handwritten Text:** ML Kit struggles with handwritten passbooks; accuracy will drop significantly.
- **Lighting:** Requires reasonable ambient lighting. No custom exposure manipulation is implemented at the camera level.

---

## 🔮 Future Improvements

### Performance Optimizations
- Implement `Isolate` spawning for the `TextCleaner` and Parsing engines to completely offload heavy regex computations from the main UI thread.

### Production Scaling Suggestions
- **AI-Assisted Correction:** Integrate a lightweight Levenshtein distance algorithm against a local SQLite database of known valid IFSC codes.
- **Real-Time Frame Scanning:** Upgrade from static image capture to a live video stream processor that averages confidence scores across 10+ frames before finalizing extraction.

### Error Handling Strategy
- Add analytics (e.g., Firebase Crashlytics) to silently log OCR failures, allowing developers to continually refine the regex patterns based on real-world failures.

---

## 🎙 Interview Discussion Points

*(For Reviewers / Interviewers)*
- **Why no external APIs?** Showcases raw problem-solving. External APIs cost money and require internet; this solution is 100% offline and secure.
- **Why Luhn Validation?** It is the most robust way to programmatically differentiate a 16-digit card number from a 16-digit random serial number without hitting a server.
- **Why Anchor-Based Parsing for Passbooks?** Regex fails when layouts shift. Searching for a label ("IFSC") and scanning adjacent coordinates mimics how a human reads a document, making it vastly more resilient to OCR structural shifting.

---

## 👨‍💻 Author Information

**Darshan Dalwadi**
- **GitHub:** [DalwadiDarshan10](https://github.com/DalwadiDarshan10)
- **Portfolio:** [Darshan Portfolio Website](https://dalwadidarshan10.github.io/Darshan_protfolio_website/)

---

## 📄 License Section

This project is submitted as part of a technical assignment. All custom parsing logic, architectures, and UI designs are the intellectual property of the author. Third-party libraries operate under their respective open-source licenses.
