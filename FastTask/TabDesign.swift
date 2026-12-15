//
//  TabDesign.swift
//  FastTaskimport
//
//  Created by participant on 2026-10-28.
//


import SwiftUI

struct TabDesign: View {
    @Binding var filter: TodoFilter

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(TodoFilter.allCases) { option in
                let isSelected = filter == option

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        filter = option
                    }
                } label: {
                    Text(option.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: isSelected ? 54:48)
                        .background {
                            FolderTabShape()
                                .fill(tabColor(for: option))
                        }
                        .overlay {
                            FolderTabShape()
                                .stroke(
                                    Color.primary.opacity(isSelected ? 0.7 : 0),
                                    lineWidth: 2
                                )
                        }
                        .shadow(
                            color: .black.opacity(isSelected ? 0.18 : 0),
                            radius: 4,
                            y: 2
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    private func tabColor(for option: TodoFilter) -> Color {
        switch option {
        case .all:
            return .yellow
        case .active:
            return .green
        case .done:
            return .red
        }
    }
}

// Defines the sloping top corners of the folder tabs.
struct FolderTabShape: Shape {
    func path(in rect: CGRect) -> Path {
        let curve: CGFloat = 14

        var path = Path()

        // Bottom-left corner
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))

        // Left edge
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + curve))

        // Smooth top-left corner
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + curve, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )

        // Flat top edge
        path.addLine(to: CGPoint(x: rect.maxX - curve, y: rect.minY))

        // Smooth top-right corner
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + curve),
            control: CGPoint(x: rect.maxX, y: rect.minY)
        )

        // Right edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))

        // Close the bottom
        path.closeSubpath()

        return path
    }
}
