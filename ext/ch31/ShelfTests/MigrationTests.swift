import Testing
import SwiftData
import Foundation

// Chapter 31: a lightweight migration, tried on a small stand-alone model (not on Shelf's own Book).
// Each version of the schema is an enum that lists its models. The two "Note" classes have the same name on purpose:
// they are two versions of the same entity.

enum NotesSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [Note.self] }

    @Model
    final class Note {
        var text: String
        init(text: String) { self.text = text }
    }
}

enum NotesSchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }
    static var models: [any PersistentModel.Type] { [Note.self] }

    @Model
    final class Note {
        var text: String
        // The new property has a default value, so SwiftData can fill it in for the old rows by itself.
        var stars: Int = 0
        init(text: String, stars: Int = 0) {
            self.text = text
            self.stars = stars
        }
    }
}

enum NotesMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [NotesSchemaV1.self, NotesSchemaV2.self] }
    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: NotesSchemaV1.self, toVersion: NotesSchemaV2.self)]
    }
}

@MainActor
struct MigrationTests {
    private func temporaryStoreURL() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "migration-\(UUID().uuidString).store")
    }

    @Test func lightweightMigrationKeepsOldRowsAndFillsTheNewProperty() throws {
        let url = temporaryStoreURL()

        // 1. Create a store with the OLD schema and save one note.
        do {
            let oldSchema = Schema(versionedSchema: NotesSchemaV1.self)
            let oldContainer = try ModelContainer(
                for: oldSchema,
                configurations: ModelConfiguration(schema: oldSchema, url: url)
            )
            oldContainer.mainContext.insert(NotesSchemaV1.Note(text: "written with version 1"))
            try oldContainer.mainContext.save()
        }

        // 2. Open the SAME file with the NEW schema and the migration plan.
        let newSchema = Schema(versionedSchema: NotesSchemaV2.self)
        let newContainer = try ModelContainer(
            for: newSchema,
            migrationPlan: NotesMigrationPlan.self,
            configurations: ModelConfiguration(schema: newSchema, url: url)
        )
        let notes = try newContainer.mainContext.fetch(FetchDescriptor<NotesSchemaV2.Note>())

        // 3. The old row is still there, and the new property has its default.
        #expect(notes.count == 1)
        #expect(notes.first?.text == "written with version 1")
        #expect(notes.first?.stars == 0)
    }
}
