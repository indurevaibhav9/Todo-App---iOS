//
//  ContentView.swift
//  Todo App
//
//  Created by rentamac on 1/28/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Item.createdAt, ascending: true)
        ],
        animation: .default
    )
    private var items: FetchedResults<Item>

    @State private var newTitle: String = ""

    var body: some View {
        NavigationView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        detailView(for: item)
                    } label: {
                        listRowView(for: item)
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Todo")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    TextField("New Item", text: $newTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 200)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }

                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                    .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            Text("Select an item")
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Row View
    private func listRowView(for item: Item) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.title ?? "Untitled")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .lineLimit(1)

                if let date = item.createdAt {
                    Text(date, formatter: itemFormatter)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(item.isCompleted ? .green : .red)
        }
        .strikethrough(item.isCompleted)
    }

    // MARK: - Detail View
    private func detailView(for item: Item) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(item.title ?? "Untitled")
                .font(.title)
                .fontWeight(.bold)

            if let date = item.createdAt {
                Text("Created at:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(date, formatter: itemFormatter)
            }

            Text(item.isCompleted ? "Status: Done" : "Status: Pending")
                .font(.headline)
                .foregroundColor(item.isCompleted ? .green : .red)

            Button(item.isCompleted ? "Undo" : "Mark as Complete") {
                item.isCompleted.toggle()
                saveContext()
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
        .navigationTitle("Details")
    }

    // MARK: - Add Item
    private func addItem() {
        withAnimation {
            let newItem = Item(context: viewContext)
            newItem.title = newTitle
            newItem.createdAt = Date()
            newItem.isCompleted = false

            saveContext()
            newTitle = ""
        }
    }

    // MARK: - Delete Item
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { items[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    // MARK: - Save Context
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("Core Data save error:", error.localizedDescription)
        }
    }
}

// MARK: - Date Formatter
private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

#Preview {
    ContentView()
        .environment(
            \.managedObjectContext,
            PersistenceController.preview.container.viewContext
        )
}
