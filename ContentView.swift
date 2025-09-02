//
//  ContentView.swift
//  interfa
//
//  Created by 戴浩源 on 2025/5/22.
//

import SwiftUI
import RealityKit
import RealityKitContent

// HeartShape已在AppIcon.swift中定义，不需要重复定义

struct ContentView: View {
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 1.1
    @State private var rotation: Double = 0
    @State private var showLogo: Bool = true
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 1.0
    
    var body: some View {
        ZStack {
            // Background image with animation
            Image("Background")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .edgesIgnoringSafeArea(.all)
                .opacity(opacity)
                .scaleEffect(scale)
                .rotationEffect(.degrees(rotation), anchor: .center)
                .onAppear {
                    withAnimation(.easeInOut(duration: 3.0)) {
                        opacity = 1.0
                        scale = 1.0
                    }
                    
                    withAnimation(.easeInOut(duration: 120).repeatForever(autoreverses: true)) {
                        rotation = 1.5
                    }
                    
                    // 启动动画完成后隐藏Logo
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation(.easeOut(duration: 0.8)) {
                            logoScale = 1.3
                            logoOpacity = 0
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.3) {
                        showLogo = false
                    }
                }
            
            // 启动动画Logo
            if showLogo {
                ZStack {
                    // 光晕效果
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.2), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300, height: 300)
                        .blur(radius: 15)
                    
                    // 心形
                    HeartShape()
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 120, height: 110)
                        .shadow(color: .white, radius: 5)
                    
                    // 文字
                    Text("灵境蜃阁")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                        .offset(y: 80)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
            }
            
            // Main content with glass effect for better text visibility
            VStack {
                Spacer()
                
                VStack(spacing: 24) {
                    Model3D(named: "Scene", bundle: realityKitContentBundle)
                        .padding(.bottom, 30)
                    
                    Text("灵境蜃阁")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                    
                    Text("探索宇宙与心灵的奇妙之旅")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        .padding(.bottom, 20)
                    
                    ToggleImmersiveSpaceButton()
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .tint(.white.opacity(0.3))
                        .glassBackgroundEffect()
                }
                .padding(40)
                .background(.ultraThinMaterial.opacity(0.5))
                .cornerRadius(30)
                .glassBackgroundEffect()
                .opacity(showLogo ? 0 : 1)  // 启动动画期间隐藏内容
                .animation(.easeInOut(duration: 0.5), value: showLogo)
                
                Spacer()
            }
            .padding()
        }
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
        .environment(AppModel())
}
