import Testing
import Foundation
@testable import Shelf

/// Chapter 35: the Arabic and English texts that the String Catalog puts into the app.
/// The tests read the app's own language folders, so they do not depend on the simulator's language.
@MainActor
struct LocalizationTests {
    private func bundle(for language: String) throws -> Bundle {
        let app = Bundle(for: DiscoverModel.self)
        let path = try #require(app.path(forResource: language, ofType: "lproj"), "\(language).lproj is missing from the app")
        return try #require(Bundle(path: path))
    }

    private func pages(_ count: Int, _ language: String) throws -> String {
        String(localized: "\(count) pages", bundle: try bundle(for: language), locale: Locale(identifier: language))
    }

    @Test func tabTitlesAreTranslated() throws {
        let arabic = try bundle(for: "ar")
        #expect(arabic.localizedString(forKey: "Shelf", value: nil, table: nil) == "الرف")
        #expect(arabic.localizedString(forKey: "Stats", value: nil, table: nil) == "الإحصاءات")
        #expect(arabic.localizedString(forKey: "Settings", value: nil, table: nil) == "الإعدادات")
    }

    @Test func englishHasTwoPluralForms() throws {
        #expect(try pages(1, "en") == "1 page")
        #expect(try pages(5, "en") == "5 pages")
    }

    @Test func arabicHasWordsForZeroOneAndTwo() throws {
        #expect(try pages(0, "ar") == "لا صفحات")
        #expect(try pages(1, "ar") == "صفحة واحدة")
        #expect(try pages(2, "ar") == "صفحتان")
    }

    @Test func arabicUsesADifferentWordForThreeToTenThanForElevenAndMore() throws {
        // The digits may be Western or Arabic-Indic, so we check the word, not the whole text.
        #expect(try pages(5, "ar").contains("صفحات"))
        #expect(try pages(10, "ar").contains("صفحات"))
        let eleven = try pages(11, "ar")
        #expect(eleven.hasSuffix("صفحة") && !eleven.contains("صفحات"))
        let hundred = try pages(100, "ar")
        #expect(hundred.hasSuffix("صفحة") && !hundred.contains("صفحات"))
    }

    @Test func statusTitlesComeFromTheCatalog() {
        // The simulator runs these tests in English, so the English titles are what we get.
        #expect(ReadingStatus.reading.title == "Reading")
        #expect(ReadingStatus.finished.title == "Finished")
    }
}
