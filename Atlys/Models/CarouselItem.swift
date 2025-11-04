//
//  CarouselItem.swift
//  Atlys
//
//  Created by Alok Ranjan on 04/11/25.
//

import Foundation

struct CarouselItem: Identifiable {
    let id = UUID()
    let imageURL: URL
    
    init(urlString: String) {
        self.imageURL = URL(string: urlString) ?? URL(string: "https://picsum.photos/800/600")!
    }
}
