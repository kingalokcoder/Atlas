//
//  ContentView.swift
//  Atlys
//
//  Created by Alok Ranjan on 04/11/25.
//

import SwiftUI

struct ContentView: View {
    @State private var currentIndex: Int = 0
    
    var body: some View {
        VStack {
            CarouselView(currentItemIndex: $currentIndex)
                .padding(.vertical)
            
            // You can use currentIndex to update other UI elements
            Text("Current Item: \(currentIndex + 1) of \(CarouselViewModel.defaultItems.count)")
                .padding()
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
