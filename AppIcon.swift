//
//  AppIcon.swift
//  interfa
//
//  Created for 心灵之境 app
//

import SwiftUI

struct AppIconView: View {
    @State private var angle: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.9
    
    var body: some View {
        ZStack {
            // 背景层 - 宇宙背景
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.04, green: 0.04, blue: 0.38), 
                             Color(red: 0.03, green: 0.03, blue: 0.54), 
                             Color(red: 0.02, green: 0.02, blue: 0.71)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .mask(Circle())
                
                // 星星效果
                ForEach(0..<20) { i in
                    Circle()
                        .fill(.white.opacity(Double.random(in: 0.3...0.7)))
                        .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                        .position(x: CGFloat.random(in: 50...450), y: CGFloat.random(in: 50...450))
                        .blur(radius: 0.5)
                }
            }
            .frame(width: 500, height: 500)
            
            // 中间层 - 紫色光环
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.purple.opacity(0.7), Color.blue.opacity(0.3)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 20)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                        opacity = 0.7
                    }
                }
            
            // 前景层 - 心形图案
            HeartShape()
                .fill(Color.white.opacity(0.9))
                .frame(width: 280, height: 240)
                .offset(y: -30)
                .rotationEffect(.degrees(angle))
                .scaleEffect(scale)
                .onAppear {
                    withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                        angle = 5
                        scale = 1.05
                    }
                }
                .shadow(color: .white.opacity(0.5), radius: 5)
        }
        .frame(width: 512, height: 512)
        .background(Color.black)
    }
}

// 自定义心形 - 修改为公共结构，使其他文件可以使用
public struct HeartShape: Shape {
    public init() {} // 添加公共初始化方法
    
    public func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // 绘制心形
        path.move(to: CGPoint(x: width * 0.5, y: height * 0.25))
        path.addCurve(
            to: CGPoint(x: width * 0.1, y: height * 0.35),
            control1: CGPoint(x: width * 0.35, y: height * 0.15),
            control2: CGPoint(x: width * 0.1, y: height * 0.2)
        )
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height * 0.9),
            control1: CGPoint(x: width * 0.1, y: height * 0.6),
            control2: CGPoint(x: width * 0.4, y: height * 0.8)
        )
        path.addCurve(
            to: CGPoint(x: width * 0.9, y: height * 0.35),
            control1: CGPoint(x: width * 0.6, y: height * 0.8),
            control2: CGPoint(x: width * 0.9, y: height * 0.6)
        )
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height * 0.25),
            control1: CGPoint(x: width * 0.9, y: height * 0.2),
            control2: CGPoint(x: width * 0.65, y: height * 0.15)
        )
        
        return path
    }
}

// 预览
struct AppIconView_Previews: PreviewProvider {
    static var previews: some View {
        AppIconView()
            .previewLayout(.sizeThatFits)
    }
} 