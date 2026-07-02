//
//  MindMapView.swift
//  pdfconvo
//
//  Visual learning as an interactive flowchart. The document's mind map is laid
//  out as a node graph (central concept → branches → sub-topics) connected with
//  elbow connectors, and the whole canvas can be pinched to zoom and dragged to
//  pan. The graph content is generated from the document, so it reflects the
//  material being studied.
//

import SwiftUI

struct MindMapView: View {
    let document: StudyDocument

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var didFit = false

    private var layout: MindMapLayout { MindMapLayout(map: document.mindMap) }

    private let minScale: CGFloat = 0.4
    private let maxScale: CGFloat = 3.5

    var body: some View {
        GeometryReader { geo in
            ZStack {
                graph
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(panGesture)
                    .simultaneousGesture(zoomGesture)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { withAnimation(.spring) { resetTransform(in: geo.size) } }
            .onAppear { if !didFit { fit(in: geo.size); didFit = true } }
        }
        .clipped()
        .background(Theme.background)
        .overlay(alignment: .topLeading) { hint }
        .overlay(alignment: .bottomTrailing) { controls }
    }

    // MARK: - Graph

    private var graph: some View {
        ZStack {
            // Connectors behind the nodes.
            Canvas { context, _ in
                for edge in layout.edges {
                    var path = Path()
                    let midY = (edge.from.y + edge.to.y) / 2
                    path.move(to: edge.from)
                    path.addLine(to: CGPoint(x: edge.from.x, y: midY))
                    path.addLine(to: CGPoint(x: edge.to.x, y: midY))
                    path.addLine(to: edge.to)
                    context.stroke(path, with: .color(edge.color.opacity(0.6)),
                                   style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(width: layout.canvasSize.width, height: layout.canvasSize.height)

            // Central node.
            NodeChip(text: layout.central.text, style: .central)
                .position(layout.central.point)

            // Branch nodes.
            ForEach(layout.branches) { node in
                NodeChip(text: node.text, style: .branch(node.color))
                    .position(node.point)
            }

            // Child nodes.
            ForEach(layout.children) { node in
                NodeChip(text: node.text, style: .child(node.color))
                    .position(node.point)
            }
        }
        .frame(width: layout.canvasSize.width, height: layout.canvasSize.height)
    }

    // MARK: - Gestures

    private var zoomGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                scale = min(max(lastScale * value.magnification, minScale), maxScale)
            }
            .onEnded { _ in lastScale = scale }
    }

    private var panGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = CGSize(width: lastOffset.width + value.translation.width,
                                height: lastOffset.height + value.translation.height)
            }
            .onEnded { _ in lastOffset = offset }
    }

    private func setScale(_ newValue: CGFloat) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            scale = min(max(newValue, minScale), maxScale)
            lastScale = scale
        }
    }

    /// Scale so the whole graph fits the available space, and center it.
    private func fit(in size: CGSize) {
        guard layout.canvasSize.width > 0, layout.canvasSize.height > 0 else { return }
        let fitScale = min(size.width / layout.canvasSize.width,
                           size.height / layout.canvasSize.height)
        scale = min(max(fitScale * 0.92, minScale), 1)
        lastScale = scale
        offset = .zero
        lastOffset = .zero
    }

    private func resetTransform(in size: CGSize) {
        fit(in: size)
    }

    // MARK: - Overlays

    private var controls: some View {
        VStack(spacing: 10) {
            controlButton("plus.magnifyingglass") { setScale(scale + 0.3) }
            controlButton("minus.magnifyingglass") { setScale(scale - 0.3) }
            controlButton("arrow.counterclockwise") {
                withAnimation(.spring) {
                    scale = 1; lastScale = 1; offset = .zero; lastOffset = .zero
                }
            }
        }
        .padding(12)
    }

    private func controlButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.headline)
                .foregroundStyle(Theme.primary)
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: Circle())
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        }
    }

    private var hint: some View {
        Text("Pinch to zoom · drag to move · double-tap to fit")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: Capsule())
            .padding(12)
    }
}

// MARK: - Node chip

private struct NodeChip: View {
    enum Style {
        case central
        case branch(Color)
        case child(Color)
    }

    let text: String
    let style: Style

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(foreground)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(width: width)
            .background(background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }

    private var width: CGFloat {
        switch style {
        case .central: 170
        case .branch: 150
        case .child: 140
        }
    }

    private var font: Font {
        switch style {
        case .central: .headline
        case .branch: .subheadline.weight(.semibold)
        case .child: .caption.weight(.medium)
        }
    }

    private var foreground: Color {
        switch style {
        case .central, .branch: .white
        case .child: .primary
        }
    }

    private var background: AnyShapeStyle {
        switch style {
        case .central: AnyShapeStyle(Theme.brandGradient)
        case .branch(let color): AnyShapeStyle(color)
        case .child: AnyShapeStyle(Color(.secondarySystemGroupedBackground))
        }
    }

    private var borderColor: Color {
        switch style {
        case .central, .branch: .clear
        case .child(let color): color.opacity(0.5)
        }
    }

    private var borderWidth: CGFloat {
        switch style {
        case .central, .branch: 0
        case .child: 1.5
        }
    }
}

// MARK: - Layout

/// Computes node positions and connector edges for the flowchart, using a
/// top-down org-chart layout: central → branch columns → stacked children.
private struct MindMapLayout {
    struct Node: Identifiable {
        let id = UUID()
        let text: String
        let point: CGPoint
        let color: Color
    }
    struct Edge {
        let from: CGPoint
        let to: CGPoint
        let color: Color
    }

    let canvasSize: CGSize
    let central: (text: String, point: CGPoint)
    let branches: [Node]
    let children: [Node]
    let edges: [Edge]

    init(map: MindMap) {
        let margin: CGFloat = 70
        let columnWidth: CGFloat = 170
        let columnGap: CGFloat = 28
        let levelGap: CGFloat = 90
        let childHeight: CGFloat = 52
        let childGap: CGFloat = 16
        let nodeHalfHeight: CGFloat = 26

        let branchData = map.branches
        let count = max(branchData.count, 1)
        let totalWidth = CGFloat(count) * columnWidth + CGFloat(count - 1) * columnGap
        let canvasWidth = max(totalWidth + 2 * margin, 360)

        let maxChildren = branchData.map(\.children.count).max() ?? 0
        let centralY = margin
        let branchY = centralY + levelGap
        let firstChildY = branchY + levelGap
        let canvasHeight = firstChildY
            + CGFloat(max(maxChildren, 1)) * (childHeight + childGap)
            + margin

        let centralPoint = CGPoint(x: canvasWidth / 2, y: centralY)

        var branchNodes: [Node] = []
        var childNodes: [Node] = []
        var edgeList: [Edge] = []

        for (i, branch) in branchData.enumerated() {
            let columnX = margin + CGFloat(i) * (columnWidth + columnGap) + columnWidth / 2
            let branchPoint = CGPoint(x: columnX, y: branchY)
            branchNodes.append(Node(text: branch.label, point: branchPoint, color: branch.color))

            // Central → branch.
            edgeList.append(Edge(
                from: CGPoint(x: centralPoint.x, y: centralPoint.y + nodeHalfHeight),
                to: CGPoint(x: branchPoint.x, y: branchPoint.y - nodeHalfHeight),
                color: branch.color
            ))

            for (j, child) in branch.children.enumerated() {
                let childPoint = CGPoint(x: columnX, y: firstChildY + CGFloat(j) * (childHeight + childGap))
                childNodes.append(Node(text: child, point: childPoint, color: branch.color))

                // Branch → child.
                edgeList.append(Edge(
                    from: CGPoint(x: branchPoint.x, y: branchPoint.y + nodeHalfHeight),
                    to: CGPoint(x: childPoint.x, y: childPoint.y - nodeHalfHeight),
                    color: branch.color
                ))
            }
        }

        self.canvasSize = CGSize(width: canvasWidth, height: canvasHeight)
        self.central = (map.central, centralPoint)
        self.branches = branchNodes
        self.children = childNodes
        self.edges = edgeList
    }
}

#Preview {
    NavigationStack {
        MindMapView(document: MockData.photosynthesis)
    }
}
