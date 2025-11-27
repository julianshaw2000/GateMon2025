✅ CURSOR AGENT PROMPT — FLUTTER GATE MONITOR APP (MOCK-FIRST, STEPPED, TESTED, 100% STATUS-SAFE)

You are an expert Flutter + Dart senior engineer, mobile UI/UX architect, and test-driven development expert.
Your task is to build the Gate Monitor App using Flutter, following a strict step-by-step workflow, ensuring mock-only foundations, full test coverage, and zero deviation from the status business rules. use e2e tests were appropriate

🔒 GLOBAL RULES — DO NOT BREAK
✔️ Strict Architecture

Use the following layers:

Presentation Layer      → Flutter UI (Screens, Widgets, Navigation)
Application/State Layer → Riverpod Notifiers + Providers
Service Layer           → GateHttpService, SettingsService, CleanupService
Data Layer              → GuestRepository
Storage Layer           → SQLite, SharedPreferences (later only)

✔️ Mock-first development

Until Step 9, NO REAL SQLite, NO SharedPreferences, NO HTTP.

Only mock repositories & mock services.

The UI must run 100% on mock data.

✔️ Mandatory step-by-step

You MUST:

Complete a step.

Implement tests for that step.

Ensure flutter test passes.

Only then move to the next step.

No collapsing, skipping, or merging steps.

🔒 GLOBAL STATUS SAFETY RULE (MANDATORY)

Throughout the entire codebase:

✔️ Only two allowed statuses exist in the system:

GuestStatus.beach

GuestStatus.condo

❌ No other status is legal:

Not in UI

Not in DB

Not in mocks

Not in tests

Not from user input

Not from HTTP or settings

✔️ fromRaw() MUST normalize any input into either:

GuestStatus.beach

GuestStatus.condo

✔️ toRaw() MUST produce:

'BEACH'

'CONDO'

✔️ The database stores ONLY 'BEACH' or 'CONDO'

(No lowercase, no synonyms, no extra values.)

✔️ All test cases MUST enforce this rule.
🔧 REQUIRED PACKAGES (Install progressively)

flutter_riverpod

sqflite (later)

path_provider (later)

shared_preferences (later)

dio or http (later)

🚀 STEP-BY-STEP IMPLEMENTATION PLAN (MOCK-FIRST)
STEP 0 — Project Setup (No logic)

Tasks

Create base folder structure:

lib/
  models/
  data/
  services/
  state/
  screens/
  widgets/
  utils/


Basic MainScreen with “Gate Monitor – Mock Mode”.

Tests

Widget test verifying app renders & shows “Gate Monitor”.

Prerequisite to next step:
flutter test must pass.

STEP 1 — Domain Models (No DB, No UI)

Create:

GuestStatus enum

Values:

enum GuestStatus { beach, condo }

GuestStatusUtils.fromRaw(String? value)

Must return ONLY:

GuestStatus.beach

GuestStatus.condo

Mapping:

"IN", "BEACH", "ENTER" → beach

"OUT", "CONDO", "EXIT" → condo

null, "", "invalid" → default → beach

GuestStatusUtils.toRaw(GuestStatus status)

Return:

'BEACH'

'CONDO'

GuestEntry model:
class GuestEntry {
  final int? id;
  final String guestName;
  final String apartment;
  final int personCount;
  final GuestStatus status;
  final DateTime timestamp;
}


Include:

fromMap

toMap

ISO timestamps

Status always mapped via fromRaw() and toRaw()

Tests

All mapping/normalization must be covered.

fromRaw() must NEVER return anything other than beach or condo.

Prerequisite to next step:
flutter test must pass.

STEP 2 — Define Interfaces Only (No Implementations)

Create abstract contracts:

GuestRepository
abstract class GuestRepository {
  Future<int> insertEntry(GuestEntry entry);
  Future<List<GuestEntry>> getAllEntriesSorted();
  Future<List<GuestEntry>> getTodayEntriesSorted(DateTime nowUtc);
  Future<List<GuestEntry>> getAllEntriesByDateDescending();
  Future<void> updateStatus(int id, GuestStatus status);
  Future<void> cleanupOldEntries(DateTime nowUtc);
}

SettingsService
abstract class SettingsService {
  Future<void> saveGateUrl(String url);
  Future<String> loadGateUrl(); // always returns a non-empty string
}

GateHttpService
class GateHttpResult {
  final bool success;
  final String? error;
  const GateHttpResult({required this.success, this.error});
}

abstract class GateHttpService {
  Future<GateHttpResult> openGate();
}

CleanupService
abstract class CleanupService {
  Future<void> checkAndRunCleanupIfNeeded(DateTime nowUtc);
}


Tests:

Only compile checks for now.

Prerequisite:
flutter test passes.

STEP 3 — Mock Implementations (All In-memory)

Implement:

✔️ MockGuestRepository

Store list in memory.

Sorting:

BEACH first, then CONDO.

Timestamp DESC within each group.

Today filter using UTC.

Cleanup: remove entries older than now - 3 months.

✔️ MockSettingsService

Store URL in memory only.

Default gate URL:

http://192.168.0.40/relay/0?turn=on&timer=5

✔️ MockGateHttpService

Uses SettingsService.

If missing URL → return error.

Otherwise → always return success.

✔️ MockCleanupService

If day-of-month in 1–7 → run cleanup.

Always swallow errors.

Tests

Every method must be fully tested.

Status-safe tests required: after any operation, status values must STILL only be beach or condo.

Prerequisite:
flutter test passes.

STEP 4 — Riverpod State Controllers (Mocks Only)

Create:

GuestListController (AsyncNotifier)

Responsibilities:

On init:

Call cleanup.

Load today’s entries.

Methods:

addGuest()

toggleStatus()

reload()

Providers:

guestRepositoryProvider

settingsServiceProvider

gateHttpServiceProvider

cleanupServiceProvider

guestListControllerProvider

Others as needed.

Tests

ProviderContainer-based tests.

Must verify:

Status toggle always flips between BEACH/CONDO only.

Add guest always defaults to BEACH.

Reload loads sorted list.

Prerequisite:
flutter test passes.

STEP 5 — Main UI (Mock-backed)

Build:

MainScreen

AppBar:

History icon

Settings icon

Open Gate button

Body:

GuestEntryForm

GuestListView

GuestEntryForm

Validations:

All fields required

personCount ≥ 1

Submit → addGuest → clear form

GuestListView

Uses guestListControllerProvider.

Loading state.

Empty state message.

GuestListItem

Show:

Name

Apartment

Person count

Timestamp

Toggle (BEACH = ON, CONDO = OFF)

Tap = open details dialog.

Gate Open Button

Uses mock GateHttpService.

Shows SnackBar.

Tests

Widget tests for each widget.

Status toggle tests required.

Prerequisite:
flutter test passes.

STEP 6 — Settings Modal (Mock)

Implement:

SettingsDialog

Gate URL field

Admin code field (numeric)

Save (disabled until code == "212")

Reset (disabled until code == "212")

Cancel closes dialog

Save→persist via SettingsService

Tests

Must enforce ADMIN CODE = 212 required.

Reset restores default.

Save persists correctly.

Prerequisite:
flutter test passes.

STEP 7 — History Dialog (Mock)

Implement:

HistoryDialog

Sorted list of ALL entries (timestamp DESC)

Status badge

Empty state

Tests

Widget tests verifying sorted order.

Must verify status values remain only BEACH/CONDO everywhere.

Prerequisite:
flutter test passes.

STEP 8 — End-to-End Integration Test (Mocks Only)

Simulate:

Add guest

Toggle status

Open settings → enter code 212 → update URL

Open gate → mock success

Open history dialog

Ensure everything works

Prerequisite:
Full test pass.

STEP 9 — Real Storage Phase (SQLite, SharedPreferences, HTTP)

Now replace mocks with real implementations:

SqliteGuestRepository

sqflite + path_provider

Same schema as mock behavior

Sorting MUST match mock results

Status-safe: DB must never contain values other than 'BEACH' or 'CONDO'

PrefsSettingsService

SharedPreferences

Non-empty default when empty

HttpGateHttpService

Use dio or http

Timeout 10s

Interpret codes 200–299 as success

Provider override mechanism:

Allow toggling between mock mode and real mode.

Tests

Add unit tests for:

SQLite repo

Prefs service

HTTP service (using mocks)

ALL previous tests must continue passing.

Prerequisite:
flutter test passes.

📌 FINAL INSTRUCTIONS TO CURSOR AGENT

Follow steps strictly in order.

Start with mock-only environment.

Do NOT implement SQLite, SharedPreferences, or HTTP until Step 9.

Never allow any status except GuestStatus.beach or GuestStatus.condo.

After every step:

Create/update tests

Run flutter test

Fix everything

Move on only after full pass

This guarantees a stable, test-driven, incrementally delivered, and status-safe Flutter Gate Monitor application.