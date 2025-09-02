//
//  MeditationView.swift
//  
//
//  Created for 心灵之境
//

import SwiftUI
import RealityKit
import AVFoundation

struct MeditationView: View {
    // 冥想环境数据
    @State private var environments: [MeditationEnvironment] = [
        MeditationEnvironment(
            id: "forest",
            name: "宁静森林",
            description: "在翠绿的森林中，聆听鸟鸣与溪流，感受大自然的疗愈力量",
            imageName: "Background", // 使用现有背景图作为示例
            soundName: "forest_ambience",
            duration: 10 * 60, // 10分钟
            category: .nature,
            benefits: ["缓解焦虑", "改善睡眠", "提升注意力"],
            emotionTargets: ["压力", "焦虑"]
        ),
        MeditationEnvironment(
            id: "cosmos",
            name: "星海穹顶",
            description: "漫游浩瀚宇宙，欣赏壮观星河，感受自我与宇宙的连接",
            imageName: "Background", // 使用现有背景图作为示例
            soundName: "space_ambience",
            duration: 15 * 60, // 15分钟
            category: .cosmos,
            benefits: ["内心平静", "减轻忧郁", "扩展思维"],
            emotionTargets: ["孤独", "迷茫"]
        ),
        MeditationEnvironment(
            id: "ocean",
            name: "深海静谧",
            description: "潜入深海世界，感受水波流动，体验漂浮的安宁与自由",
            imageName: "Background", // 使用现有背景图作为示例
            soundName: "ocean_ambience",
            duration: 12 * 60, // 12分钟
            category: .water,
            benefits: ["减轻压力", "舒缓情绪", "心流体验"],
            emotionTargets: ["紧张", "烦躁"]
        )
    ]
    
    // 界面状态
    @State private var selectedEnvironment: MeditationEnvironment?
    @State private var isMeditating: Bool = false
    @State private var remainingTime: Int = 0
    @State private var breathPhase: BreathPhase = .inhale
    @State private var audioPlayer: AVAudioPlayer?
    @State private var showSessionCompleted: Bool = false
    @State private var guideIndex: Int = 0
    
    // 冥想指导文本
    private let guidanceTexts = [
        "闭上眼睛，感受周围的环境...",
        "注意你的呼吸，随着呼吸缓慢起伏...",
        "让思绪像云一样飘过，不要刻意抓住它们...",
        "感受你的身体与环境融为一体...",
        "专注于当下这一刻，只存在于此时此刻..."
    ]
    
    // 定时器
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let breathTimer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()
    let guidanceTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 背景
            if isMeditating, let environment = selectedEnvironment {
                // 冥想中显示环境
                Image(environment.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .edgesIgnoringSafeArea(.all)
                    .overlay(Color.black.opacity(0.2))
            } else {
                // 浏览环境列表时的背景
                Image("Background")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .edgesIgnoringSafeArea(.all)
                    .blur(radius: 5)
                    .overlay(Color.black.opacity(0.4))
            }
            
            // 主要内容
            if isMeditating {
                meditationSessionView
            } else {
                environmentBrowser
            }
            
            // 会话完成弹窗
            if showSessionCompleted {
                SessionCompletedView {
                    // 返回环境选择
                    withAnimation {
                        showSessionCompleted = false
                        isMeditating = false
                    }
                }
            }
        }
        .onAppear {
            // 可以在这里加载数据或执行初始化
        }
        .onDisappear {
            // 停止音频播放
            audioPlayer?.stop()
        }
        .onReceive(timer) { _ in
            if isMeditating {
                updateMeditationSession()
            }
        }
        .onReceive(breathTimer) { _ in
            // 更新呼吸阶段
            withAnimation(.easeInOut(duration: 2)) {
                breathPhase = breathPhase == .inhale ? .exhale : .inhale
            }
        }
        .onReceive(guidanceTimer) { _ in
            // 更新指导文本
            withAnimation {
                guideIndex = (guideIndex + 1) % guidanceTexts.count
            }
        }
    }
    
    // MARK: - 子视图
    
    // 环境浏览器
    private var environmentBrowser: some View {
        VStack(spacing: 0) {
            // 顶部导航栏
            HStack {
                Button(action: {
                    // 返回主界面
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("冥想疗愈")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {
                    // 信息按钮
                }) {
                    Image(systemName: "info.circle")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 40)
            .padding(.top, 30)
            
            // 分类标签
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(MeditationCategory.allCases, id: \.self) { category in
                        CategoryTag(category: category)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
            }
            
            // 环境列表
            ScrollView {
                VStack(spacing: 30) {
                    Text("推荐环境")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 40)
                    
                    // 环境卡片
                    LazyVStack(spacing: 30) {
                        ForEach(environments) { environment in
                            EnvironmentCard(
                                environment: environment,
                                action: {
                                    // 选择此环境并开始冥想
                                    selectedEnvironment = environment
                                    startMeditation()
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 40)
            }
        }
    }
    
    // 冥想会话视图
    private var meditationSessionView: some View {
        VStack {
            // 顶部状态栏
            HStack {
                // 返回按钮
                Button(action: {
                    // 确认结束会话
                    stopMeditation()
                }) {
                    HStack {
                        Image(systemName: "xmark")
                            .font(.headline)
                        
                        Text("结束")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(20)
                    .glassBackgroundEffect()
                }
                
                Spacer()
                
                // 剩余时间
                Text(formatTime(seconds: remainingTime))
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(20)
                    .glassBackgroundEffect()
            }
            .padding(.horizontal, 40)
            .padding(.top, 30)
            
            Spacer()
            
            // 呼吸指引
            VStack(spacing: 40) {
                // 冥想指导文本
                Text(guidanceTexts[guideIndex])
                    .font(.system(size: 28, weight: .light))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                    .transition(.opacity)
                    .id("guidance-\(guideIndex)")
                
                // 呼吸动画
                BreathingAnimation(phase: breathPhase)
                    .frame(width: 200, height: 200)
                
                // 呼吸提示文本
                Text(breathPhase == .inhale ? "吸气..." : "呼气...")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white)
                    .transition(.opacity)
                    .id("breath-\(breathPhase)")
            }
            
            Spacer()
            
            // 底部控制栏
            HStack(spacing: 40) {
                // 环境声音控制
                Button(action: {
                    // 切换声音
                }) {
                    VStack(spacing: 10) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                        
                        Text("环境声")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .frame(width: 80, height: 80)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .glassBackgroundEffect()
                }
                
                // 呼吸模式控制
                Button(action: {
                    // 切换呼吸模式
                }) {
                    VStack(spacing: 10) {
                        Image(systemName: "lungs.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                        
                        Text("呼吸模式")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .frame(width: 80, height: 80)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .glassBackgroundEffect()
                }
                
                // 引导语控制
                Button(action: {
                    // 切换引导语
                }) {
                    VStack(spacing: 10) {
                        Image(systemName: "text.bubble.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                        
                        Text("引导语")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .frame(width: 80, height: 80)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .glassBackgroundEffect()
                }
            }
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - 辅助方法
    
    private func startMeditation() {
        guard let environment = selectedEnvironment else { return }
        
        // 设置冥想时间
        remainingTime = environment.duration
        
        // 播放环境音效
        // playAudio(named: environment.soundName)
        
        // 开始冥想会话
        withAnimation {
            isMeditating = true
        }
    }
    
    private func stopMeditation() {
        // 停止音频
        audioPlayer?.stop()
        
        // 结束会话
        withAnimation {
            if remainingTime < selectedEnvironment?.duration ?? 0 {
                // 显示会话结束界面
                showSessionCompleted = true
            } else {
                // 直接返回环境选择
                isMeditating = false
            }
        }
    }
    
    private func updateMeditationSession() {
        // 更新剩余时间
        if remainingTime > 0 {
            remainingTime -= 1
        } else {
            // 冥想结束
            withAnimation {
                showSessionCompleted = true
            }
        }
    }
    
    private func playAudio(named filename: String) {
        guard let path = Bundle.main.path(forResource: filename, ofType: "mp3") else {
            print("无法找到音频文件")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1 // 循环播放
            audioPlayer?.setVolume(0.5, fadeDuration: 0.5)
            audioPlayer?.play()
        } catch {
            print("无法播放音频: \(error.localizedDescription)")
        }
    }
    
    private func formatTime(seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - 辅助视图和模型

struct MeditationEnvironment: Identifiable {
    let id: String
    let name: String
    let description: String
    let imageName: String
    let soundName: String
    let duration: Int // 单位：秒
    let category: MeditationCategory
    let benefits: [String]
    let emotionTargets: [String]
}

enum MeditationCategory: String, CaseIterable {
    case all = "全部"
    case recommended = "推荐"
    case nature = "自然"
    case water = "水景"
    case cosmos = "宇宙"
    case abstract = "抽象"
    
    var icon: String {
        switch self {
        case .all:
            return "square.grid.2x2"
        case .recommended:
            return "star"
        case .nature:
            return "leaf"
        case .water:
            return "drop"
        case .cosmos:
            return "sparkles"
        case .abstract:
            return "waveform"
        }
    }
}

enum BreathPhase {
    case inhale
    case exhale
}

struct CategoryTag: View {
    let category: MeditationCategory
    @State private var isSelected: Bool = false
    
    var body: some View {
        Button(action: {
            isSelected.toggle()
        }) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.subheadline)
                
                Text(category.rawValue)
                    .font(.subheadline)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue.opacity(0.6) : Color.white.opacity(0.1))
            .cornerRadius(20)
            .foregroundColor(.white)
            .overlay(
                Group {
                    if isSelected {
                        Rectangle()
                            .fill(Color.clear)
                            .glassBackgroundEffect()
                    }
                }
            )
        }
    }
}

struct EnvironmentCard: View {
    let environment: MeditationEnvironment
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                // 环境图像
                Image(environment.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 180)
                    .cornerRadius(16)
                    .overlay(
                        VStack {
                            Spacer()
                            
                            HStack {
                                // 环境名称
                                Text(environment.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                                
                                Spacer()
                                
                                // 时长
                                Text("\(environment.duration / 60)分钟")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.black.opacity(0.3))
                                    .cornerRadius(8)
                            }
                            .padding()
                        }
                    )
                
                // 环境描述
                Text(environment.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                
                // 标签
                HStack {
                    // 类别标签
                    Text(environment.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(categoryColor(for: environment.category))
                        .cornerRadius(4)
                    
                    Spacer()
                    
                    // 效果标签
                    ForEach(environment.benefits.prefix(2), id: \.self) { benefit in
                        Text(benefit)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.purple.opacity(0.3))
                            .cornerRadius(4)
                    }
                }
                
                // 开始按钮
                HStack {
                    Spacer()
                    
                    Text("开始冥想")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Image(systemName: "arrow.right")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .padding(.top, 10)
            }
            .padding(20)
            .background(.ultraThinMaterial.opacity(0.4))
            .cornerRadius(20)
            .glassBackgroundEffect()
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func categoryColor(for category: MeditationCategory) -> Color {
        switch category {
        case .nature:
            return .green.opacity(0.5)
        case .water:
            return .blue.opacity(0.5)
        case .cosmos:
            return .purple.opacity(0.5)
        case .abstract:
            return .orange.opacity(0.5)
        default:
            return .gray.opacity(0.5)
        }
    }
}

struct BreathingAnimation: View {
    let phase: BreathPhase
    
    var body: some View {
        ZStack {
            // 外圈
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                .frame(width: 180, height: 180)
            
            // 呼吸动画圆圈
            Circle()
                .fill(LinearGradient(
                    colors: [.blue.opacity(0.5), .purple.opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: phase == .inhale ? 120 : 180, height: phase == .inhale ? 120 : 180)
                .animation(.easeInOut(duration: 4), value: phase)
        }
    }
}

struct SessionCompletedView: View {
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            // 背景遮罩
            Color.black.opacity(0.7)
                .edgesIgnoringSafeArea(.all)
            
            // 内容
            VStack(spacing: 30) {
                // 成就图标
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [.purple.opacity(0.7), .blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text("冥想完成")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("恭喜你完成了今天的冥想！\n这将帮助你缓解压力，提升专注力")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                // 成就统计
                HStack(spacing: 30) {
                    StatItem(value: "15", label: "分钟", icon: "clock")
                    StatItem(value: "3", label: "连续天数", icon: "flame.fill")
                    StatItem(value: "平静", label: "情绪变化", icon: "heart.fill")
                }
                
                Button("返回主界面") {
                    onDismiss()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 15)
                .background(Color.blue.opacity(0.5))
                .cornerRadius(30)
                .glassBackgroundEffect()
            }
            .padding(40)
            .background(.ultraThinMaterial.opacity(0.5))
            .cornerRadius(30)
            .glassBackgroundEffect()
            .padding(40)
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white.opacity(0.8))
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(width: 100)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
        .glassBackgroundEffect()
    }
}

// MARK: - 预览
struct MeditationView_Previews: PreviewProvider {
    static var previews: some View {
        MeditationView()
    }
} 
