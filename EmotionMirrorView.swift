//
//  EmotionMirrorView.swift
//  心灵之境
//
//  Created for 心灵之境
//

import SwiftUI
import RealityKit

struct EmotionMirrorView: View {
    // 示例数据
    @State private var currentEmotion: String = "轻度焦虑"
    @State private var emotionIntensity: Double = 0.35
    @State private var heartRate: Int = 82
    @State private var breathRate: Int = 18
    @State private var sessionTime: Int = 0
    @State private var sessionActive: Bool = true
    @State private var showInstructions: Bool = true
    
    // 粒子系统参数
    @State private var particleColor: Color = .orange
    @State private var particleSpeed: Double = 0.8
    @State private var particleDensity: Double = 0.7
    @State private var particleSize: Double = 0.6
    
    // 定时器
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 背景
            Color.black.edgesIgnoringSafeArea(.all)
            
            // 粒子系统可视化
            ParticleSystemView(
                color: particleColor,
                speed: particleSpeed,
                density: particleDensity,
                size: particleSize
            )
            
            // 信息面板
            VStack {
                // 顶部状态栏
                HStack {
                    Button(action: {
                        // 返回主界面
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    // 会话计时
                    Text(formatTime(seconds: sessionTime))
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial.opacity(0.3))
                        .cornerRadius(16)
                        .glassBackgroundEffect()
                    
                    Spacer()
                    
                    // 控制按钮
                    Button(action: {
                        sessionActive.toggle()
                    }) {
                        Image(systemName: sessionActive ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 40)
                .padding(.top, 30)
                
                Spacer()
                
                // 心灵镜像状态面板
                HStack(spacing: 40) {
                    // 左侧：生物数据
                    VStack(spacing: 20) {
                        BiometricCard(
                            title: "心率",
                            value: "\(heartRate)",
                            unit: "BPM",
                            icon: "heart.fill",
                            color: .red,
                            detail: "轻度偏高，建议深呼吸"
                        )
                        
                        BiometricCard(
                            title: "呼吸频率",
                            value: "\(breathRate)",
                            unit: "次/分钟",
                            icon: "lungs.fill",
                            color: .blue,
                            detail: "偏快，请跟随呼吸引导"
                        )
                    }
                    
                    // 右侧：情绪状态
                    VStack(spacing: 20) {
                        EmotionCard(
                            emotion: currentEmotion,
                            intensity: emotionIntensity,
                            color: particleColor
                        )
                        
                        // 呼吸引导
                        BreathingGuideView(isActive: sessionActive)
                    }
                }
                .padding(.bottom, 30)
                
                // 指引面板 (初次使用时显示)
                if showInstructions {
                    InstructionOverlay(onDismiss: {
                        withAnimation {
                            showInstructions = false
                        }
                    })
                }
            }
        }
        .onReceive(timer) { _ in
            if sessionActive {
                updateSession()
            }
        }
    }
    
    // MARK: - 辅助方法
    
    private func updateSession() {
        // 更新会话时间
        sessionTime += 1
        
        // 模拟数据变化 (实际应用中这里会接收真实的生物反馈数据)
        if sessionTime % 10 == 0 {
            // 每10秒随机变化一次情绪数据
            withAnimation(.easeInOut(duration: 2.0)) {
                let oldIntensity = emotionIntensity
                
                // 情绪平静度逐渐提高
                emotionIntensity = min(1.0, emotionIntensity + Double.random(in: 0.03...0.08))
                
                // 心率和呼吸频率逐渐降低
                heartRate = max(65, heartRate - Int.random(in: 0...2))
                breathRate = max(12, breathRate - Int.random(in: 0...1))
                
                // 更新情绪标签
                updateEmotionLabel()
                
                // 更新粒子系统参数
                updateParticleSystem(oldIntensity: oldIntensity, newIntensity: emotionIntensity)
            }
        }
    }
    
    private func updateEmotionLabel() {
        if emotionIntensity > 0.8 {
            currentEmotion = "平静"
            particleColor = .blue
        } else if emotionIntensity > 0.6 {
            currentEmotion = "放松"
            particleColor = .teal
        } else if emotionIntensity > 0.4 {
            currentEmotion = "略微紧张"
            particleColor = .yellow
        } else if emotionIntensity > 0.2 {
            currentEmotion = "轻度焦虑"
            particleColor = .orange
        } else {
            currentEmotion = "焦虑"
            particleColor = .red
        }
    }
    
    private func updateParticleSystem(oldIntensity: Double, newIntensity: Double) {
        // 根据情绪变化更新粒子系统参数
        particleSpeed = max(0.1, 1.0 - newIntensity) // 情绪愈平静，粒子愈缓慢
        particleDensity = max(0.3, min(1.0, 1.0 - newIntensity + 0.3)) // 压力大时粒子更密集
        particleSize = max(0.3, min(1.0, newIntensity * 0.7 + 0.3)) // 情绪平静时粒子更大更圆润
    }
    
    private func formatTime(seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - 辅助视图组件

struct ParticleSystemView: View {
    let color: Color
    let speed: Double
    let density: Double
    let size: Double
    
    // 粒子状态
    @State private var particles: [Particle] = []
    
    // 定时器
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 情绪背景光晕
            RoundedRectangle(cornerRadius: 0)
                .fill(color.opacity(0.1))
                .blur(radius: 150)
            
            // 粒子
            ForEach(particles) { particle in
                Circle()
                    .fill(color.opacity(particle.opacity))
                    .frame(width: CGFloat(particle.size) * CGFloat(size) * 10, 
                           height: CGFloat(particle.size) * CGFloat(size) * 10)
                    .position(particle.position)
                    .blur(radius: CGFloat(particle.size * size * 2))
            }
        }
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            // 初始化粒子
            generateParticles()
        }
        .onChange(of: color) { _, _ in
            // 颜色变化时渐变更新粒子颜色
            withAnimation(.easeInOut(duration: 2.0)) {
                // 粒子颜色在视图层通过color属性控制
            }
        }
        .onChange(of: density) { _, _ in
            // 密度变化时调整粒子数量
            generateParticles()
        }
        .onReceive(timer) { _ in
            // 更新粒子位置
            updateParticles()
        }
    }
    
    // 生成粒子
    private func generateParticles() {
        let count = Int(density * 100) // 粒子数量与密度成正比
        
        // 保留一些现有粒子以实现平滑过渡
        let keepCount = min(particles.count, count / 2)
        let particlesToKeep = particles.prefix(keepCount)
        
        // 创建新粒子
        var newParticles: [Particle] = []
        
        for _ in 0..<(count - keepCount) {
            newParticles.append(createRandomParticle())
        }
        
        // 合并保留的粒子和新粒子
        particles = Array(particlesToKeep) + newParticles
    }
    
    // 创建随机粒子
    private func createRandomParticle() -> Particle {
        let screenWidth: CGFloat = 1000 // 假设的屏幕宽度
        let screenHeight: CGFloat = 1000 // 假设的屏幕高度
        
        let x = CGFloat.random(in: 0...screenWidth)
        let y = CGFloat.random(in: 0...screenHeight)
        let dx = CGFloat.random(in: -1...1) * CGFloat(speed)
        let dy = CGFloat.random(in: -1...1) * CGFloat(speed)
        let size = Double.random(in: 0.5...3.0)
        let opacity = Double.random(in: 0.3...0.8)
        
        return Particle(
            id: UUID(),
            position: CGPoint(x: x, y: y),
            velocity: CGVector(dx: dx, dy: dy),
            size: size,
            opacity: opacity
        )
    }
    
    // 更新粒子位置
    private func updateParticles() {
        let screenWidth: CGFloat = 1000
        let screenHeight: CGFloat = 1000
        
        // 更新每个粒子的位置
        particles = particles.map { particle in
            var newParticle = particle
            
            // 应用速度因子
            let actualDx = particle.velocity.dx * CGFloat(speed)
            let actualDy = particle.velocity.dy * CGFloat(speed)
            
            // 更新位置
            newParticle.position.x += actualDx
            newParticle.position.y += actualDy
            
            // 检查边界并反弹
            if newParticle.position.x < 0 {
                newParticle.position.x = 0
                newParticle.velocity.dx = -newParticle.velocity.dx
            } else if newParticle.position.x > screenWidth {
                newParticle.position.x = screenWidth
                newParticle.velocity.dx = -newParticle.velocity.dx
            }
            
            if newParticle.position.y < 0 {
                newParticle.position.y = 0
                newParticle.velocity.dy = -newParticle.velocity.dy
            } else if newParticle.position.y > screenHeight {
                newParticle.position.y = screenHeight
                newParticle.velocity.dy = -newParticle.velocity.dy
            }
            
            return newParticle
        }
    }
}

// 粒子模型
struct Particle: Identifiable {
    let id: UUID
    var position: CGPoint
    var velocity: CGVector
    let size: Double
    let opacity: Double
}

// 生物指标卡片
struct BiometricCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    let detail: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.headline)
                
                Text(title)
                    .foregroundColor(.white.opacity(0.8))
                    .font(.subheadline)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .foregroundColor(.white)
                    .font(.system(size: 32, weight: .bold))
                
                Text(unit)
                    .foregroundColor(.white.opacity(0.7))
                    .font(.footnote)
            }
            
            Text(detail)
                .foregroundColor(.white.opacity(0.6))
                .font(.caption)
        }
        .padding()
        .frame(width: 220, height: 130)
        .background(.ultraThinMaterial.opacity(0.4))
        .cornerRadius(20)
        .glassBackgroundEffect()
    }
}

// 情绪状态卡片
struct EmotionCard: View {
    let emotion: String
    let intensity: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.purple)
                    .font(.headline)
                
                Text("当前情绪")
                    .foregroundColor(.white.opacity(0.8))
                    .font(.subheadline)
            }
            
            HStack {
                Text(emotion)
                    .foregroundColor(.white)
                    .font(.system(size: 24, weight: .bold))
                
                Spacer()
            }
            
            // 情绪强度指示器
            VStack(alignment: .leading, spacing: 4) {
                Text("情绪强度")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.caption)
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // 背景
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white.opacity(0.2))
                            .frame(height: 8)
                        
                        // 填充部分
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color)
                            .frame(width: geometry.size.width * CGFloat(intensity), height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding()
        .frame(width: 220, height: 130)
        .background(.ultraThinMaterial.opacity(0.4))
        .cornerRadius(20)
        .glassBackgroundEffect()
    }
}

// 呼吸引导视图
struct BreathingGuideView: View {
    let isActive: Bool
    
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.5
    
    var body: some View {
        VStack(spacing: 10) {
            Text("呼吸引导")
                .foregroundColor(.white.opacity(0.8))
                .font(.subheadline)
            
            ZStack {
                // 外圈
                Circle()
                    .stroke(Color.cyan.opacity(0.6), lineWidth: 1)
                    .frame(width: 80, height: 80)
                
                // 呼吸动画圆圈
                Circle()
                    .fill(Color.cyan.opacity(opacity))
                    .frame(width: 60 * scale, height: 60 * scale)
                    .scaleEffect(scale)
                
                // 提示文字
                Text(scale > 1.3 ? "呼气..." : "吸气...")
                    .foregroundColor(.white)
                    .font(.caption)
            }
            .onAppear {
                if isActive {
                    startBreathingAnimation()
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    startBreathingAnimation()
                }
            }
        }
        .padding()
        .frame(width: 220, height: 130)
        .background(.ultraThinMaterial.opacity(0.4))
        .cornerRadius(20)
        .glassBackgroundEffect()
    }
    
    private func startBreathingAnimation() {
        // 设置呼吸动画
        withAnimation(Animation.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            scale = 1.6
            opacity = 0.3
        }
    }
}

// 指引面板
struct InstructionOverlay: View {
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                Text("心灵镜像使用指南")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 15) {
                    InstructionItem(
                        icon: "1.circle.fill",
                        text: "放松身体，保持自然呼吸"
                    )
                    
                    InstructionItem(
                        icon: "2.circle.fill",
                        text: "注视粒子流动，感受情绪变化"
                    )
                    
                    InstructionItem(
                        icon: "3.circle.fill",
                        text: "跟随呼吸引导，缓慢深呼吸"
                    )
                    
                    InstructionItem(
                        icon: "4.circle.fill",
                        text: "心灵镜像会实时反映你的情绪状态"
                    )
                }
                .padding()
                .background(.ultraThinMaterial.opacity(0.3))
                .cornerRadius(20)
                .glassBackgroundEffect()
                
                Button("开始体验") {
                    onDismiss()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(Color.blue.opacity(0.6))
                .cornerRadius(30)
                .glassBackgroundEffect()
            }
            .padding(40)
        }
    }
}

struct InstructionItem: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.cyan)
                .font(.headline)
            
            Text(text)
                .foregroundColor(.white)
                .font(.body)
        }
    }
}

// MARK: - 预览
struct EmotionMirrorView_Previews: PreviewProvider {
    static var previews: some View {
        EmotionMirrorView()
    }
} 