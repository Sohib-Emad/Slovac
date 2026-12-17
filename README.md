<div align="center">

<img src="docs/assets/slovac-logo.svg" alt="Slovac logo" width="120" />

# Slovac

### افهم المسألة بصريًا، وبعدين اكتب الحل بثقة
**Understand the problem visually — then write the solution with confidence.**

An ICPC training platform that turns problem solving into a guided, visual, race-like experience:
step-by-step visual explanations, performance analytics, ghost races against an AI rival,
structured training plans, a full code workspace with progressive hints, and coach/team tracking.

![Status](https://img.shields.io/badge/status-prototype-b9dd4e?style=flat-square&labelColor=111210)
![Platform](https://img.shields.io/badge/platform-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Languages](https://img.shields.io/badge/judge-C%2B%2B17%20%C2%B7%20C%2B%2B20%20%C2%B7%20Python%20%C2%B7%20Java-111210?style=flat-square)
![UI](https://img.shields.io/badge/UI-Arabic%20RTL%20%C2%B7%20Dark%20Mode%20%C2%B7%20Mobile-8b7fd4?style=flat-square)
![Design](https://img.shields.io/badge/design-Figma-F24E1E?style=flat-square&logo=figma&logoColor=white)

<img src="docs/screenshots/01-splash.png" alt="Slovac main splash — S-track logo and Slo the ghost racer" width="880" />

</div>

---

## Table of contents

- [Overview](#overview)
- [The problem & our solution](#the-problem--our-solution)
- [Key features](#key-features)
- [Screenshots](#screenshots)
- [Design system](#design-system)
- [Tech stack](#tech-stack)
- [Flutter architecture](#flutter-architecture)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Team & branches](#team--branches)
- [Roadmap](#roadmap)
- [Contributing](#contributing)

---

## Overview

**Slovac** is a training platform built for competitive programmers preparing for **ICPC** and similar contests.
Instead of dropping the student in front of a blank editor, Slovac walks them through the *thinking* behind a
problem first — what the statement really means, how to model it, why a specific algorithm fits, and only then
how to implement it. Every attempt feeds a performance profile, every race sharpens speed under pressure, and
every week follows a plan adapted to the student's level and available hours.

The current deliverable is a complete interactive prototype: **16 screens + a main splash**, fully navigable,
with dark mode and a 390px mobile layout, designed in Figma and built as an offline HTML prototype.
The production app is planned in **Flutter** (see [Flutter architecture](#flutter-architecture)).

| | |
|---|---|
| **Screens** | 16 + main splash |
| **Team** | 4 members, one branch each |
| **Design** | [Figma file](https://www.figma.com/design/pDqFRIkeIZRlT9IoTuv3h4) — 1440×1024 desktop frames |
| **Languages judged** | C++17 · C++20 · Python · Java |
| **Identity** | S-track logo + **Slo** (سلو), the ghost racer mascot |

## The problem & our solution

**The problem.** Most ICPC trainees practice by reading editorials after failing, or by copying solutions they
don't fully understand. Feedback is binary (Accepted / Wrong Answer), weak topics stay hidden until contest day,
training is unstructured, and coaches can't see *where* each student is stuck without reading their code.

**Our solution.** Slovac closes the loop between *understanding*, *practicing* and *measuring*:

1. **Understand** — every problem is explained visually in four animated steps before any code is written.
2. **Practice** — a real code workspace with sample diffs, custom input, verdicts and progressive hints.
3. **Measure** — every attempt updates a strengths/weaknesses profile per topic.
4. **Race** — ghost races against an AI rival simulate contest pressure with a post-race report.
5. **Plan** — a structured weekly plan adapts to level, available hours and measured weaknesses.
6. **Coach** — coaches track the whole team and see exactly who is behind in which topic.

## Key features

### 🧠 Visual problem explanations
Each problem is split into four steps — **meaning of the statement → converting it to a model → why this
method → implementation** — with an animated drawing for every step, reference code at the end, and the common
mistakes students make on that problem.

### 📊 Performance analysis
After every attempt Slovac records the result, solving time, number of attempts and the topics measured.
After enough problems it produces a report of **strengths and weaknesses** per topic, so training targets the
real gaps instead of random problem sets.

### 👻 Ghost race
Race against an **AI ghost** that solves at a calibrated pace. The post-race report breaks down where time was
lost, which decisions cost penalties, and how the run compares to your previous races.

### 🗓️ Structured training
A contest-like training plan generated from your **level and available hours per week**, mixing topic drills,
timed sets and ghost races — and re-balanced automatically from your analysis report.

### 💻 Code workspace
Problem statement on the left, editor in the middle, hints and judge status on the right.
Supports **C++17, C++20, Python and Java**; run samples with **input / expected / output** comparison and
custom input; submit to get **verdict, time and memory**. Four hints are revealed one by one — the fourth
inserts the reference solution into the editor.

### 👤 Account & onboarding
Register, sign in, forgot/reset password. After registration, onboarding captures **level, handle and
available hours** and immediately generates the first training plan.

### 🧑‍🏫 Coach & team
A coach creates a team, invites students, and sees **who is behind in which topic** across the roster —
without seeing a student's code before submission, so practice stays honest.

### 🎨 Experience details
Arabic-first RTL interface (Cairo headings, IBM Plex Sans Arabic body), dark mode in the same identity,
390px mobile layout, and the **Slo** ghost mascot guiding empty states, the splash and the 404 page.

---

## Screenshots

All 17 screens from the interactive prototype (desktop, 1440px), grouped by owner.

### Sohib — Landing, account & identity

| Landing | Sign in |
|---|---|
| ![Landing](docs/screenshots/02-landing.png) | ![Sign in](docs/screenshots/10-sign-in.png) |

| Create account | Forgot password |
|---|---|
| ![Create account](docs/screenshots/11-create-account.png) | ![Forgot password](docs/screenshots/12-forgot-password.png) |

| Reset password | Design rules |
|---|---|
| ![Reset password](docs/screenshots/13-reset-password.png) | ![Design rules](docs/screenshots/16-design-rules.png) |

| Page not found | Main splash |
|---|---|
| ![Page not found](docs/screenshots/17-page-not-found.png) | ![Main splash](docs/screenshots/01-splash.png) |

### Abdul Baqi — Problems & code workspace

| Problems | Problem statement (visual explanation) |
|---|---|
| ![Problems](docs/screenshots/04-problems.png) | ![Problem statement](docs/screenshots/05-problem-statement.png) |

| Code workspace | |
|---|---|
| ![Code workspace](docs/screenshots/06-code-workspace.png) | |

### Miron Amgad — Dashboard, analysis & race

| Dashboard | Analysis |
|---|---|
| ![Dashboard](docs/screenshots/03-dashboard.png) | ![Analysis](docs/screenshots/07-analysis.png) |

| Ghost race | |
|---|---|
| ![Ghost race](docs/screenshots/08-race.png) | |

### Haneen — Onboarding, training & team

| Onboarding | Training |
|---|---|
| ![Onboarding](docs/screenshots/14-onboarding.png) | ![Training](docs/screenshots/09-training.png) |

| Team (coach view) | |
|---|---|
| ![Team](docs/screenshots/15-team.png) | |

---

## Design system

A modern, chic dashboard identity: a **black rounded sidebar** with a white pill for the active item, a very
light gray content area, **white bento cards** with large radii, huge numerals, a large black chart card, and
bold circles / dot-matrix / thick rounded progress bars as recurring motifs.

### Logo & mascot

- **Logo** — the letter **S drawn as a race track** between a lime node (start) and a lavender node (finish):
  the whole product in one mark — *understand the route, then race it*.
- **Slo (سلو)** — a friendly white ghost racer. Slo is the AI ghost you race against, the face of the splash
  screen, and the guide in empty states and the 404 page.

<div align="center">
  <img src="docs/assets/slovac-logo.svg" alt="Slovac S-track logo" width="140" />
  &nbsp;&nbsp;&nbsp;
  <img src="docs/assets/slovac-splash.svg" alt="Slovac splash artwork" width="420" />
</div>

### Colors

| Token | Light | Dark | Usage |
|---|---|---|---|
| `paper` | `#ECECEA` | `#17181D` | App background |
| `panel` | `#FFFFFF` | `#23242C` | Bento cards |
| `ink` | `#111210` | `#F2F2EC` | Primary text / sidebar |
| `ink2` | `#6E7069` | `#A3A49C` | Secondary text |
| `accent` (lime) | `#B9DD4E` | `#C2E35C` | Primary actions, badges, progress |
| `accent2` (lavender) | `#B3A6F0` | `#B3A6F0` | Secondary accent, charts |
| `code-bg` | `#141519` | `#0E0F13` | Editor / code blocks |

### Typography

| Role | Font |
|---|---|
| Headings & display numerals | **Cairo** |
| Body & UI (Arabic) | **IBM Plex Sans Arabic** |
| Code & tabular numbers | JetBrains Mono / system mono |

> In Figma, IBM Plex Sans Arabic is unavailable, so **Readex Pro** substitutes for body/UI there;
> Cairo remains the heading face in both.

### Layout rules

- Desktop frames **1440×1024**; mobile layout at **390px**; dark mode keeps the same identity and tokens.
- RTL-first: logical start/end spacing everywhere, numerals and code stay LTR.
- One primary action per card; lime is reserved for progress, success and the main CTA.

---

## Tech stack

| Layer | Choice |
|---|---|
| App | **Flutter** (Dart) — Android, iOS, Web, Desktop from one codebase |
| State management | **BLoC / Cubit** (`flutter_bloc`) |
| Routing | `go_router` with typed routes + auth guards |
| Networking | `dio` + interceptors (auth token, retry, logging) |
| Local storage | `drift` (SQLite) for offline data, `flutter_secure_storage` for tokens |
| Code editor | `code_text_field` / custom editor surface with syntax highlighting |
| Judge | Remote judge API (compile & run C++17/C++20/Python/Java, verdict + time + memory) |
| Animations | `flutter_animate`, `CustomPainter` for explanation drawings |
| Fonts | Cairo + IBM Plex Sans Arabic (bundled, offline) |
| Design | Figma → design tokens in code |
| Prototype | Offline HTML/CSS/JS (current deliverable) |

---

## Flutter architecture

Slovac is built with **Clean Architecture, feature-first**: every screen area is a self-contained feature with
its own `data / domain / presentation` layers, while shared building blocks live in `core/`. Features never
import each other directly — cross-feature communication goes through domain entities and the router.

```
┌──────────────────────────────────────────────────────────────┐
│  Presentation   Screens · Widgets · BLoC/Cubit · Painters    │
├──────────────────────────────────────────────────────────────┤
│  Domain         Entities · Repository contracts · Use cases  │
├──────────────────────────────────────────────────────────────┤
│  Data           API (dio) · Local DB (drift) · DTOs/mappers │
└──────────────────────────────────────────────────────────────┘
        ▲ dependencies point inward — domain knows nothing
          about Flutter, HTTP or storage
```

### Folder structure (`lib/`)

```
lib/
├── main.dart                  # bootstrap: DI, theme, router, error zone
├── app.dart                   # MaterialApp.router + RTL + theme wiring
│
├── core/
│   ├── theme/                 # colors, typography, radii, SlovacTheme (light/dark)
│   ├── design_system/         # bento card, pill nav, progress ring, dot matrix…
│   ├── router/                # go_router config, route names, auth guard
│   ├── network/               # dio client, interceptors, ApiException mapping
│   ├── storage/               # drift database, secure token storage, cache policy
│   ├── di/                    # get_it registrations per feature
│   ├── errors/                # Failure types (Server, Cache, Judge, Auth)
│   ├── utils/                 # formatters (time, memory), validators, extensions
│   └── widgets/               # Slo mascot, logo mark, empty/error states
│
└── features/
    ├── splash/                # main splash (S-track + Slo, loading bar)
    ├── landing/               # marketing page, feature tour, FAQ
    ├── auth/                  # sign in · create account · forgot · reset
    ├── onboarding/            # level + handle + hours → first plan
    ├── dashboard/             # home: progress, chart card, next actions
    ├── problems/              # problem list, filters, topic chips
    ├── problem_statement/     # statement + 4-step visual explanation
    ├── workspace/             # editor, samples diff, hints, judge status
    ├── analysis/              # attempts, topic strengths/weaknesses report
    ├── race/                  # ghost race, live standings, post-race report
    ├── training/              # weekly plan, timed sets, plan re-balancing
    ├── team/                  # coach roster, invites, who-is-behind view
    ├── design_rules/          # living design-system reference screen
    └── not_found/             # 404 with Slo
```

### Inside one feature

Every feature follows the same three-layer layout, e.g. `features/workspace/`:

```
workspace/
├── data/
│   ├── datasources/           # JudgeRemoteDataSource, DraftLocalDataSource
│   ├── models/                # SubmissionModel, SampleModel (JSON ⇄ entity)
│   └── repositories/          # WorkspaceRepositoryImpl
├── domain/
│   ├── entities/              # Problem, Sample, Verdict, Hint
│   ├── repositories/          # WorkspaceRepository (abstract contract)
│   └── usecases/              # RunSamples, SubmitSolution, RevealHint
└── presentation/
    ├── bloc/                  # WorkspaceBloc (events/states), HintsCubit
    ├── pages/                 # WorkspacePage (3-pane layout)
    └── widgets/               # EditorPane, SampleDiffView, JudgeStatusBar
```

### State management — BLoC / Cubit

- **Cubit** for simple, synchronous state: theme, auth form validation, hint reveal, onboarding selections.
- **BLoC** for event-driven flows: workspace run/submit lifecycle, ghost-race ticking, analysis loading.
- States are immutable (`freezed`/`equatable`), modelled as sealed unions
  (`initial / loading / success / failure`) so every screen handles loading and error explicitly.
- Blocs depend only on **use cases**, never on `dio` or the database directly — which keeps them unit-testable
  with mocked repositories (`bloc_test` + `mocktail`).

### Routing

`go_router` with a single route table mirroring the 16 screens, deep-linkable paths
(`/problems/:id`, `/workspace/:id`, `/race/:id`…), an auth redirect guard (unauthenticated → `/sign-in`,
authenticated without onboarding → `/onboarding`), and a catch-all route rendering the Slo 404 page.

### Theming & RTL Arabic

- Design tokens from Figma live in `core/theme` as a `ThemeExtension` (`SlovacColors`, `SlovacRadii`),
  with light/dark variants of the exact palette above — dark mode is a token swap, not a redesign.
- `Directionality.rtl` by default with Arabic locale; code, numerals and handles are wrapped in
  `Directionality.ltr` islands. Fonts (Cairo, IBM Plex Sans Arabic) are bundled assets — no network needed.

### Code editor & judge integration

- The editor pane is a highlighted text surface with per-language tokenizers (C++, Python, Java),
  line numbers, and draft auto-save to local storage per problem.
- **Run** sends code + sample/custom input to the judge API and renders an input/expected/output diff.
- **Submit** streams the verdict lifecycle (`queued → compiling → running → verdict`) into the judge
  status bar with time and memory; every submission is persisted to feed the analysis feature.
- **Hints** are fetched progressively (1→4); hint 4 inserts the reference solution into the editor
  and marks the attempt as assisted in the analysis profile.

### Visual explanations & race animation

Explanation drawings and the ghost-race track are rendered with `CustomPainter` driven by step/tick state
from their Cubits — vector-crisp at any size, theme-aware, and cheap to animate at 60fps without image assets.

### Offline & local storage

`drift` (SQLite) caches problems, drafts, attempts and the training plan, so practice continues offline;
submissions and race results queue and sync when connectivity returns. Tokens live in
`flutter_secure_storage`; preferences (theme, language) in `shared_preferences`.

### Testing

| Level | Tooling | Covers |
|---|---|---|
| Unit | `flutter_test`, `mocktail` | Use cases, mappers, plan generator |
| BLoC | `bloc_test` | Workspace submit flow, race state machine, auth |
| Widget | `flutter_test` | Bento cards, sample diff, hint reveal, RTL layout |
| Golden | `golden_toolkit` | All 16 screens, light/dark, 390px & desktop |
| Integration | `integration_test` | Register → onboarding → first plan → solve → analysis |

---

## Project structure

```
Slovac/
├── README.md                  # this file
├── docs/
│   ├── assets/                # logo + splash SVG artwork
│   └── screenshots/           # all 17 screens (01-splash … 17-page-not-found)
├── lib/                       # Flutter app (see architecture above)
├── test/                      # unit, bloc, widget, golden tests
├── integration_test/          # end-to-end flows
└── pubspec.yaml
```

> The interactive HTML prototype and the Figma file are the design source of truth for the Flutter build:
> screens, tokens and copy are ported 1:1 from them.

## Getting started

```bash
# 1. Clone
git clone https://github.com/Sohib-Emad/Slovac.git
cd Slovac

# 2. Install dependencies
flutter pub get

# 3. Run (pick a device: Android, iOS, Web, Desktop)
flutter run

# 4. Test
flutter test
```

**Requirements:** Flutter 3.x (stable), Dart 3.x. No API keys are needed for the prototype build;
the judge endpoint is configured in `lib/core/network/` when connecting the real backend.

## Team & branches

| Member | Screens | Branch |
|---|---|---|
| **Sohib** (صهيب) | Landing · Sign in · Create account · Forgot password · Reset password · Design rules · Page not found (+ Main splash) | `sohib` |
| **Abdul Baqi** (عبد الباقي) | Problems · Problem statement · Code workspace | `abdul-baqi` |
| **Miron Amgad** (ميرون) | Dashboard · Analysis · Race | `miron-amgad` |
| **Haneen** (حنين) | Onboarding · Training · Team | `haneen` |

Design: [Figma — Slovac, 16 screens](https://www.figma.com/design/pDqFRIkeIZRlT9IoTuv3h4)

## Roadmap

- [x] Interactive prototype — 16 screens + splash, dark mode, mobile 390
- [x] Figma design file — editable desktop frames, logo & mascot placed
- [ ] Connect Figma screens as a clickable prototype flow
- [ ] Flutter app scaffold — theme tokens, router, design-system widgets
- [ ] Auth + onboarding + first-plan generation
- [ ] Problems, visual explanations and code workspace with judge API
- [ ] Analysis profile, ghost race and training plan engine
- [ ] Coach/team dashboard and invites
- [ ] Mobile (390) and dark-mode frames in Figma

## Contributing

1. Work on **your own branch** (`sohib`, `abdul-baqi`, `miron-amgad`, `haneen`) — never push directly to `main`.
2. Keep commits small and named by screen/feature, e.g. `workspace: sample diff view`.
3. Open a **pull request to `main`** when a screen or feature is ready; another member reviews before merge.
4. Match the design system: tokens from `core/theme`, Cairo headings, IBM Plex Sans Arabic body,
   lime for primary/progress, lavender as secondary — check both light and dark, desktop and 390px.
5. Run `flutter analyze` and `flutter test` before requesting review.

---

<div align="center">

<img src="docs/assets/slovac-logo.svg" alt="Slovac" width="64" />

**Slovac** — افهم المسألة بصريًا، وبعدين اكتب الحل بثقة 👻

</div>
