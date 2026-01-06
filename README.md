# Swift Clean Architecture Reference

![Language](https://img.shields.io/badge/Language-Swift_5.0-orange?style=flat-square)
![UI Framework](https://img.shields.io/badge/UI-SwiftUI-blue?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-Clean-green?style=flat-square)
![Pattern](https://img.shields.io/badge/Pattern-MVVM-yellow?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

> A comprehensive production-grade blueprint for building scalable iOS applications. This complete guide covers strict layering, dependency injection, and implementation strategies for large teams.

---

## 📖 Table of Contents

1.  [Getting Started & Initialization](#-getting-started--initialization)
2.  [Project Anatomy](#-project-anatomy-where-files-live)
3.  [Architectural Layers](#-architectural-layers)
    *   [Domain Layer (Business Logic)](#1-domain-layer-the-core)
    *   [Data Layer (Networking & Storage)](#2-data-layer-the-provider)
    *   [Presentation Layer (UI & State)](#3-presentation-layer-the-interface)
4.  [Dependency Injection](#-dependency-injection-di)
5.  [Testing Strategy](#-testing-strategy)

---

## 🚀 Getting Started & Initialization

### The Entry Point
The application lifecycle begins in `SwiftCleanCodeApp.swift`. This is the **Composition Root** of the application where the Dependency Injection (DI) system is initialized and the initial view hierarchy is constructed.

**Standard Initialization Flow:**

1.  **App Launch**: `SwiftCleanCodeApp` struct initializes.
2.  **DI Setup**: The `DIContainer` is instantiated (singleton or shared instance).
3.  **View Construction**: The `WindowGroup` creates the `UserListView`, injecting its dependencies via the DI Container.

```swift
// SwiftCleanCodeApp.swift
@main
struct SwiftCleanCodeApp: App {
    // verify the container is ready
    let container = DIContainer.shared 

    var body: some Scene {
        WindowGroup {
            // The UI starts here, asking the container for the ViewModel
            UserListView(viewModel: container.makeUserListViewModel())
        }
    }
}
```

---

## 📂 Project Anatomy: Where Files Live

This directory structure is strict. Every file has a specific place based on its responsibility.

```text
SwiftCleanCode/
├── SwiftCleanCodeApp.swift     # Entry point (Main)
├── DI/
│   └── DIContainer.swift       # 🏭 FACTORY: Creates all objects & dependencies
├── Domain/                     # 🧠 BRAIN: Pure Swift. NO SwiftUI/UIKit import.
│   ├── Entities/               #    - Models (User, Product)
│   ├── UseCases/               #    - Actions (FetchUser, Login)
│   └── Repositories/           #    - Protocols (UserRepositoryProtocol)
├── Data/                       # 🔌 PLUMBING: Talks to outside world.
│   ├── Repositories/           #    - Implementation (UserRepository)
│   ├── Network/                #    - API Clients, Services
│   └── Models/                 #    - DTOs (Decodable structs)
└── Presentation/               # 🎨 FACE: Visuals & User Interactions.
    ├── ViewModels/             #    - Logic for Views (UserListViewModel)
    └── Views/                  #    - SwiftUI Files (UserListView)
```

### 📍 Quick File Placement Guide

| If you are creating... | Place it in... | Example |
| :--- | :--- | :--- |
| A Swift struct for data logic | **Domain/Entities** | `User.swift` |
| A set of rules (e.g., validation) | **Domain/UseCases** | `ValidateEmailUseCase.swift` |
| A contract for fetching data | **Domain/Repositories** | `UserRepositoryProtocol.swift` |
| JSON parsing logic | **Data/Models** | `UserDTO.swift` |
| An API call function | **Data/Repositories** | `UserRepository.swift` |
| A Screen or Button | **Presentation/Views** | `ProfileView.swift` |
| Button tap handling | **Presentation/ViewModels** | `ProfileViewModel.swift` |

---

## 🏗 Architectural Layers

### 1. Domain Layer (The Core)
*This is the most critical layer.* It contains the business rules and is completely isolated from the outside world (no UIKit, no networking libraries).

*   **Entities**: Simple Swift structs.
*   **Use Cases**: Classes that execute a single business action.
*   **Repository Interfaces**: Protocols defining *what* data operations are needed, but not *how* they are performed.

> **Rule**: If you change the database from CoreData to Realm, this layer MUST NOT change.

### 2. Data Layer (The Provider)
This layer answers the "How?" question. It implements the protocols defined in the Domain layer.

*   **DTOs (Data Transfer Objects)**: Structs that match the API JSON exactly.
*   **Mappers**: Functions that convert `DTOs` -> `Domain Entities`.
*   **Repository Implementation**: The actual code that calls `NetworkService`.

> **Rule**: Never use DTOs in the Presentation layer. Always map them to Domain Entities first.

### 3. Presentation Layer (The Interface)
Uses the **MVVM (Model-View-ViewModel)** pattern to display data.

*   **Views**: Declarative SwiftUI views. They listen to the ViewModel.
*   **ViewModels**: `ObservableObjects` that hold state (`@Published`). They call *Use Cases* to get data, never Repositories directly.

```mermaid
graph TD;
    View --> ViewModel;
    ViewModel --> UseCase;
    UseCase --> RepositoryProtocol;
    RepositoryImplementation -.-> RepositoryProtocol;
    RepositoryImplementation --> NetworkService;
```

---

## � Dependency Injection (DI)

We use a centralized **DI Container** to handle "Inversion of Control".

**Why?**
Instead of `UserListViewModel` creating its own API keys and services, it asks for them. This makes swapping real data with fake data for testing incredibly easy.

**How it works in this project:**
The `DI/DIContainer.swift` file acts as a factory.

```swift
final class DIContainer {
    // 1. Singleton Instance
    static let shared = DIContainer()

    // 2. Long-lived dependencies (Services)
    private lazy var networkService = NetworkService()

    // 3. Factory methods for ViewModels
    func makeUserListViewModel() -> UserListViewModel {
        let repo = UserRepository(networkService: networkService)
        let useCase = FetchUsersUseCase(repository: repo)
        return UserListViewModel(useCase: useCase)
    }
}
```

---

## 🧪 Testing Strategy

Since our logic is decoupled, we can test every layer in isolation.

*   **Unit Tests**: Located in `SwiftCleanCodeTests`.
*   **Mocking**: We create `MockUserRepository` implementing `UserRepositoryProtocol` to test ViewModels without internet.

**To Run Tests:**
1.  Open Xcode.
2.  Press `Cmd + U`.
3.  Check the "Test Navigator" tab for results.

---

## 👨‍💻 Contributing

1.  Fork the repo.
2.  Create a feature branch: `git checkout -b feature/AmazingFeature`.
3.  Commit changes: `git commit -m 'Add AmazingFeature'`.
4.  Push to branch: `git push origin feature/AmazingFeature`.
5.  Open a Pull Request.

---

