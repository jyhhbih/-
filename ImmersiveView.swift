//
//  ImmersiveView.swift
//  interfa
//
//  Created by 戴浩源 on 2025/5/22.
//

import SwiftUI
import RealityKit
import RealityKitContent

struct ImmersiveView: View {
    @State private var isLoaded = false
    @State private var spaceEntity: Entity?

    var body: some View {
        ZStack {
            RealityView { content in
                // Add the initial RealityKit content
                if let immersiveContentEntity = try? await Entity(named: "Immersive", in: realityKitContentBundle) {
                    content.add(immersiveContentEntity)
                    
                    // Create space skybox using our image
                    let skyboxEntity = createSkyboxEntity()
                    content.add(skyboxEntity)
                    spaceEntity = skyboxEntity
                    
                    // Add some animated stars
                    addStars(to: content)
                    
                    isLoaded = true
                }
            }
            
            // Overlay text in immersive space
            if isLoaded {
                VStack {
                    Spacer()
                    
                    Text("宇宙心灵之旅")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                        .padding()
                        .glassBackgroundEffect()
                        .cornerRadius(20)
                    
                    Spacer()
                }
                .transition(.opacity)
                .animation(.easeInOut(duration: 1.0), value: isLoaded)
            }
        }
    }
    
    private func createSkyboxEntity() -> Entity {
        // Create a large sphere that surrounds the scene
        let skyboxMesh = MeshResource.generateSphere(radius: 100)
        
        // Create material with our background texture
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: .white)
        
        if let texture = try? TextureResource.load(named: "Background") {
            material.baseColor = PhysicallyBasedMaterial.BaseColor(texture: MaterialParameters.Texture(texture))
        }
        
        material.roughness = 1.0
        
        // Create and return the skybox entity
        let skyboxEntity = ModelEntity(mesh: skyboxMesh, materials: [material])
        // Invert the normals so we see the texture from inside the sphere
        skyboxEntity.scale = .init(x: -1, y: 1, z: 1)
        
        return skyboxEntity
    }
    
    private func addStars(to content: RealityViewContent) {
        // Add some animated star particles
        let starsEntity = Entity()
        
        // Create 100 small star points
        for _ in 0..<100 {
            let starEntity = ModelEntity()
            let starSize = Float.random(in: 0.01...0.05)
            starEntity.model = ModelComponent(
                mesh: .generateSphere(radius: starSize),
                materials: [SimpleMaterial(color: .white, isMetallic: true)]
            )
            
            // Random position in a sphere
            let distance = Float.random(in: 10...50)
            let theta = Float.random(in: 0...(2 * .pi))
            let phi = Float.random(in: 0...(2 * .pi))
            let x = distance * sin(phi) * cos(theta)
            let y = distance * sin(phi) * sin(theta)
            let z = distance * cos(phi)
            starEntity.position = [x, y, z]
            
            // Add subtle pulsing animation
            let startScale = SIMD3<Float>(1, 1, 1)
            let endScale = SIMD3<Float>(
                Float.random(in: 0.5...1.5),
                Float.random(in: 0.5...1.5),
                Float.random(in: 0.5...1.5)
            )
            
            let duration = Float.random(in: 1.0...3.0)
            
            // Create simple scale animation
            starEntity.transform.scale = startScale
            
            // Use a repeating animation with less advanced API
            var transform = starEntity.transform
            transform.scale = endScale
            
            starEntity.move(
                to: transform,
                relativeTo: starEntity.parent,
                duration: TimeInterval(duration),
                timingFunction: .easeInOut
            )
            
            starsEntity.addChild(starEntity)
        }
        
        content.add(starsEntity)
    }
}

#Preview(immersionStyle: .mixed) {
    ImmersiveView()
        .environment(AppModel())
}
