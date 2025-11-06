//
//  CarouselItemView.swift
//  Atlys
//
//  Created by Alok Ranjan on 04/11/25.
//

import SwiftUI

struct CarouselItemView: View {
    // MARK: - Properties
    let item: CarouselItem
    let itemWidth: CGFloat
    let itemHeight: CGFloat
    let geometry: GeometryProxy
    let viewModel: CarouselViewModel
    
    // MARK: - Body
    var body: some View {
        GeometryReader { cardGeometry in
            Image(item.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: itemWidth, height: itemHeight)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .scaleEffect(viewModel.calculateScale(for: geometry, in: geometry))
                .animation(.interactiveSpring(), value: viewModel.currentIndex)
        }
        .frame(width: itemWidth, height: itemHeight)
    }
    
    // MARK: - Empty as we moved the image view logic to body
}

// MARK: - Preview
#Preview {
    GeometryReader { geometry in
        CarouselItemView(
            item: CarouselViewModel.defaultItems[0],
            itemWidth: 300,
            itemHeight: 250,
            geometry: geometry,
            viewModel: CarouselViewModel()
        )
    }
}
