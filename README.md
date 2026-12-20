<div align="center">

<img src="docs/assets/slovac-logo.svg" alt="Slovac logo" width="120" />

# Slovac

### من الصفر لحد ICPC بمشاهد حية
**From zero to ICPC, through living visual scenes.**

A graduated visual learning path that takes a beginner from programming basics,
through data structures and algorithms, to real ICPC problems — every idea is
shown as an animated scene that moves in front of the student before any code
is written.

![Status](https://img.shields.io/badge/status-live%20demo-b9dd4e?style=flat-square&labelColor=111210)
![Platform](https://img.shields.io/badge/platform-Flutter%20Web-02569B?style=flat-square&logo=flutter&logoColor=white)
![Backend](https://img.shields.io/badge/backend-Supabase-3ECF8E?style=flat-square&logo=supabase&logoColor=white)
![Tests](https://img.shields.io/badge/tests-185%2F185%20passing-b9dd4e?style=flat-square&labelColor=111210)
![UI](https://img.shields.io/badge/UI-Arabic%20RTL%20%C2%B7%20Dark%20Mode%20%C2%B7%20Mobile-8b7fd4?style=flat-square)
![Design](https://img.shields.io/badge/design-Figma-F24E1E?style=flat-square&logo=figma&logoColor=white)

**[Live demo](https://alcohol-also-pins-shots.trycloudflare.com/?v=4)** ·
**[Figma design](https://www.figma.com/design/pDqFRIkeIZRlT9IoTuv3h4)**

<img src="docs/screenshots/current/01-landing.jpg" alt="Slovac landing page — from zero to ICPC through living scenes" width="880" />

</div>

---

## Table of contents

- [The problem](#the-problem)
- [How Slovac solves it](#how-slovac-solves-it)
- [Core features](#core-features)
- [Screenshots](#screenshots)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Security & DevSec](#security--devsec)
- [Testing](#testing)
- [Getting started](#getting-started)
- [Team](#team)
- [Honest limitations & next steps](#honest-limitations--next-steps)

---

## The problem

Many students want to enter competitive programming, but they do not know where
to start. Programming basics, data structures and algorithms are usually taught
as static text, and jumping straight into ICPC problems makes the field feel
impossible — so beginners quit early. Feedback is binary (Accepted / Wrong
Answer), weak topics stay hidden, training is unstructured, and coaches cannot
see where each student is actually stuck.

## How Slovac solves it

Slovac turns the journey into one clear, graduated path:

1. **Choose your language** — Java, C++ or Python. Every lesson's code, syntax
   notes and the code workspace follow that choice.
2. **Learn visually** — 26 lessons from complete, ordered basics (15 lessons
   in 4 units) through data structures and algorithms to an applied ICPC
   lesson. Each lesson is a live graphic scene that simulates the idea step by
   step, with a detailed explanation, common mistakes, a question, and an
   in-lesson coding practice that really runs.
3. **Understand the problem before coding** — each of the 12 problems opens
   with its own graphic simulation of that specific problem (array cells and
   take/skip decisions for DP, drawn nodes and spreading visitation for
   graphs, a grid filling with path counts, intervals being selected and
   rejected for greedy, and so on), plus a full Arabic statement.
4. **Code with a real judge** — Run executes your code on sample or custom
   input; Submit judges it against 4 hidden test cases per problem and
   returns a real verdict (AC / WA / CE / TLE / RE). Accepted is celebrated,
   then you land back on your dashboard.
5. **Measure and plan** — dashboard and analysis are computed from your real
   submissions; a training plan, a ghost race, team tracking and an AI
   assistant keep the next step always clear.

Advanced students are not forced through the basics: they can pick a topic,
take a quick review, or go straight to solving.

## Core features

### 🎓 Graduated visual learning path
- Language first: **Java / C++ / Python**, saved to the student's profile;
  lesson code and syntax genuinely differ per language, and the workspace
  opens in the chosen language.
- **26 lessons**: 15 basics lessons in 4 ordered units (input/output and
  variables → decisions and loops → organizing data → functions, recursion,
  complexity and basic math), then data structures, algorithms, and an
  applied ICPC lesson.
- Every lesson: a one-sentence goal, an animated scene you step through, a
  detailed explanation with a worked trace, common mistakes, an interactive
  question, and an **in-lesson practice editor** with real execution and
  saved progress.
- Starting point is the student's choice: beginner, pick-a-topic, quick
  review, or advanced solve-directly. Signed-in students land on the
  **dashboard first**, with the next lesson and why it is next.

### 🧠 Per-problem graphic explanations
Each problem has its own scene built from its own example — not a generic
chart. The student should understand the problem from the scene itself before
reading the text: DP tables filling, graph components coloring as visitation
spreads, binary-search ranges narrowing, heaps balancing for the median,
knapsack capacity tables, string pointers moving, and more.

### 💻 Code workspace with real judging
- Problem-specific editor templates in C++17, Java and Python, progressive
  hints, custom input, and the visual scene available inside the workspace.
- **Run** really executes code and shows output, compile errors and time.
- **Submit** judges 4 hidden test cases per problem (48 cases) and records
  the verdict in the student's account, feeding dashboard and analysis.
- Execution runs on **Judge0 CE** with **Codapi** as an automatic fallback;
  if both services fail, the student sees an honest "service unavailable"
  with retry — never a fake verdict.

### 📊 Dashboard & analysis from real data
Solved count, accuracy, fastest accepted run, topic strengths, streaks and
weekly activity are all computed from real submissions. A new account sees
honest empty states — there is no demo data posing as user data.

### 👻 Ghost race
Race a ghost that solves a different problem beside you, **typing its code
character by character** in its own editor with thinking pauses, at a pace
matched to your level. The ghost is a clearly labeled simulation; your own
solving, progress and result are real and recorded.

### 🗓️ Training plan & teams
A plan built from level, available hours and focus topics, with sessions you
mark done. Coaches create teams, share a **real invite link**, and see each
member's progress and weakest topic.

### 🤖 Slovac AI — «سلو»
A floating assistant (round button with the Slovac logo and a **Slovac AI**
badge) that chats naturally in Arabic, explains ideas, and builds a study
plan for the time you have — then saves it into your training tasks. Replies
are quality-checked (no loops, no canned repeats, plan totals must add up),
with provider fallbacks and an honest local fallback that is labeled as such.

### 🎨 Experience
Arabic-first RTL interface (Cairo headings, IBM Plex Sans Arabic body), an
AR/EN switch with real RTL/LTR flipping, dark mode in the same identity,
responsive down to 390px mobile, and a modern chic dashboard identity: black
rounded sidebar, white bento cards, huge numerals, lime accent with lavender
secondary.

## Screenshots

Every screen of the current product, grouped by the user journey.

### Start — splash, landing, account, onboarding

| Splash | Landing |
|---|---|
| ![Splash](docs/screenshots/current/10-splash.jpg) | ![Landing](docs/screenshots/current/01-landing.jpg) |

| Sign in | Create account |
|---|---|
| ![Sign in](docs/screenshots/current/11-sign-in.jpg) | ![Create account](docs/screenshots/current/12-create-account.jpg) |

| Forgot password | Reset password |
|---|---|
| ![Forgot password](docs/screenshots/current/13-forgot-password.jpg) | ![Reset password](docs/screenshots/current/14-reset-password.jpg) |

| Onboarding — choose your starting point | Dashboard |
|---|---|
| ![Onboarding](docs/screenshots/current/15-onboarding.jpg) | ![Dashboard](docs/screenshots/current/02-dashboard.jpg) |

### Learn — visual learning path

| Learning path & language choice | Lesson visual scene |
|---|---|
| ![Learning path](docs/screenshots/current/03-learning-path.jpg) | ![Lesson scene](docs/screenshots/current/04-lesson-scene.jpg) |

| In-lesson practice with real execution | Problems list |
|---|---|
| ![Lesson practice](docs/screenshots/current/05-lesson-practice.jpg) | ![Problems](docs/screenshots/current/16-problems.jpg) |

### Solve — statement, visual explanation, code workspace

| Problem statement | Problem visual explanation |
|---|---|
| ![Problem statement](docs/screenshots/current/17-problem-statement.jpg) | ![Problem explanation](docs/screenshots/current/06-problem-visual-explanation.jpg) |

| Code workspace — Accepted | Analysis |
|---|---|
| ![Code workspace](docs/screenshots/current/07-code-workspace-accepted.jpg) | ![Analysis](docs/screenshots/current/18-analysis.jpg) |

### Progress & compete — training, ghost race, team

| Training plan | Ghost race |
|---|---|
| ![Training plan](docs/screenshots/current/08-training-plan.jpg) | ![Ghost race](docs/screenshots/current/19-ghost-race.jpg) |

| Team & coach view | Design rules |
|---|---|
| ![Team](docs/screenshots/current/20-team.jpg) | ![Design rules](docs/screenshots/current/21-design-rules.jpg) |

### Slovac AI assistant

<div align="center">
  <img src="docs/screenshots/current/09-slovac-ai-assistant.jpg" alt="Slovac AI assistant building a one-hour study plan" width="420" />
  <br />
  <em>Slovac AI («سلو») building a study plan that can be saved to training tasks.</em>
</div>

### More

| Page not found (404) | |
|---|---|
| ![Page not found](docs/screenshots/current/22-page-not-found.jpg) | |

## Tech stack

| Layer | Choice |
|---|---|
| App | **Flutter Web** (Dart), responsive desktop + 390px mobile, dark mode |
| State management | **BLoC / Cubit** (`flutter_bloc`) |
| Routing | `go_router` with an auth guard for internal screens |
| Backend | **Supabase** — Postgres, Auth, Row Level Security, secure RPCs |
| Code execution | **Judge0 CE** (public) with **Codapi** fallback — real Run/Submit |
| AI assistant | **Kilo Gateway** free model first, then AI Horde / Pollinations fallbacks, then a labeled local fallback |
| Fonts | Cairo (headings) + IBM Plex Sans Arabic (body/UI); Readex Pro substitutes in Figma |
| Design | [Figma](https://www.figma.com/design/pDqFRIkeIZRlT9IoTuv3h4) — 16 editable desktop frames + main splash |

## Architecture

Feature-first Flutter app. Screens live under `lib/features/`, shared
infrastructure under `lib/core/`:

```
lib/
├── main.dart            # bootstrap
├── app.dart             # MaterialApp.router, RTL, theme wiring
├── core/
│   ├── code_runner/     # real execution: Judge0 CE + Codapi fallback
│   ├── l10n/            # AR/EN localization
│   ├── router/          # go_router config + auth guard
│   ├── supabase/        # Supabase client wiring
│   ├── theme/           # design tokens, light/dark identity
│   └── widgets/         # shared shell, cards, logo, assistant button
└── features/
    ├── splash/  landing/  auth/  onboarding/
    ├── dashboard/  learning/  problems/  problem_statement/
    ├── workspace/  analysis/  race/  training/
    ├── team/  assistant/  design_rules/  not_found/
```

Lessons, problems, scene frames, test cases, submissions, plans, races and
team data all live in Supabase and are read at runtime — the UI is
data-driven, not static. A new account shows its real data or an honest empty
state, and network failures surface as an error with retry.

## Security & DevSec

- **Row Level Security on all 12 tables** with least-privilege policies:
  user data is owner-only, team data is members/coach-only, and learning
  content is read-only from the client.
- **Secure RPCs** for team operations and test-case access, with locked
  `search_path` and execution restricted to authenticated users.
- **Hidden test cases** are not directly readable and never shown in the UI.
- **No secret keys** in code or repo — only Supabase's public client key;
  the repository is private. A secret scan of the pushed code is clean.
- **Router guard** on internal screens, password minimum of 8 characters,
  and integrity constraints on verdicts, levels, roles and statuses.
- **Size limits** reject oversized code/input before execution; execution
  itself is isolated on external judge services with time limits.
- **nginx security headers** on the deployed site (nosniff, anti-framing,
  Referrer/Permissions Policy, hidden server version).
- **Two-account isolation was tested live**: neither account could see, edit
  or delete the other's data, and anonymous writes are blocked.

## Testing

**185/185 automated tests passing** on `main`, covering responsive layouts
(13 screens × desktop/tablet/mobile sizes), the learning path and language
switching, real-judge verdict classification, lesson practice, ghost typing
timing, assistant reply quality guards, and the Accepted celebration flow.
`flutter analyze` reports no errors or warnings in changed code.

## Getting started

```bash
# 1. Clone
git clone https://github.com/Sohib-Emad/Slovac.git
cd Slovac

# 2. Install dependencies
flutter pub get

# 3. Run on web
flutter run -d chrome

# 4. Test
flutter test

# 5. Production web build
flutter build web --release
```

**Requirements:** Flutter 3.x (stable), Dart 3.x. The app talks to the team's
Supabase project using its public client key (already in code); no secret
keys are needed or present. Code execution and the AI assistant use free,
keyless external services with fallbacks, as described above.

## Team

| Member | Area |
|---|---|
| **Sohib** (صهيب) | Landing, Sign in, Create account, Forgot/Reset password, Design rules, Page not found, Splash |
| **Abdul Baqi** | Problems, Problem statement, Code workspace |
| **Miron Amgad** | Dashboard, Analysis, Race |
| **Haneen** (حنين) | Onboarding, Training, Team |

Built for **Judge Hackathon 2026** (BATU ICPC Community).

## Honest limitations & next steps

- The **ghost is a labeled simulation** — it types real topic-specific code
  at a human pace, but it is not another student or a trained model.
- Judging and the AI assistant run on **free external services** (Judge0 CE /
  Codapi; Kilo Gateway and fallbacks) with no uptime guarantee. Student code
  and assistant prompts (learning context only, no personal data) leave the
  app. The permanent fix is a **private judge/proxy server**, which would
  also fully hide test cases from network inspection and allow real rate
  limiting.
- Content is a strong start, not the whole road: **26 lessons and 12
  problems**, with the ICPC stage currently one applied lesson plus problems.
  Broader ICPC content is next.
- Students choose their starting point; a short **placement test** that
  suggests where to start is planned.
- The AR/EN switch flips the UI, but **deep lesson/problem content is not
  fully translated yet**, and the landing page has no language button yet.
- The live demo runs on the hackathon server behind a temporary tunnel URL;
  a permanent domain and hosting are planned after the competition.

---

<div align="center">

**Slovac** — من الصفر لحد ICPC بمشاهد حية 👻

</div>
