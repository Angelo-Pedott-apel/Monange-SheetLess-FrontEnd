# AI Coding Agent Instructions - Annual Budget 2026 Frontend

## Architecture Overview

This is a **Flutter web application** for budget tracking with multi-group support. The app follows a **Provider-based state management** architecture with centralized API services.

### Project Structure (Post-Cleanup)

```
lib/
├── core/                    # Shared infrastructure
│   ├── extensions/          # BuildContext extensions
│   ├── mixins/             # Reusable mixins (ProviderInitMixin, CrudProviderMixin)
│   ├── services/           # API service layer
│   └── utils/              # Utilities (DialogHelpers, ApiResponseParser)
├── config/                 # App configuration
├── models/                 # Data models (all IDs are strings)
├── providers/              # State management (ChangeNotifier providers)
├── screens/                # UI screens (organized by feature)
├── widgets/                # Reusable widgets
└── main.dart              # App entry point with MultiProvider & GoRouter
```

### Key Architecture Components

- **State Management**: Provider pattern (`lib/providers/`)
  - All providers extend `ChangeNotifier` or use `CrudProviderMixin` for CRUD operations
  - Providers are registered in `main.dart` using `MultiProvider`
  - `AuthProvider` is used as `refreshListenable` in GoRouter for automatic auth-based redirects
  - **IMPORTANT**: Use `CrudProviderMixin` for simple CRUD providers to avoid duplication

- **Routing**: GoRouter with auth-aware redirects
  - Routes redirect to `/login` if not authenticated, `/landing` if authenticated
  - Critical: Always handle the `/` root route to prevent routing errors
  - Pattern in `main.dart:56-80` shows redirect logic

- **API Communication**: Centralized in `ApiService` (`lib/core/services/api_service.dart`)
  - **Context-aware headers**: Uses `X-Group-Id`, `X-User-Id`, `X-Payment-Method-Id` headers
  - Call `ApiService.setCurrentGroup(groupId)` before group-specific API calls
  - Token management via `SharedPreferences` (access/refresh tokens)
  - Base URL is configurable via `.env` file using `flutter_dotenv`
  - Use `ApiResponseParser.parseListResponse()` for consistent response handling

## Critical Patterns & Conventions

### Provider Patterns

#### Provider Initialization in Screens

**ALWAYS use `ProviderInitMixin`** for provider initialization in StatefulWidget screens:

```dart
class _MyScreenState extends State<MyScreen> with ProviderInitMixin {
  @override
  void onProviderInit() {
    final provider = context.read<MyProvider>();
    provider.loadData();
  }
}
```

This prevents "context not available in initState" errors. See `lib/core/mixins/provider_init_mixin.dart` and examples in `categories_screen.dart`.

#### CRUD Provider Pattern

**For simple CRUD providers, use `CrudProviderMixin`** to eliminate boilerplate:

```dart
class CategoriesProvider extends ChangeNotifier with CrudProviderMixin<Category> {
  @override
  String get endpoint => 'categories';
  
  @override
  Category Function(Map<String, dynamic>) get fromJson => Category.fromJson;
  
  // Mixin provides: loadItems(), createItem(), updateItem(), deleteItem()
  // Plus: isLoading, error, items getters
}
```

**DON'T** duplicate loading/error state management across providers. The mixin handles this pattern:
- Loading state (`_isLoading`, `_error` fields)
- List response parsing (handles `response['items']`, `response['data']`, etc.)
- CRUD operations with error handling
- `notifyListeners()` calls

See `lib/core/mixins/crud_provider_mixin.dart` for implementation.

### UI Component Patterns

- **Screen Wrapper**: Use `ScreenScaffold` widget for consistent layout with TopBar
  ```dart
  ScreenScaffold(
    title: 'Categories',
    showAddButton: true,
    onAdd: _handleAdd,
    body: /* content */,
  )
  ```

- **Loading States**: Use `LoadingStateBuilder` for handling loading/error/empty states
  ```dart
  LoadingStateBuilder(
    isLoading: provider.isLoading,
    error: provider.error,
    isEmpty: provider.items.isEmpty,
    emptyMessage: 'No items found',
    child: /* success UI */,
  )
  ```

- **User Feedback**: Use `DialogHelpers` utility class (not context extensions):
  ```dart
  DialogHelpers.showSuccess(context, 'Item saved');
  DialogHelpers.showError(context, 'Operation failed');
  await DialogHelpers.showConfirmation(context, title: 'Delete?', message: '...');
  ```

### Model Conventions

All models (`lib/models/`) follow this pattern:
- `fromJson(Map<String, dynamic>)` factory constructor
- `toJson()` returns Map WITHOUT the `id` field (server manages IDs)
- IDs are **always strings** (converted via `json['id'].toString()`)

Example: `lib/models/category.dart`

### Business Logic Separation

**DON'T** put business logic in screen widgets. Move to providers:

❌ **Bad** - Calculation in UI:
```dart
// In dashboard_screen.dart
Widget build(BuildContext context) {
  final total = transactions
    .where((t) => t.year == selectedYear)
    .fold(0.0, (sum, t) => sum + t.amount);
  return Text('Total: $total');
}
```

✅ **Good** - Calculation in provider:
```dart
// In dashboard_provider.dart
double getTotalForYear(int year) {
  return _transactions
    .where((t) => t.year == year)
    .fold(0.0, (sum, t) => sum + t.amount);
}

// In dashboard_screen.dart
Text('Total: ${provider.getTotalForYear(selectedYear)}')
```

**Benefits**: Cacheable, testable, reusable, doesn't recalculate on every build.

## Configuration & Environment

### API Base URL Configuration (3 methods)

1. **Development**: Create `.env` in project root
   ```env
   API_BASE_URL=http://localhost:8080/api/v1
   ```

2. **Docker Build-Time**:
   ```bash
   docker build --build-arg API_BASE_URL=https://api.prod.com/api/v1 .
   ```

3. **Docker Runtime**:
   ```bash
   docker run -e API_BASE_URL=https://api.prod.com/api/v1 ...
   ```

Priority: Environment variable → SharedPreferences → Default

### Task Execution

Available VS Code tasks (use `run_task` tool):
- `flutter-build-web`: Production web build
- `docker-build-run`: Build and run in Docker
- `docker-compose-up`: Start with docker-compose
- `docker-compose-down`: Stop docker-compose

## Development Workflows

### Adding a New Screen

1. Create screen in `lib/screens/` extending StatefulWidget
2. Add `with ProviderInitMixin` to State class
3. Override `onProviderInit()` for provider initialization
4. Use `ScreenScaffold` for layout
5. Register route in `main.dart` GoRouter
6. Use `LoadingStateBuilder` for async operations

### Adding a New Provider

1. Create in `lib/providers/` extending `ChangeNotifier`
2. Add loading state (`_isLoading`, `_error` fields)
3. Call `notifyListeners()` after state changes
4. Register in `main.dart` MultiProvider
5. Follow existing patterns from `categories_provider.dart`

### API Integration

1. All API calls go through `ApiService` static methods
2. Set context IDs before API calls:
   ```dart
   ApiService.setCurrentGroup(groupId);
   final data = await ApiService.get('${ApiService.getBaseUrl()}/endpoint');
   ```
3. Use `ApiService.getBaseUrl()` instead of hardcoded URLs
4. Handle errors in providers, set `_error` field, show via `DialogHelpers`

## Special Considerations

### File Picker (Multi-Platform)

Use conditional imports pattern in `lib/utils/file_picker_*.dart`:
- `file_picker_web.dart` for web (uses `dart:html`)
- `file_picker_io.dart` for mobile/desktop
- `file_picker_compat.dart` exports the right implementation

### Performance Patterns

#### Avoid N+1 Queries

**DON'T** load data in loops:

❌ **Bad**:
```dart
for (final member in groupMembers) {
  final name = await userProvider.getUserName(member.userId);
  // N API calls for N members
}
```

✅ **Good** - Use caching or batch loading:
```dart
// Option 1: Provider with cache
class UserProvider {
  final Map<String, String> _nameCache = {};
  
  Future<String> getUserName(String userId) async {
    if (_nameCache.containsKey(userId)) return _nameCache[userId]!;
    final name = await _fetchUserName(userId);
    _nameCache[userId] = name;
    return name;
  }
}

// Option 2: Batch endpoint
final names = await userProvider.getUserNamesBatch(memberIds);
```

#### Provider Orchestration

**DON'T** orchestrate multiple providers in UI layer:

❌ **Bad**:
```dart
onTap: () async {
  await Future.wait([
    categoriesProvider.load(groupId),
    paymentsProvider.load(groupId),
  ]);
  await transactionsProvider.load();
  Navigator.push(...);
}
```

✅ **Good** - Create orchestration method in provider:
```dart
// In GroupProvider
Future<void> selectGroupAndLoadData(String groupId) async {
  selectGroup(groupId);
  await Future.wait([
    _categoriesProvider.load(groupId),
    _paymentsProvider.load(groupId),
  ]);
  await _transactionsProvider.load();
}

// In UI
onTap: () async {
  await groupProvider.selectGroupAndLoadData(groupId);
  Navigator.push(...);
}
```

### Group Context Requirement

Most operations require a selected group. Check before API calls:
```dart
final groupId = context.read<GroupProvider>().selectedGroupId;
if (groupId == null) {
  DialogHelpers.showError(context, AppConstants.noGroupSelected);
  return;
}
```

## Common Pitfalls to Avoid

❌ **DON'T** access providers in `initState()` without `Future.microtask` or mixin
❌ **DON'T** hardcode API URLs; always use `ApiService.getBaseUrl()`
❌ **DON'T** forget to call `notifyListeners()` in providers after state changes
❌ **DON'T** include `id` in model's `toJson()` for POST/PUT requests
❌ **DON'T** forget to set `ApiService.setCurrentGroup()` before group operations
❌ **DON'T** duplicate CRUD patterns; use `CrudProviderMixin` instead
❌ **DON'T** put business logic calculations in widgets; move to providers
❌ **DON'T** load data in loops (N+1 queries); use caching or batch endpoints
❌ **DON'T** orchestrate multiple providers in UI; create orchestration methods in providers

✅ **DO** use `ProviderInitMixin` for safe provider initialization
✅ **DO** use utility widgets (`ScreenScaffold`, `LoadingStateBuilder`, `DialogHelpers`)
✅ **DO** check if context is mounted before async operations
✅ **DO** convert all IDs to strings in `fromJson()` constructors
✅ **DO** use context extensions from `lib/core/extensions/context_extensions.dart` for navigation/snackbars
✅ **DO** use `CrudProviderMixin` for simple CRUD providers to avoid boilerplate
✅ **DO** cache expensive calculations and API responses in providers
✅ **DO** separate business logic from UI; providers handle logic, screens handle rendering

## Testing

Tests are in `test/` directory. Pattern:
- Unit tests for providers in `test/providers/`
- Widget tests for screens in `test/screens/`
- Use `flutter_test` package, `setUp()` for initialization

Run tests: `flutter test`

## Docker Deployment

Multi-stage Dockerfile:
1. **Build stage**: Flutter web build with `.env` configuration
2. **Runtime stage**: Nginx serves static files with `entrypoint.sh` for env injection

Health check on port 80, uses custom `nginx.conf` for SPA routing.
