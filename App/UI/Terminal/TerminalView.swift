//
//  TerminalView.swift
//  NewTerm (iOS)
//
//  Created by Adam Demasi on 5/4/2022.
//

import UIKit
import SwiftUI
import NewTermCommon

/// State shared by the terminal controller and its UIKit surface.
///
/// Terminal output is deliberately stored as attributed data, not SwiftUI
/// views. Building a view value for every terminal row was the source of the
/// iOS 27 launch-time AttributeGraph recursion.
final class TerminalState {
	var lines = [NSAttributedString]()
	var fontMetrics = FontMetrics(font: AppFont(), fontSize: 12)
	var colorMap = ColorMap(theme: AppTheme())
	var isSplitViewResizing = false
}

/// Flat terminal renderer used by the live terminal session.
///
/// A single UITextView replaces the old ScrollView/LazyVStack/AnyView tree.
/// This keeps terminal rendering in UIKit and leaves SwiftUI out of the
/// startup layout path that was overflowing the main-thread stack guard.
final class TerminalHostingView: UIView {
	static let horizontalSpacing: CGFloat = isBigDevice ? 3 : 0
	static let verticalSpacing: CGFloat = isBigDevice ? 2 : 0
	static let maximumRenderedLines = 512

	private let textView = UITextView(frame: .zero)

	init(state: TerminalState) {
		super.init(frame: .zero)

		backgroundColor = state.colorMap.background
		isOpaque = true
		clipsToBounds = true

		textView.frame = bounds
		textView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
		textView.backgroundColor = .clear
		textView.isEditable = false
		textView.isSelectable = false
		textView.isScrollEnabled = true
		textView.alwaysBounceVertical = true
		textView.showsVerticalScrollIndicator = true
		textView.showsHorizontalScrollIndicator = true
		textView.textContainerInset = UIEdgeInsets(top: Self.verticalSpacing,
																			 left: Self.horizontalSpacing,
																			 bottom: Self.verticalSpacing,
																			 right: Self.horizontalSpacing)
		textView.textContainer.lineFragmentPadding = 0
		textView.font = state.fontMetrics.regularFont
		textView.textColor = state.colorMap.foreground
		addSubview(textView)

		update(lines: state.lines,
				fontMetrics: state.fontMetrics,
				colorMap: state.colorMap,
				isSplitViewResizing: state.isSplitViewResizing)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	func update(lines: [NSAttributedString],
				fontMetrics: FontMetrics,
				colorMap: ColorMap,
				isSplitViewResizing: Bool? = nil) {
			textView.font = fontMetrics.regularFont
			textView.textColor = colorMap.foreground
			textView.backgroundColor = .clear
			backgroundColor = colorMap.background

		let visibleLines = lines.count > Self.maximumRenderedLines
			? Array(lines.suffix(Self.maximumRenderedLines))
			: lines
		let output = NSMutableAttributedString()
		for (index, line) in visibleLines.enumerated() {
			if index > 0 {
				output.append(NSAttributedString(string: "\n"))
			}
			output.append(line)
		}

		textView.attributedText = output
		textView.setContentOffset(CGPoint(x: 0,
															 y: max(-textView.adjustedContentInset.top,
																												 textView.contentSize.height
																												 - textView.bounds.height
																												 + textView.adjustedContentInset.bottom)),
																				 animated: false)

		if let isSplitViewResizing = isSplitViewResizing {
			alpha = isSplitViewResizing ? 0.6 : 1
		}
	}
}

/// Lightweight preview used by the theme and font settings screens.
///
/// This is intentionally a static SwiftUI sample. The live terminal session
/// uses TerminalHostingView above and never creates a SwiftUI row tree.
struct TerminalSampleView: View {
	private let fontMetrics: FontMetrics
	private let colorMap: ColorMap

	init(fontMetrics: FontMetrics = FontMetrics(font: AppFont(), fontSize: 12),
		 colorMap: ColorMap = ColorMap(theme: AppTheme())) {
		self.fontMetrics = fontMetrics
		self.colorMap = colorMap
	}

	var body: some View {
		Text("$ newterm\nLara terminal preview\n$ echo ready")
			.font(Font(fontMetrics.regularFont))
			.foregroundColor(Color(colorMap.foreground))
			.frame(maxWidth: .infinity,
				   minHeight: 120,
				   alignment: .topLeading)
			.padding(12)
			.background(Color(colorMap.background))
	}
}
