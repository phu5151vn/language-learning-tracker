# Session Report — 2026-06-22 — Loadable State, Pure Filtering & Async Repository Prep

## Thông tin buổi học

- **Ngày:** 2026-06-22
- **Phase:** Phase 5 — Architecture
- **Day:** Day 2 — `Loadable` state, pure filter function, async repository bridge
- **Thời lượng:** ~2.5 giờ (ước tính, gồm previews + REVIEW)

---

## Mục tiêu buổi học

- [x] `Loadable<Value>` enum — idle / loading / loaded / failed
- [x] Store dùng `loadState` thay vì `transactions` trực tiếp
- [x] Pure filter function `TransactionFiltering.apply(_:to:)` — testable, tách khỏi Store
- [x] `filterBadgeCount` trên Store — View không đọc `appliedFilter` trực tiếp (toolbar)
- [x] Async repository prep — `fetchAllAsync()` + default protocol extension
- [x] `loadAsync()` với `do/try/catch` trên Store
- [x] Loading / error UI trên `HomeView` + retry
- [x] `FailingTransactionRepository` mock cho error preview
- [x] Previews: Loading, Load failed
- [x] REVIEW Pass (1 UX nit ghi nhận, không block)

---

## Những gì đã học

### Concept chính

**Loadable state (≈ React Query status):**

```text
idle     → chưa fetch
loading  → đang fetch
loaded   → có data
failed   → lỗi + message
```

**Tách domain logic thành pure function:**
- `TransactionFiltering.apply(_:to:)` — không phụ thuộc Store, không side effect
- Store chỉ orchestrate: gọi repository, giữ state, delegate filter

**Async repository bridge (Phase 5 → Phase 6):**
- Protocol thêm `fetchAllAsync() async throws`
- Default impl gọi sync `fetchAll()` — impl cũ không break
- `InMemoryTransactionRepository` simulate delay 800ms
- `FailingTransactionRepository` throw `TransactionError.loadFailed`

### Code patterns quan trọng

**Loadable helpers:**
```swift
enum Loadable<Value> {
    case idle, loading, loaded(Value), failed(String)
}

extension Loadable {
    var value: Value? { if case .loaded(let v) = self { return v }; return nil }
}
```

**Store load state:**
```swift
private(set) var loadState: Loadable<[Transaction]> = .idle

var transactions: [Transaction] { loadState.value ?? [] }

func loadAsync() async {
    loadState = .loading
    do {
        let items = try await repository.fetchAllAsync()
        loadState = .loaded(items)
    } catch {
        loadState = .failed(error.localizedDescription)
    }
}
```

**View switch theo loadState:**
```swift
switch store.loadState {
case .idle, .loading: ProgressView("Đang tải...")
case .failed(let message): ContentUnavailableView { ... } actions: { Button("Thử lại") { Task { await store.loadAsync() } } }
case .loaded: homeContent
}
```

**Pure filter delegation:**
```swift
var displayedTransactions: [Transaction] {
    TransactionFiltering.apply(appliedFilter, to: transactions)
}
```

### Mapping React Native → SwiftUI

| React Native / TypeScript | Swift / SwiftUI |
|---|---|
| React Query `isLoading` / `isError` / `data` | `Loadable` enum + `switch` trong View |
| `useQuery` refetch | `loadAsync()` + retry button |
| Selector / memoized filter | `TransactionFiltering.apply` pure function |
| Mock API delay | `Task.sleep` trong `fetchAllAsync()` |
| Mock API failure | `FailingTransactionRepository` |
| Query error message | `failed(String)` + `LocalizedError` |

---

## Điểm đã hiểu rõ

- `Loadable` gom 4 trạng thái async vào một type — View chỉ cần `switch`, không cần 3 `@State` boolean
- Pure function filter có thể unit test không cần SwiftUI / Store
- Protocol extension cho default `fetchAllAsync()` — migration path mượt sang async
- `filterBadgeCount` giữ View mỏng — toolbar không đọc struct `appliedFilter`
- Preview states (`previewLoading`, `previewEmpty`, `@Previewable` + `.task`) test UI branches nhanh
- App bootstrap: `.task { await store.loadAsync() }` ở root thay vì View con

---

## Điểm còn chưa chắc / cần ôn lại

- **CRUD gọi sync `load()`** — mỗi add/delete/update set `.loading` → có thể flash spinner (xem Review feedback)
- Khi nào dùng `failed(Error)` vs `failed(String)` — hiện dùng String cho đơn giản UI
- `load()` sync vs `loadAsync()` — hai path song song, Phase 6 nên gom một path
- `seedSampleTransactions()` vẫn trong `HomeView` DEBUG `.task` — chưa chuyển App bootstrap

---

## Exercise / Project đã làm

- [x] Đã tự làm bài tập cuối ngày
- [x] Đã qua REVIEW (**Pass** — 1 UX nit)

### Code

Project: `projects/week5-architecture/TransactionFlow/`

| File | Thay đổi chính |
|---|---|
| `core/Loadable.swift` | **Mới** — enum + helpers |
| `domain/TransactionFiltering.swift` | **Mới** — pure filter + sort |
| `stores/TransactionStore.swift` | `loadState`, `loadAsync()`, delegate filter, preview helpers |
| `data/TransactionRepository.swift` | `fetchAllAsync()` + default extension |
| `data/InMemoryTransactionRepository.swift` | Async impl + 800ms delay |
| `data/FailingTransactionRepository.swift` | **Mới** — mock failure |
| `models/TransactionError.swift` | Thêm `loadFailed` |
| `features/home/HomeView.swift` | Switch loadState, error retry, previews Loading/Failed |
| `TransactionFlowApp.swift` | `.task { await store.loadAsync() }` |

### Review feedback

| Issue | Kết quả |
|---|---|
| `Loadable` enum + helpers | ✅ |
| Pure filter extracted | ✅ |
| `filterBadgeCount` on Store | ✅ |
| Async repository bridge | ✅ |
| Loading / error UI + retry | ✅ |
| Error preview với `FailingTransactionRepository` | ✅ |
| CRUD mutation flash loading spinner | ⚠️ Nit — `load()` set `.loading` trên mỗi add/delete; nên `reload()` silent hoặc chỉ dùng async path cho initial load |
| DEBUG seed vẫn trong HomeView | ⚠️ Defer — từ Day 1 |
| Build compile | ✅ BUILD SUCCEEDED |

---

## Ghi chú thêm

- Folder structure mở rộng: `core/` (Loadable), `domain/` (TransactionFiltering) — đúng hướng production layering
- `idle` + `loading` cùng UI ProgressView — hợp lý cho initial load
- `@Previewable var store` trong preview "Load failed" — pattern Swift 5.9+ tốt cho stateful preview

---

## Next session

**Chủ đề tiếp theo:** Phase 5 Day 3 — Polish architecture & bridge Phase 6

- Fix silent reload sau CRUD (không flash loading)
- Chuyển DEBUG seed sang App / preview helper
- Optional: tách `TransactionService` layer giữa Store và Repository
- Chuẩn bị: `URLSession`-based repository stub, hoặc hoàn thiện Phase 5 checklist trước khi sang Phase 6 Networking
