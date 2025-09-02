//
//  HomeView.swift
//  心灵之境
//
//  Created for 心灵之境
//

import SwiftUI
import RealityKit

struct HomeView: View {
    @State private var selectedSection: String? = nil
    @State private var showGreeting = true
    @State private var greetingMessage = "欢迎回来，林智瀚。今天感觉如何？"
    @State private var companionBubbleOpacity = 0.0
    @State private var sectionOpacity = 0.0
    @State private var emotionValue: Double = 0.65  // 示例情绪值 (0-1)
    
    // 示例情绪数据
    let moodHistory: [Double] = [0.7, 0.65, 0.5, 0.3, 0.45, 0.6, 0.75, 0.85, 0.8, 0.65, 0.7, 0.8]
    
    var body: some View {
        ZStack {
            // 背景层
            Image("Background")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // 顶部区域：状态、日期和时间
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("心灵状态: \(emotionStateText)")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("2025年5月25日 · 星期六")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    // 今日情绪曲线预览
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial.opacity(0.4))
                            .frame(width: 120, height: 50)
                        
                        HStack(alignment: .bottom, spacing: 2) {
                            ForEach(moodHistory.suffix(12), id: \.self) { value in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(
                                        LinearGradient(
                                            colors: [emotionColor(for: value).opacity(0.7), 
                                                    emotionColor(for: value)],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                    )
                                    .frame(width: 6, height: CGFloat(value * 40))
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                    .glassBackgroundEffect()
                }
                .padding(.horizontal, 40)
                .padding(.top, 30)
                
                Spacer()
                
                // 虚拟伙伴「灵犀」
                ZStack {
                    if showGreeting {
                        // 对话气泡
                        VStack(alignment: .leading, spacing: 10) {
                            Text(greetingMessage)
                                .font(.title3)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.leading)
                                .padding()
                                .background(.ultraThinMaterial.opacity(0.7))
                                .cornerRadius(20)
                                .glassBackgroundEffect()
                            
                            // 交互选项
                            HStack(spacing: 15) {
                                Button("感觉很好") {
                                    respondToMood(positive: true)
                                }
                                .buttonStyle(MoodButtonStyle(isPositive: true))
                                
                                Button("有点压力") {
                                    respondToMood(positive: false)
                                }
                                .buttonStyle(MoodButtonStyle(isPositive: false))
                            }
                        }
                        .padding(.horizontal, 40)
                        .offset(y: -80)
                        .opacity(companionBubbleOpacity)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.0).delay(0.5)) {
                                companionBubbleOpacity = 1.0
                            }
                        }
                    }
                    
                    // 灵犀形象 - 光球
                    ZStack {
                        // 外部光晕
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white.opacity(0.3), .clear],
                                    center: .center,
                                    startRadius: 20,
                                    endRadius: 150
                                )
                            )
                            .frame(width: 300, height: 300)
                        
                        // 内部核心
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white, .blue.opacity(0.8), .purple.opacity(0.5)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 50
                                )
                            )
                            .frame(width: 100, height: 100)
                            .blur(radius: 5)
                        
                        // 脉动效果
                        ForEach(0..<3) { i in
                            Circle()
                                .stroke(.white.opacity(0.5 - Double(i) * 0.15), lineWidth: 2)
                                .frame(width: 100 + CGFloat(i) * 40, 
                                       height: 100 + CGFloat(i) * 40)
                                .scaleEffect(animationValues[i])
                                .animation(
                                    Animation.easeInOut(duration: 3)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(i) * 0.5),
                                    value: animationValues[i]
                                )
                                .onAppear {
                                    animationValues[i] = 1.2
                                }
                        }
                        
                        // 粒子效果
                        ForEach(0..<20) { i in
                            Circle()
                                .fill(.white.opacity(0.6))
                                .frame(width: 4, height: 4)
                                .offset(
                                    x: CGFloat.random(in: -60...60),
                                    y: CGFloat.random(in: -60...60)
                                )
                                .blur(radius: 1)
                        }
                    }
                }
                
                Spacer()
                
                // 功能区入口
                HStack(spacing: 25) {
                    FeatureCard(
                        title: "心灵镜像",
                        subtitle: "情绪可视化",
                        iconName: "waveform.path.ecg.rectangle",
                        color: .blue
                    )
                    
                    FeatureCard(
                        title: "冥想疗愈",
                        subtitle: "今日推荐：宁静森林",
                        iconName: "leaf.fill",
                        color: .green
                    )
                    
                    FeatureCard(
                        title: "创作空间",
                        subtitle: "AR绘画解压",
                        iconName: "pencil.and.paintbrush.fill",
                        color: .orange
                    )
                    
                    FeatureCard(
                        title: "星空社区",
                        subtitle: "4人在线",
                        iconName: "person.3.fill",
                        color: .purple
                    )
                }
                .opacity(sectionOpacity)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.0).delay(1.0)) {
                        sectionOpacity = 1.0
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
    
    // MARK: - 辅助属性和方法
    
    @State private var animationValues: [CGFloat] = [1.0, 1.0, 1.0]
    
    private var emotionStateText: String {
        if emotionValue >= 0.8 {
            return "愉悦"
        } else if emotionValue >= 0.6 {
            return "平静"
        } else if emotionValue >= 0.4 {
            return "中性"
        } else if emotionValue >= 0.2 {
            return "轻度压力"
        } else {
            return "焦虑"
        }
    }
    
    private func emotionColor(for value: Double) -> Color {
        if value >= 0.8 {
            return .green
        } else if value >= 0.6 {
            return .blue
        } else if value >= 0.4 {
            return .yellow
        } else if value >= 0.2 {
            return .orange
        } else {
            return .red
        }
    }
    
    private func respondToMood(positive: Bool) {
        withAnimation {
            if positive {
                greetingMessage = "很高兴听到这个消息！要不要尝试今天的星空冥想，让好心情持续一整天？"
                emotionValue = 0.85
            } else {
                greetingMessage = "看起来你需要放松一下。我推荐进行一次15分钟的心灵镜像，可以帮你缓解压力。"
                emotionValue = 0.45
            }
        }
    }
}

// MARK: - 辅助视图

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let iconName: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding()
        .frame(width: 180, height: 120)
        .background(.ultraThinMaterial.opacity(0.5))
        .cornerRadius(20)
        .glassBackgroundEffect()
    }
}

struct MoodButtonStyle: ButtonStyle {
    let isPositive: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(
                isPositive ? Color.green.opacity(0.3) : Color.orange.opacity(0.3)
            )
            .cornerRadius(20)
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
            .glassBackgroundEffect()
    }
}

// MARK: - 预览
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
} 
