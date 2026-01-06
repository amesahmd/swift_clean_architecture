//
//  ContentView.swift
//  SwiftCleanCode
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        UserListView(viewModel: DIContainer.shared.makeUserListViewModel())
    }
}

#Preview {
    ContentView()
}
