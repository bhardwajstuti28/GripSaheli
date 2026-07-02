//
//  RevisionNotesView.swift
//  pdfconvo
//
//  One-page revision sheet: a headline takeaway, must-know points, and a
//  formula sheet.
//

import SwiftUI

struct RevisionNotesView: View {
    let document: StudyDocument

    private var sheet: RevisionSheet { document.revision }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionCard(title: "Big Takeaway", systemImage: "star.fill") {
                    Text(sheet.headline)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                }

                SectionCard(title: "Must Know", systemImage: "checklist.checked") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(sheet.mustKnow, id: \.self) { point in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(Theme.accent)
                                    .padding(.top, 6)
                                Text(point)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                if !sheet.formulas.isEmpty {
                    SectionCard(title: "Formula Sheet", systemImage: "function") {
                        VStack(spacing: 10) {
                            ForEach(sheet.formulas) { formula in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(formula.name)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    Text(formula.expression)
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundStyle(.primary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Color(.tertiarySystemGroupedBackground),
                                            in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Theme.background)
    }
}

#Preview {
    NavigationStack { RevisionNotesView(document: MockData.photosynthesis) }
}
