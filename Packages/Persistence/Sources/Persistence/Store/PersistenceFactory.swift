import Foundation
import SwiftData
import os

/// Builds the SwiftData container and the `LocalStore` on top of it.
public enum PersistenceFactory {
  public enum Location: Sendable {
    /// Nothing touches disk; for tests, previews and UI tests.
    case inMemory
    /// A store file at this URL. The app target picks it, because where data may
    /// live is platform-specific (on tvOS only the Caches directory is reliably
    /// writable, and even that can be purged).
    case file(URL)
  }

  public static func makeStore(at location: Location) throws -> LocalStore {
    let schema = Schema(allRecordTypes)
    let configuration: ModelConfiguration
    switch location {
    case .inMemory:
      configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    case .file(let url):
      configuration = ModelConfiguration(schema: schema, url: url)
    }
    let container = try ModelContainer(for: schema, configurations: [configuration])
    Logger(subsystem: "MiniStreamer", category: "Persistence")
      .info("Store location: \(configuration.url.path(percentEncoded: false), privacy: .public)")
    return LocalStore(modelContainer: container)
  }
}
