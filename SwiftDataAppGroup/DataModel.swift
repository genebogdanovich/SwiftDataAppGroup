//
//  DataModel.swift
//  SwiftDataAppGroup
//
//  Created by Gene Bogdanovich on 08.07.2026.
//

import Foundation
import SwiftData
import UniformTypeIdentifiers
import OSLog

private let logger = Logger(subsystem: "com.genebogdanovich.SwiftDataAppGroup", category: "Persistence")

// MARK: - DataModel

struct DataModel {
    static let shared = DataModel()
    
    let container: ModelContainer = {
        let fileManager = FileManager.default
        
        // 1. Define the exact file names and prefixes
        let storePrefix = "SwiftDataAppGroup"
        let storeName = "\(storePrefix).sqlite"
        
        // 2. Define the source (Application Support) and destination (App Group) URLs
        let applicationSupportDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let oldStoreURL = applicationSupportDirectory.appendingPathComponent(storeName)
        
        guard let appGroupURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: "group.com.genebogdanovich.SwiftDataAppGroup") else {
            fatalError("App Group not configured correctly.")
        }
        let newStoreURL = appGroupURL.appendingPathComponent(storeName)
        
        // 3. The CloudKit-Safe File Move
        // If the old store exists in Application Support, and the new one doesn't exist in the App Group, perform the move.
        if fileManager.fileExists(atPath: oldStoreURL.path) && !fileManager.fileExists(atPath: newStoreURL.path) {
            logger.info("Old store found. Beginning File Manager migration to App Group...")
            
            do {
                // CRITICAL: We must use the URL-based API with empty options to ensure we DO NOT skip hidden files (like .Prefix_SUPPORT)
                let oldDirectoryContents = try fileManager.contentsOfDirectory(
                    at: applicationSupportDirectory,
                    includingPropertiesForKeys: nil,
                    options: []
                )
                
                for fileURL in oldDirectoryContents {
                    let fileName = fileURL.lastPathComponent
                    
                    // Explicitly match Apple's exact naming conventions for Core Data/SwiftData SQLite files & sidecars
                    let isMainStore = fileName == storeName
                    let isWal = fileName == "\(storeName)-wal"
                    let isShm = fileName == "\(storeName)-shm"
                    let isSupport = fileName == ".\(storePrefix)_SUPPORT" // Hidden external storage folder for @Attribute(.externalStorage)
                    let isCKAssets = fileName == "\(storePrefix)_ckAssets" // CloudKit staging folder
                    
                    if isMainStore || isWal || isShm || isSupport || isCKAssets {
                        let destinationURL = appGroupURL.appendingPathComponent(fileName)
                        try fileManager.moveItem(at: fileURL, to: destinationURL)
                        logger.info("Moved: \(fileName)")
                    }
                }
                
                logger.info("✅ Successfully moved all files and sidecar directories to App Group.")
                
            } catch {
                logger.error("❌ Migration failed: \(error.localizedDescription)")
            }
        }
        
        // 4. SwiftData Initialization
        let schema = Schema([Item.self])
        let modelContainer: ModelContainer
        
        do {
            // Point the configuration at the NEW App Group URL.
            // If it was just migrated, SwiftData will pick up the moved files and their original UUIDs.
            let configuration = ModelConfiguration(url: newStoreURL)
            modelContainer = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create the model container: \(error)")
        }
        
        return modelContainer
    }()
    
}
