//
//  ARDrawingView.swift
//  心灵之境
//
//  Created for 心灵之境
//

import SwiftUI
import RealityKit

struct ARDrawingView: View {
    @State private var selectedTool: DrawingTool = .freeform
    @State private var selectedColor: Color = .blue
    @State private var brushSize: CGFloat = 15
    @State private var strokes: [Stroke] = []
    @State private var currentStroke: Stroke?
    @State private var showTemplateSelector = false
    @State private var selectedTemplate: DrawingTemplate?
    @State private var emotionRating: Double = 0.0
    @State private var showCompletionDialog = false
    @State private var sessionDuration = 0
    
    // 定时器
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 背景
            backgroundView
            
            // 主要内容
            VStack {
                // 顶部工具栏
                topToolbarView
                
                // 绘画区域
                drawingAreaView
                
                // 底部工具栏
                bottomToolbarView
            }
            
            // 模板选择器弹窗
            if showTemplateSelector {
                TemplateSelector(
                    isPresented: $showTemplateSelector,
                    selectedTemplate: $selectedTemplate
                )
            }
            
            // 完成对话框
            if showCompletionDialog {
                CompletionDialog(
                    isPresented: $showCompletionDialog,
                    emotionRating: $emotionRating
                )
            }
        }
        .onReceive(timer) { _ in
            if !showTemplateSelector && !showCompletionDialog {
                sessionDuration += 1
            }
        }
    }
    
    // MARK: - View Components
    
    private var backgroundView: some View {
        Image("Background")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .blur(radius: 15)
            .edgesIgnoringSafeArea(.all)
            .overlay(Color.black.opacity(0.3))
    }
    
    private var topToolbarView: some View {
        HStack {
            // 返回按钮
            Button(action: {
                // 返回主界面
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // 会话时间
            Text(formatTime(seconds: sessionDuration))
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial.opacity(0.3))
                .cornerRadius(16)
            
            Spacer()
            
            // 完成按钮
            Button(action: {
                showCompletionDialog = true
            }) {
                Text("完成")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.4))
                    .cornerRadius(20)
                    .glassBackgroundEffect()
            }
        }
        .padding(.horizontal, 40)
        .padding(.top, 30)
    }
    
    private var drawingAreaView: some View {
        ZStack {
            // 选择的模板背景
            if let template = selectedTemplate {
                Image(template.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .opacity(0.3)
            }
            
            // 已绘制的笔划
            ForEach(strokes) { stroke in
                DrawingStroke(stroke: stroke)
            }
            
            // 当前正在绘制的笔划
            if let currentStroke = currentStroke {
                DrawingStroke(stroke: currentStroke)
            }
            
            // 绘画手势区域
            GeometryReader { geometry in
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                handleDragChange(value, in: geometry.size)
                            }
                            .onEnded { value in
                                handleDragEnd(value, in: geometry.size)
                            }
                    )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
        .padding(.horizontal, 40)
        .padding(.vertical, 10)
    }
    
    private var bottomToolbarView: some View {
        HStack(spacing: 30) {
            // 绘画工具选择器
            HStack(spacing: 20) {
                ForEach(DrawingTool.allCases, id: \.self) { tool in
                    Button(action: {
                        selectedTool = tool
                    }) {
                        Image(systemName: tool.iconName)
                            .font(.title2)
                            .foregroundColor(selectedTool == tool ? .white : .white.opacity(0.6))
                            .padding(12)
                            .background(selectedTool == tool ? Color.blue.opacity(0.5) : Color.clear)
                            .cornerRadius(12)
                            .overlay(
                                Group {
                                    if selectedTool == tool {
                                        Rectangle()
                                            .fill(Color.clear)
                                            .glassBackgroundEffect()
                                    }
                                }
                            )
                    }
                }
            }
            
            // 分隔线
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 1, height: 30)
            
            // 颜色选择器
            HStack(spacing: 15) {
                ForEach(DrawingColor.allCases, id: \.self) { drawingColor in
                    ColorButton(
                        color: drawingColor.color,
                        isSelected: selectedColor == drawingColor.color
                    ) {
                        selectedColor = drawingColor.color
                    }
                }
            }
            
            // 分隔线
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 1, height: 30)
            
            // 画笔大小滑块
            HStack(spacing: 10) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.white.opacity(0.8))
                
                Slider(value: $brushSize, in: 5...30)
                    .frame(width: 120)
                    .accentColor(.white)
                
                Image(systemName: "circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // 模板按钮
            Button(action: {
                showTemplateSelector = true
            }) {
                HStack {
                    Image(systemName: "square.on.square")
                        .font(.headline)
                    
                    Text("模板")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial.opacity(0.3))
                .cornerRadius(20)
                .glassBackgroundEffect()
            }
            
            // 清除按钮
            Button(action: {
                clearDrawing()
            }) {
                HStack {
                    Image(systemName: "trash")
                        .font(.headline)
                    
                    Text("清除")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color.red.opacity(0.3))
                .cornerRadius(20)
                .glassBackgroundEffect()
            }
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 30)
    }
    
    // MARK: - 绘画处理方法
    
    private func handleDragChange(_ value: DragGesture.Value, in size: CGSize) {
        let point = normalizePoint(value.location, in: size)
        
        if currentStroke == nil {
            // 创建新笔划
            currentStroke = Stroke(
                points: [point],
                color: selectedColor,
                width: brushSize,
                tool: selectedTool
            )
        } else {
            // 添加点到当前笔划
            currentStroke?.points.append(point)
        }
    }
    
    private func handleDragEnd(_ value: DragGesture.Value, in size: CGSize) {
        guard var stroke = currentStroke else { return }
        
        // 处理单击情况（点击而不是拖动）
        if stroke.points.count == 1 {
            let point = normalizePoint(value.location, in: size)
            stroke.points.append(point)
        }
        
        // 保存笔划
        strokes.append(stroke)
        currentStroke = nil
    }
    
    private func normalizePoint(_ point: CGPoint, in size: CGSize) -> CGPoint {
        return CGPoint(x: point.x / size.width, y: point.y / size.height)
    }
    
    private func clearDrawing() {
        strokes = []
        currentStroke = nil
    }
    
    private func formatTime(seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - 辅助视图和模型

struct Stroke: Identifiable {
    let id = UUID()
    var points: [CGPoint]
    let color: Color
    let width: CGFloat
    let tool: DrawingTool
}

enum DrawingTool: String, CaseIterable {
    case freeform
    case line
    case circle
    case square
    
    var iconName: String {
        switch self {
        case .freeform:
            return "scribble"
        case .line:
            return "line.diagonal"
        case .circle:
            return "circle"
        case .square:
            return "square"
        }
    }
}

enum DrawingColor: String, CaseIterable {
    case red
    case orange
    case yellow
    case green
    case blue
    case purple
    case pink
    case white
    
    var color: Color {
        switch self {
        case .red:
            return .red
        case .orange:
            return .orange
        case .yellow:
            return .yellow
        case .green:
            return .green
        case .blue:
            return .blue
        case .purple:
            return .purple
        case .pink:
            return .pink
        case .white:
            return .white
        }
    }
}

struct DrawingTemplate: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let description: String
    let emotionTarget: String
}

struct DrawingStroke: View {
    let stroke: Stroke
    
    var body: some View {
        // 根据工具类型绘制不同形状
        switch stroke.tool {
        case .freeform:
            Path { path in
                guard let firstPoint = stroke.points.first else { return }
                path.move(to: firstPoint)
                
                for index in 1..<stroke.points.count {
                    path.addLine(to: stroke.points[index])
                }
            }
            .stroke(stroke.color, lineWidth: stroke.width)
            
        case .line:
            Path { path in
                guard let firstPoint = stroke.points.first,
                      let lastPoint = stroke.points.last else { return }
                
                path.move(to: firstPoint)
                path.addLine(to: lastPoint)
            }
            .stroke(stroke.color, lineWidth: stroke.width)
            
        case .circle:
            Path { path in
                guard let firstPoint = stroke.points.first,
                      let lastPoint = stroke.points.last else { return }
                
                let center = firstPoint
                let radius = sqrt(
                    pow(lastPoint.x - firstPoint.x, 2) +
                    pow(lastPoint.y - firstPoint.y, 2)
                )
                
                path.addEllipse(in: CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2,
                    height: radius * 2
                ))
            }
            .stroke(stroke.color, lineWidth: stroke.width)
            
        case .square:
            Path { path in
                guard let firstPoint = stroke.points.first,
                      let lastPoint = stroke.points.last else { return }
                
                let minX = min(firstPoint.x, lastPoint.x)
                let minY = min(firstPoint.y, lastPoint.y)
                let width = abs(lastPoint.x - firstPoint.x)
                let height = abs(lastPoint.y - firstPoint.y)
                
                path.addRect(CGRect(
                    x: minX,
                    y: minY,
                    width: width,
                    height: height
                ))
            }
            .stroke(stroke.color, lineWidth: stroke.width)
        }
    }
}

struct ColorButton: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 30, height: 30)
                
                if isSelected {
                    Circle()
                        .stroke(Color.white, lineWidth: 2)
                        .frame(width: 34, height: 34)
                }
            }
        }
    }
}

struct TemplateSelector: View {
    @Binding var isPresented: Bool
    @Binding var selectedTemplate: DrawingTemplate?
    
    // 示例模板数据
    let templates: [DrawingTemplate] = [
        DrawingTemplate(
            name: "平静海洋",
            imageName: "Background", // 使用已有的背景图作为示例
            description: "绘制流畅的波浪线条，感受海洋的平静与力量",
            emotionTarget: "焦虑、压力"
        ),
        DrawingTemplate(
            name: "星空夜景",
            imageName: "Background", // 使用已有的背景图作为示例
            description: "创造属于你的宇宙星空，感受无限与宁静",
            emotionTarget: "孤独、迷茫"
        ),
        DrawingTemplate(
            name: "山林小径",
            imageName: "Background", // 使用已有的背景图作为示例
            description: "描绘山间小路，找寻内心的方向",
            emotionTarget: "迷失方向、不安"
        ),
        DrawingTemplate(
            name: "自由创作",
            imageName: "Background", // 使用已有的背景图作为示例
            description: "没有任何限制，自由表达当下的感受",
            emotionTarget: "各种情绪"
        )
    ]
    
    var body: some View {
        ZStack {
            // 背景遮罩
            Color.black.opacity(0.7)
                .edgesIgnoringSafeArea(.all)
            
            // 内容卡片
            VStack(spacing: 20) {
                // 标题
                Text("选择创作模板")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                // 模板网格
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250))], spacing: 20) {
                    ForEach(templates) { template in
                        TemplateCard(
                            template: template,
                            isSelected: selectedTemplate?.id == template.id,
                            onSelect: {
                                selectedTemplate = template
                                isPresented = false
                            }
                        )
                    }
                }
                
                // 关闭按钮
                Button("取消") {
                    isPresented = false
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.3))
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

struct TemplateCard: View {
    let template: DrawingTemplate
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {
                // 预览图
                Image(template.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 120)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 3)
                    )
                
                // 名称和描述
                Text(template.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(template.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
                
                // 情绪标签
                HStack {
                    Text("适用于:")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(template.emotionTarget)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.purple.opacity(0.3))
                        .cornerRadius(4)
                        .foregroundColor(.white)
                }
            }
            .padding(12)
            .background(.ultraThinMaterial.opacity(0.3))
            .cornerRadius(12)
            .glassBackgroundEffect()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CompletionDialog: View {
    @Binding var isPresented: Bool
    @Binding var emotionRating: Double
    
    var body: some View {
        ZStack {
            // 背景遮罩
            Color.black.opacity(0.7)
                .edgesIgnoringSafeArea(.all)
            
            // 内容卡片
            VStack(spacing: 30) {
                // 标题
                Text("创作已完成")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                // 描述
                Text("这次创作让你感觉如何？")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                
                // 情绪评分滑块
                VStack(spacing: 15) {
                    Slider(value: $emotionRating, in: 0...1)
                        .accentColor(.green)
                    
                    // 情绪标签
                    HStack {
                        Text("压力")
                            .foregroundColor(.orange)
                            .font(.caption)
                        
                        Spacer()
                        
                        Text("平静")
                            .foregroundColor(.green)
                            .font(.caption)
                    }
                }
                .padding()
                .background(.ultraThinMaterial.opacity(0.3))
                .cornerRadius(12)
                
                // 情绪反馈
                Text(emotionFeedback)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // 按钮
                HStack(spacing: 20) {
                    Button("继续创作") {
                        isPresented = false
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.blue.opacity(0.4))
                    .cornerRadius(30)
                    .glassBackgroundEffect()
                    
                    Button("保存并返回") {
                        // 保存作品逻辑
                        isPresented = false
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.green.opacity(0.4))
                    .cornerRadius(30)
                    .glassBackgroundEffect()
                }
            }
            .padding(40)
            .background(.ultraThinMaterial.opacity(0.5))
            .cornerRadius(30)
            .glassBackgroundEffect()
            .padding(40)
        }
    }
    
    private var emotionFeedback: String {
        if emotionRating >= 0.8 {
            return "太棒了！创作似乎给你带来了很多平静和愉悦。\n这种积极的感受对心理健康非常有益。"
        } else if emotionRating >= 0.6 {
            return "很好！你似乎通过创作找到了一些放松。\n艺术表达是缓解压力的绝佳方式。"
        } else if emotionRating >= 0.4 {
            return "感谢分享你的感受。\n绘画是一个过程，有时需要多次尝试才能获得更多释放。"
        } else if emotionRating >= 0.2 {
            return "创作有时也能反映我们的内心状态。\n你想尝试其他类型的模板或放松活动吗？"
        } else {
            return "谢谢你的反馈。\n或许可以尝试心灵镜像或冥想疗愈来帮助缓解当前的压力。"
        }
    }
}

// MARK: - 预览
struct ARDrawingView_Previews: PreviewProvider {
    static var previews: some View {
        ARDrawingView()
    }
} 