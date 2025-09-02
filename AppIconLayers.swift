//
//  AppIconLayers.swift
//  interfa
//
//  Created for 心灵之境 app
//

import SwiftUI

// 从AppIcon.swift导入HeartShape
// struct HeartShape在AppIcon.swift中已定义

// 图标背景层
struct AppIconBackView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.04, green: 0.04, blue: 0.38), 
                                 Color(red: 0.03, green: 0.03, blue: 0.54), 
                                 Color(red: 0.02, green: 0.02, blue: 0.71)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // 星星效果
            ForEach(0..<30) { i in
                Circle()
                    .fill(.white.opacity(Double.random(in: 0.3...0.7)))
                    .frame(width: CGFloat.random(in: 1...4), height: CGFloat.random(in: 1...4))
                    .position(x: CGFloat.random(in: 50...450), y: CGFloat.random(in: 50...450))
                    .blur(radius: 0.5)
            }
            
            // 光晕效果
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.2), .clear],
                        center: UnitPoint(x: 0.5, y: 0.4), 
                        startRadius: 0, 
                        endRadius: 250
                    )
                )
        }
        .frame(width: 512, height: 512)
        .background(Color.black)
    }
}

// 图标中间层
struct AppIconMiddleView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.purple.opacity(0.7), Color.blue.opacity(0.3), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 230
                    )
                )
                .frame(width: 450, height: 450)
                .blur(radius: 20)
        }
        .frame(width: 512, height: 512)
        .background(Color.clear)
    }
}

// 图标前景层
struct AppIconFrontView: View {
    var body: some View {
        ZStack {
            HeartShape()
                .fill(Color.white.opacity(0.9))
                .frame(width: 300, height: 260)
                .offset(y: -30)
                .shadow(color: .white.opacity(0.5), radius: 5)
        }
        .frame(width: 512, height: 512)
        .background(Color.clear)
    }
}

// 预览
struct AppIconLayers_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            AppIconBackView()
                .frame(width: 200, height: 200)
            
            AppIconMiddleView()
                .frame(width: 200, height: 200)
            
            AppIconFrontView()
                .frame(width: 200, height: 200)
            
            // 完整组合预览
            ZStack {
                AppIconBackView()
                AppIconMiddleView()
                AppIconFrontView()
            }
            .frame(width: 200, height: 200)
        }
        .padding()
        .background(Color.black)
        .previewLayout(.sizeThatFits)
    }
} 