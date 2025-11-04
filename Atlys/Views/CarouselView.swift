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
    @Binding var currentItemIndex: Int
    
    // MARK: - Initialization
    
    /// Creates a new carousel view with the specified items and binding to track the current item.
    /// - Parameters:
    ///   - items: An array of CarouselItems to display. If empty, default items will be used.
    ///   - currentItemIndex: Binding to track the currently centered item index.
    init(items: [CarouselItem] = [], currentItemIndex: Binding<Int>) {
        _viewModel = StateObject(wrappedValue: CarouselViewModel(items: items))
        _currentItemIndex = currentItemIndex
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            let itemWidth = geometry.size.width * 0.8
            
            // Set up the index change callback
            let _ = viewModel.onIndexChange = { index in
                currentItemIndex = index
            }
            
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
            .offset(x: calculateHorizontalOffset(geometry: geometry, itemWidth: itemWidth))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        withAnimation(.interactiveSpring(response: 0.2, dampingFraction: 0.8)) {
                            viewModel.handleDragGesture(value: value, geometryWidth: geometry.size.width)
                        }
                    }
                    .onEnded { value in
                        viewModel.handleDragGestureEnd(value: value, geometryWidth: geometry.size.width)
                    }
            )
        }
        .frame(height: viewModel.itemHeight)
    }
}

    // MARK: - Helper Methods

private extension CarouselView {
  
  func calculateHorizontalOffset(geometry: GeometryProxy, itemWidth: CGFloat) -> CGFloat {
    // Calculate the center position
    let centerPosition = (geometry.size.width - itemWidth) / 2
    
    // Calculate the offset based on current index
    let indexOffset = CGFloat(viewModel.currentIndex) * -(itemWidth + viewModel.spacing)
    
    // Add the drag offset for smooth animation
    return centerPosition + indexOffset + viewModel.offset
  }
  
}
    
    // MARK: - Preview
#Preview {
  struct PreviewWrapper: View {
    @State private var currentIndex: Int = 0
    
    var body: some View {
      VStack {
        CarouselView(currentItemIndex: $currentIndex)
          .padding()
        
        Text("Current Item Index: \(currentIndex)")
          .padding()
      }
    }
  }
  
  return PreviewWrapper()
}
