//
//  BottomNavigationBar.swift
//  peaceapp
//
//  Created by Codex on 21/05/24.
//

import SwiftUI

struct BottomNavigationBar: View {
    @Binding var selectedTab: MainTab

    private let activeColor = Color(red: 0.02, green: 0.47, blue: 0.71)

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.black.opacity(0.05))

            HStack(spacing: 16) {
                navItem(
                    tab: .home,
                    icon: "house.fill",
                    title: "Home"
                )

                navItem(
                    tab: .topics,
                    icon: "square.grid.2x2",
                    title: "Topics"
                )

                navItem(
                    tab: .ask,
                    icon: "questionmark.circle",
                    title: "Ask Question"
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 18)
            .background(
                Color.white
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: -4)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
    }

    private func navItem(tab: MainTab, icon: String, title: String) -> some View {
        let isActive = selectedTab == tab

        return Button {
            guard selectedTab != tab else { return }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))

                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isActive ? Color.white : Color(red: 0.35, green: 0.43, blue: 0.55))
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                Group {
                    if isActive {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(activeColor)
                            .transition(.opacity)
                    } else {
                        Color.clear
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
