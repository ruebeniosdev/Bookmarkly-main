//
//  BookmarklyApp.swift
//  Bookmarkly
//
//  Created by MAC on 3/11/26.
//

import SwiftUI
import SwiftData

@main
struct BookmarklyApp: App {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .modelContainer(for: [Bookmark.self, Folder.self])
                .fullScreenCover(isPresented: Binding(
                    get: { !hasSeenOnboarding },
                    set: { hasSeenOnboarding = !$0 }
                )) {
                    OnboardingView(isPresented: Binding(
                        get: { !hasSeenOnboarding },
                        set: { hasSeenOnboarding = !$0 }
                    ))
                }
        }
    }
}
