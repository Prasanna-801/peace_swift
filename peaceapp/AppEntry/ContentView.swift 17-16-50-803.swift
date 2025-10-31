//
//  ContentView.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI

struct ContentView: View {
    @State private var path: [Route] = []
    @State private var showsSplash = true
    @StateObject private var homeViewModel = HomeViewModel()
    @State private var selectedTab: MainTab = .home

    var body: some View {
        Group {
            if showsSplash {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showsSplash = false
                    }
                }
            } else {
                NavigationStack(path: $path) {
                    ZStack(alignment: .bottom) {
                        mainContent
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(.systemGroupedBackground))
                            .ignoresSafeArea(edges: .bottom)

                        if path.isEmpty {
                            BottomNavigationBar(selectedTab: $selectedTab)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case .home:
                            HomeView(viewModel: homeViewModel)
                        case .bookAudio(let book):
                            BookAudioView(book: book)
                        case .bookDetails(let book):
                            BookDetailsView(book: book)
                        case .faq:
                            FAQView()
                        }
                    }
                }
            }
        }
        .animation(.default, value: showsSplash)
    }

    @ViewBuilder
    private var mainContent: some View {
        switch selectedTab {
        case .home:
            HomeView(viewModel: homeViewModel)
        case .topics:
            TopicsView()
        case .ask:
            AskQuestionView()
        }
    }
}

enum Route: Hashable {
    case home
    case bookAudio(Book)
    case bookDetails(Book)
    case faq
}

enum MainTab: Hashable {
    case home
    case topics
    case ask
}
