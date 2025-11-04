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
            AsyncImage(url: item.imageURL) { phase in
                switch phase {
                case .empty:
                    loadingView
                case .success(let image):
                    successView(image)
                case .failure:
                    failureView
                @unknown default:
                    EmptyView()
                }
            }
        }
        .frame(width: itemWidth, height: itemHeight)
    }
    
    // MARK: - Subviews
    private var loadingView: some View {
        ProgressView()
            .frame(width: itemWidth, height: itemHeight)
    }
    
    private func successView(_ image: Image) -> some View {
        image
            .resizable()
            .scaledToFill()
            .frame(width: itemWidth, height: itemHeight)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scaleEffect(viewModel.calculateScale(for: geometry, in: geometry))
            .animation(.interactiveSpring(), value: viewModel.currentIndex)
    }
    
    private var failureView: some View {
        Image(systemName: "photo")
            .resizable()
            .scaledToFit()
            .frame(width: itemWidth, height: itemHeight)
            .foregroundColor(.gray)
    }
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
