import SwiftUI

struct ContentView: View {
    // Sample data - replace with your actual images
    let carouselItems = [
        CarouselItem(imageName: "malaysia"),
        CarouselItem(imageName: "singapore"),
        CarouselItem(imageName: "thailand")
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Your top content here if needed
            
            CarouselView(items: carouselItems)
            
            // Your bottom content here if needed
            
            Spacer()
        }
    }
}

#Preview {
    ContentView()
}
