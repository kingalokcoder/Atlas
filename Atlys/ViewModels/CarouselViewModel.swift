//
//  CarouselViewModel.swift
//  Atlys
//
//  Created by Alok Ranjan on 04/11/25.
//

import Foundation
import SwiftUI

@MainActor
final class CarouselViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published private(set) var items: [CarouselItem]
    @Published var currentIndex: Int = 0 {
        didSet {
            onIndexChange?(currentIndex)
        }
    }
    @Published var offset: CGFloat = 0
    
    // MARK: - Callback
    var onIndexChange: ((Int) -> Void)?
    
    // MARK: - Constants
    let spacing: CGFloat = 0
    let itemHeight: CGFloat = 250
    let itemAspectRatio: CGFloat = 1.1
    let scaleFactorForNonCenteredItems: CGFloat = 0.2
    
    // MARK: - Initialization
    init(items: [CarouselItem] = []) {
        self.items = items.isEmpty ? CarouselViewModel.defaultItems : items
    }
    
    // MARK: - Public Methods
    func handleDragGesture(value: DragGesture.Value, geometryWidth: CGFloat) {
        offset = value.translation.width
    }
    
    func handleDragGestureEnd(value: DragGesture.Value, geometryWidth: CGFloat) {
        let cardWidth = geometryWidth * 0.8
        let predictedEndOffset = value.predictedEndTranslation.width
        let velocityThreshold: CGFloat = 300
        
        // Store the old index for animation calculation
        let oldIndex = currentIndex
        
        if abs(value.velocity.width) > velocityThreshold {
            updateIndexBasedOnVelocity(value.velocity.width)
        } else {
            updateIndexBasedOnOffset(predictedEndOffset, cardWidth: cardWidth)
        }
        
        // Calculate the exact offset needed for smooth transition
        let indexDifference = CGFloat(oldIndex - currentIndex)
        let targetOffset = indexDifference * cardWidth
        
        // Animate to the new position
        withAnimation(.interpolatingSpring(stiffness: 300, damping: 30)) {
            offset = 0
        }
    }
    
    func calculateScale(for geometry: GeometryProxy, in container: GeometryProxy) -> CGFloat {
        let midX = geometry.frame(in: .global).midX
        let containerMidX = container.frame(in: .global).midX
        let distance = abs(midX - containerMidX)
        let maxDistance = container.size.width / 2
        
        return 1.0 - min(distance / maxDistance, 1) * scaleFactorForNonCenteredItems
    }
    
    // MARK: - Private Methods
    private func updateIndexBasedOnVelocity(_ velocity: CGFloat) {
        if velocity > 0 {
            currentIndex = max(currentIndex - 1, 0)
        } else {
            currentIndex = min(currentIndex + 1, items.count - 1)
        }
    }
    
    private func updateIndexBasedOnOffset(_ offset: CGFloat, cardWidth: CGFloat) {
        if abs(offset) > cardWidth / 2 {
            if offset > 0 {
                currentIndex = max(currentIndex - 1, 0)
            } else {
                currentIndex = min(currentIndex + 1, items.count - 1)
            }
        }
    }
    
    // MARK: - Public Layout Methods
    func calculateHorizontalOffset(geometryWidth: CGFloat, itemWidth: CGFloat) -> CGFloat {
        // Calculate the center position
        let centerPosition = (geometryWidth - itemWidth) / 2
        
        // Calculate the offset based on current index
        let indexOffset = CGFloat(currentIndex) * -(itemWidth + spacing)
        
        // Add the drag offset for smooth animation
        return centerPosition + indexOffset + offset
    }
    
    func calculateItemScale(for index: Int, geometryWidth: CGFloat, itemWidth: CGFloat) -> CGFloat {
        let scrollOffset = -CGFloat(currentIndex) * (itemWidth + spacing) + offset
        let itemOffset = CGFloat(index) * (itemWidth + spacing)
        let distance = abs(itemOffset + scrollOffset)
        
        // Calculate scale based on distance from center
        let maxScale: CGFloat = 1.2 // Maximum zoom for centered item
        let minScale: CGFloat = 0.8 // Minimum scale for outer items
        let maxDistance = itemWidth * 1.5
        
        if distance > maxDistance {
            return minScale
        } else {
            let scale = maxScale - (distance / maxDistance) * (maxScale - minScale)
            return scale
        }
    }
}

// MARK: - Default Data
extension CarouselViewModel {
    static var defaultItems: [CarouselItem] = [
        CarouselItem(imageName: "country1"),
        CarouselItem(imageName: "country2"),
        CarouselItem(imageName: "country3"),
        CarouselItem(imageName: "country4"),
        CarouselItem(imageName: "country5")
    ]
}
