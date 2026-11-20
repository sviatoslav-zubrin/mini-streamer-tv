import Testing
@testable import DesignSystem

struct ProfilePlaceholderTests {
  @Test(arguments: [
    ("Timothée Chalamet", "TC"),
    ("Robert Downey Jr.", "RJ"),
    ("Zendaya", "Z"),
    ("  ", ""),
  ])
  func initials(name: String, expected: String) {
    #expect(ProfilePlaceholder.initials(of: name) == expected)
  }
}
