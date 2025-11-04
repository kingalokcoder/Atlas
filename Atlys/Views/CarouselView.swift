//
//  CarouselView.swift
//  Atlys
//
//  Created by Alok Ranjan on 04/11/25.
//

import SwiftUI

/// A carousel view that displays a horizontally scrolling list of items with smooth animations and scaling effects.
struct CarouselView: View {
    // MARK: - Properties
    @StateObject private var viewModel: CarouselViewModel
    
    // MARK: - Initialization
    
    /// Creates a new carousel view with the specified items.
    /// - Parameter items: An array of CarouselItems to display. If empty, default items will be used.
    init(items: [CarouselItem] = []) {
        _viewModel = StateObject(wrappedValue: CarouselViewModel(items: items))
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            let itemWidth = geometry.size.width * 0.8
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: viewModel.spacing) {
                    ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                        CarouselItemView(
                            item: item,
                            itemWidth: itemWidth,
                            itemHeight: viewModel.itemHeight,
                            geometry: geometry,
                            viewModel: viewModel
                        )
                    }
                }
                .padding(.horizontal, (geometry.size.width - itemWidth) / 2)
            }
            .content.offset(x: viewModel.offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        viewModel.handleDragGesture(value: value, geometryWidth: geometry.size.width)
                    }
                    .onEnded { value in
                        viewModel.handleDragGestureEnd(value: value, geometryWidth: geometry.size.width)
                    }
            )
        }
        .frame(height: viewModel.itemHeight)
    }
}

// MARK: - Preview
#Preview {
    CarouselView()
        .padding()
}
