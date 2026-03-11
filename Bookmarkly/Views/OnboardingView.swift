import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Your Digital Library",
            subtitle: "Save anything you find online. We'll automatically fetch the best preview for you.",
            icon: "bookmark.circle.fill",
            color: .blue,
            features: ["Auto Metadata Fetching", "Visual Previews", "One-Tap Saving"]
        ),
        OnboardingPage(
            title: "Organize with Ease",
            subtitle: "Group your links into custom folders and tags to find them exactly when you need them.",
            icon: "folder.fill.badge.plus",
            color: .orange,
            features: ["Custom Folders", "Smart Tagging", "Visual Organization"]
        ),
        OnboardingPage(
            title: "Never Miss a Read",
            subtitle: "Set reminders for important links and get notified when it's time to dive back in.",
            icon: "bell.badge.fill",
            color: .red,
            features: ["Timed Reminders", "Push Notifications", "Reading Progress"]
        ),
        OnboardingPage(
            title: "Ready to Start?",
            subtitle: "Join thousands of users organizing their digital lives with Bookmarkly.",
            icon: "sparkles",
            color: .purple,
            features: ["Privacy Focused", "Lightning Fast", "Always Syncing"]
        )
    ]
    
    var body: some View {
        ZStack {
            // Background Gradient
            pages[currentPage].color.opacity(0.15)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: currentPage)
            
            VStack {
                // Skip Button
                HStack {
                    Spacer()
                    Button("Skip") {
                        withAnimation { isPresented = false }
                    }
                    .foregroundColor(.secondary)
                    .padding()
                }
                
                // Content Carousel
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page Indicator & Action Button
                VStack(spacing: 24) {
                    // Custom Indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? pages[currentPage].color : Color.secondary.opacity(0.3))
                                .frame(width: currentPage == index ? 24 : 8, height: 8)
                                .animation(.spring(), value: currentPage)
                        }
                    }
                    
                    // Main Action Button
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation { currentPage += 1 }
                        } else {
                            withAnimation { isPresented = false }
                        }
                    } label: {
                        Text(currentPage == pages.count - 1 ? "Get Started" : "Continue")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(pages[currentPage].color.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: pages[currentPage].color.opacity(0.3), radius: 10, y: 5)
                    }
                    .padding(.horizontal, 32)
                }
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let features: [String]
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            // Hero Icon with Glassmorphism effect
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 180, height: 180)
                    .blur(radius: 20)
                
                Image(systemName: page.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundStyle(page.color.gradient)
                    .symbolEffect(.bounce, value: page.title)
            }
            .padding(.top, 40)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            // Feature Chips
            VStack(spacing: 12) {
                ForEach(page.features, id: \.self) { feature in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(page.color)
                        Text(feature)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground).opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 40)
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
