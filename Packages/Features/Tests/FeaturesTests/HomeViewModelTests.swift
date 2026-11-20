import Domain
import Testing
@testable import Features

@MainActor
struct HomeViewModelTests {
  @Test func startsIdle() {
    let viewModel = HomeViewModel(repository: FakeHomeRepository(result: .success(.sample)))

    #expect(viewModel.state == .idle)
    #expect(viewModel.lastSelectedItemID == nil)
  }

  @Test func loadSuccessShowsFeed() async {
    let viewModel = HomeViewModel(repository: FakeHomeRepository(result: .success(.sample)))

    await viewModel.load()

    #expect(viewModel.state == .loaded(.sample))
  }

  @Test func loadFailureShowsError() async {
    let viewModel = HomeViewModel(repository: FakeHomeRepository(result: .failure(.unavailable)))

    await viewModel.load()

    #expect(viewModel.state == .failed(.unavailable))
  }

  @Test func cancelledLoadReturnsToIdle() async {
    let viewModel = HomeViewModel(repository: FakeHomeRepository(result: .failure(.cancelled)))

    await viewModel.load()

    #expect(viewModel.state == .idle)
  }

  @Test func loadAfterFailureRetries() async {
    let repository = FakeHomeRepository(result: .failure(.unavailable))
    let viewModel = HomeViewModel(repository: repository)
    await viewModel.load()

    await repository.setResult(.success(.sample))
    await viewModel.load()

    #expect(viewModel.state == .loaded(.sample))
    #expect(await repository.callCount == 2)
  }

  @Test func loadWhenAlreadyLoadedDoesNothing() async {
    let repository = FakeHomeRepository(result: .success(.sample))
    let viewModel = HomeViewModel(repository: repository)
    await viewModel.load()

    await viewModel.load()

    #expect(await repository.callCount == 1)
  }

  @Test func selectRemembersItem() {
    let viewModel = HomeViewModel(repository: FakeHomeRepository(result: .success(.sample)))
    let id = MediaID(kind: .series, value: 42)

    viewModel.send(.select(id))

    #expect(viewModel.lastSelectedItemID == id)
  }
}

/// Hand-written fake: returns a configurable result and counts calls.
actor FakeHomeRepository: HomeRepository {
  private var result: Result<HomeFeed, RepositoryError>
  private(set) var callCount = 0

  init(result: Result<HomeFeed, RepositoryError>) {
    self.result = result
  }

  func setResult(_ result: Result<HomeFeed, RepositoryError>) {
    self.result = result
  }

  func homeFeed() async throws(RepositoryError) -> HomeFeed {
    callCount += 1
    return try result.get()
  }
}
