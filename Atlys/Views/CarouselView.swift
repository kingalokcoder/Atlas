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
    @State private var hasAppeared = false
    
    // MARK: - Initialization
    init(items: [CarouselItem] = [], currentItemIndex: Binding<Int>) {
        _viewModel = StateObject(wrappedValue: CarouselViewModel(items: items))
        _currentItemIndex = currentItemIndex
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            CarouselContent(
                geometry: geometry,
                viewModel: viewModel,
                currentItemIndex: $currentItemIndex,
                hasAppeared: $hasAppeared
            )
        }
        .frame(height: viewModel.itemHeight)
    }
}

// MARK: - Carousel Content View
private struct CarouselContent: View {
    let geometry: GeometryProxy
    let viewModel: CarouselViewModel
    @Binding var currentItemIndex: Int
    @Binding var hasAppeared: Bool
    
    private var itemWidth: CGFloat {
        geometry.size.width * 0.8
    }
    
    var body: some View {
        itemsStack
            .offset(x: viewModel.calculateHorizontalOffset(geometryWidth: geometry.size.width, itemWidth: itemWidth))
            .modifier(InitialSetupModifier(
                viewModel: viewModel,
                currentItemIndex: $currentItemIndex,
                hasAppeared: $hasAppeared
            ))
            .modifier(CarouselDragGesture(
                viewModel: viewModel,
                geometryWidth: geometry.size.width
            ))
    }
    
    private var itemsStack: some View {
        HStack(spacing: viewModel.spacing) {
            ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                makeCarouselItem(for: item, at: index)
            }
        }
    }
    
    private func makeCarouselItem(for item: CarouselItem, at index: Int) -> some View {
        CarouselItemView(
            item: item,
            itemWidth: itemWidth,
            itemHeight: viewModel.itemHeight,
            geometry: geometry,
            viewModel: viewModel
        )
        .scaleEffect(viewModel.calculateItemScale(
            for: index,
            geometryWidth: geometry.size.width,
            itemWidth: itemWidth
        ))
    }
}

// MARK: - Initial Setup Modifier
private struct InitialSetupModifier: ViewModifier {
    let viewModel: CarouselViewModel
    @Binding var currentItemIndex: Int
    @Binding var hasAppeared: Bool
    
    func body(content: Content) -> some View {
        content.onAppear {
            setupInitialState()
        }
    }
    
    private func setupInitialState() {
        let middleIndex = viewModel.items.count / 2
        withAnimation(.easeInOut(duration: 0.3)) {
            viewModel.currentIndex = middleIndex
            currentItemIndex = middleIndex
            hasAppeared = true
        }
    }
}

// MARK: - Drag Gesture Modifier
private struct CarouselDragGesture: ViewModifier {
    let viewModel: CarouselViewModel
    let geometryWidth: CGFloat
    
    func body(content: Content) -> some View {
        content.gesture(
            DragGesture()
                .onChanged { value in
                    withAnimation(.interactiveSpring(response: 0.2, dampingFraction: 0.8)) {
                        viewModel.handleDragGesture(value: value, geometryWidth: geometryWidth)
                    }
                }
                .onEnded { value in
                    viewModel.handleDragGestureEnd(value: value, geometryWidth: geometryWidth)
                }
        )
    }
}

// MARK: - Preview
extension CarouselView {
    struct PreviewWrapper: View {
        @State private var currentIndex: Int = 0
        
        var body: some View {
            VStack {
                CarouselView(currentItemIndex: $currentIndex)
                    .padding()
            }
        }
    }
}

#Preview {
    CarouselView.PreviewWrapper()
}
