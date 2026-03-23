//
//  ContentView.swift
//  HumanBodyAnalysis
//
//  Created by Quanpeng Yang on 3/22/26.
//

import SwiftUI
import Vision

struct ContentView: View {
    @State private var observations: [FaceObservation] = []
    let imageName = "friends" // Ensure this is in your Assets

    var body: some View {
        VStack {
            Button("Detect Faces") {
                Task {
                    await detectFaces()
                }
            }
            .buttonStyle(.borderedProminent)

            Canvas { context, size in
                guard let uiImage = UIImage(named: imageName) else { return }
                
                // 1. Calculate the aspect ratio fit for the image
                let imageSize = uiImage.size
                let width = size.width
                let height = imageSize.height * (width / imageSize.width)
                let imageFrame = CGRect(origin: .zero, size: CGSize(width: width, height: height))
                
                // 2. Draw the image
                context.draw(Image(uiImage: uiImage), in: imageFrame)
                
                // 3. Draw bounding boxes
                for observation in observations {
                    // Access .cgRect to convert NormalizedRect to CGRect
                    let normalizedRect = observation.boundingBox.cgRect
                    
                    let boxFrame = VNImageRectForNormalizedRect(
                        normalizedRect,
                        Int(imageFrame.width),
                        Int(imageFrame.height)
                    )
                    
                    // Vision is bottom-up (0,0 at bottom-left)
                    // Canvas is top-down (0,0 at top-left)
                    let flippedBox = CGRect(
                        x: boxFrame.origin.x,
                        y: imageFrame.height - boxFrame.origin.y - boxFrame.height,
                        width: boxFrame.width,
                        height: boxFrame.height
                    )
                    
                    context.stroke(
                        Path(flippedBox),
                        with: .color(.green),
                        lineWidth: 3
                    )
                }
            }
            .frame(maxWidth: .infinity) // Give the canvas space
            
            Spacer()
        }
        .padding()
    }

    func detectFaces() async {
        // 1. Load the image from Assets using your specific naming
        guard let uiImage = UIImage(named: "friends"),
              let cgImage = uiImage.cgImage else {
            // You can update a @State variable here to show an error in the UI
            print("friends image not found in Assets.")
            return
        }
        
        do {
            let request = DetectFaceRectanglesRequest()
            
            // 2. Perform the request on the cgImage
            // Using .up as the default orientation
            let results = try await request.perform(on: cgImage, orientation: .up)
            
            self.observations = results
        } catch {
            print("Error performing the face detection: \(error)")
        }
    }
}
