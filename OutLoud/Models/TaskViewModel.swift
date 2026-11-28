//
//  TaskViewModel.swift
//  OutLoud
//
//  Created by Fort on 19/05/2025.
//

import Foundation
import SwiftUI
import Supabase
import Combine

class TaskViewModel: ObservableObject {
    private var subscription: RealtimeSubscription?
    private let channel: RealtimeChannelV2

    init(for date: Date) {  // ✅ Accepts a date as an argument
            channel = supabase.channel("tasks_updates")
            Task {
//                await fetchTasks(for: date)
//                await listenForTaskUpdates()
            }
        }

    // Fetch existing tasks
//    func fetchTasks(for date: Date) async {
//            do {
//                let tasks: [UserTask] = try await supabase
//                    .from("tasks")
//                    .select()
//                    .execute()
//                    .value
//
//                await MainActor.run {
//                    
//
//                    let calendar = Calendar.current
//                    let selectedDay = calendar.startOfDay(for: date)
//                    
//
//                    let filteredTasks = tasks.filter { task in // Create a *new* filtered array
//                        let taskDay = calendar.startOfDay(for: task.date)
//                        
//                        return taskDay == selectedDay
//                    }
//
//                    self.homeTasks = filteredTasks // Assign the *new* array to homeTasks
//
//                    
//                }
//            } catch {
//                print("Error fetching tasks: \(error)")
//            }
//        }
//    
//



    // Listen for real-time updates
//    func listenForTaskUpdates() async {
//        subscription = channel
//            .onPostgresChange(AnyAction.self, schema: "public", table: "tasks") { [weak self] change in
//                guard let self = self else { return }
//
//                DispatchQueue.main.async {
//                    switch change {
//                    case .insert(let action):
//                        print("Insert detected:", action.record)
//                        if let newTask = self.decodeTask(action.record) {
//                            self.homeTasks.append(newTask)
//                        }
//                    case .update(let action):
//                        print("Update detected:", action.record)
//                        if let updatedTask = self.decodeTask(action.record),
//                           let index = self.homeTasks.firstIndex(where: { $0.id == updatedTask.id }) {
//                            self.homeTasks[index] = updatedTask
//                        }
//                    case .delete(let action):
//                        print("Delete detected:", action.oldRecord)
//                        if let oldTaskId = action.oldRecord["id"] as? String,
//                           let uuid = UUID(uuidString: oldTaskId) {
//                            self.homeTasks.removeAll { $0.id == uuid }
//                        }
//                    default:
//                        break
//                    }
//                }
//            }
//            await channel.subscribe()
//    }
    


//     private func decodeTask(_ record: [String: Any]) -> UserTask? {
//          guard let data = encodeToJson(from: record) else {
//         print("Error: Could not convert record to JSON Data")
//        return nil
//}
//       do {
//           let decoder = JSONDecoder()
//           decoder.dateDecodingStrategy = .custom({ decoder in
//               let container = try decoder.singleValueContainer()
//               let dateString = try container.decode(String.self)
//
//               let formatter = DateFormatter()
//               formatter.timeZone = TimeZone(secondsFromGMT: 0) // Parse as UTC
//
//               // 1. Correct format for the 'date' field (YYYY-MM-DDTHH:mm:ssZ)
//               formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
//
//               if let date = formatter.date(from: dateString) {
//                   return date
//               }
//               
//               // 2. Correct format for the 'created_at' and 'completed_at' fields (YYYY-MM-DDTHH:mm:ss.SSSZ)
//               formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
//               if let date = formatter.date(from: dateString) {
//                   return date
//               }
//
//               throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match expected format: \(dateString)")
//           })
//
//           return try decoder.decode(UserTask.self, from: data)
//
//                } catch {
//
//                 print("Error decoding task: \(error)")
//           return nil
//
//              }
//                 }
    
    func encodeToJson(from record: [String: Any]) -> Data? {
        let jsonCompatibleRecord = record.mapValues { value -> Any in
            switch value {
            case let uuid as UUID:
                return uuid.uuidString
            case let date as String:
                return date
            case let num as NSNumber:
                return num
            case is NSNull:
                return ""
            case let data as Data: // Handle Data type
                return data.base64EncodedString() // Convert to Base64 String
            case let url as URL: // Handle URL type
                return url.absoluteString
            default: // The most important part: Handle unknown types
                // Try to convert to a String. If that fails, return nil.
                return String(describing: value) // Or return nil if you want to exclude unknown types
            }
        }
        do {
            return try JSONSerialization.data(withJSONObject: jsonCompatibleRecord, options: [])
        } catch {
            print("JSON Encoding Failed: \(error.localizedDescription)")
            return nil
        }
    }




    deinit {
        subscription?.cancel()
    }
}
