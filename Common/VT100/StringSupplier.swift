//
//  StringSupplier.swift
//  NewTerm Common
//
//  Created by Adam Demasi on 2/4/21.
//

import Foundation
import UIKit
import SwiftTerm

open class StringSupplier {

	open var terminal: Terminal!
	open var colorMap: ColorMap!
	open var fontMetrics: FontMetrics!
	open var cursorVisible = true

	public init() {}

	/// Builds one flat attributed string for a terminal row.
	///
	/// The old implementation returned an AnyView containing an HStack and one
	/// SwiftUI view per colour run. On iOS 27 that puts the terminal's entire
	/// scrollback inside AttributeGraph's DynamicViewList and can recurse until
	/// the main-thread stack guard is hit. Keeping the row as data lets the UIKit
	/// surface render the same colours without creating a SwiftUI view tree.
	public func attributedString(forScrollInvariantRow row: Int) -> NSAttributedString {
		guard let terminal = terminal else {
			return NSAttributedString(string: "")
		}

		guard let line = terminal.getScrollInvariantLine(row: row) else {
			return NSAttributedString(string: "")
		}

		let cursorPosition = terminal.getCursorLocation()
		let scrollbackRows = terminal.getTopVisibleRow()
		let renderedColumnCount = min(terminal.cols, 512)

		var lastAttribute = Attribute.empty
		var buffer = ""
		let result = NSMutableAttributedString()

		for j in 0..<renderedColumnCount {
			let data = line[j]
			let isCursor = cursorVisible
				&& row - scrollbackRows == cursorPosition.y
				&& j == cursorPosition.x

			if isCursor || lastAttribute != data.attribute {
				append(buffer,
						attribute: lastAttribute,
						isCursor: false,
						to: result)
				lastAttribute = data.attribute
				buffer.removeAll(keepingCapacity: true)
			}

			let character = data.getCharacter()
			buffer.append(character == "\0" ? " " : character)

			if isCursor {
				append(buffer,
						attribute: lastAttribute,
						isCursor: true,
						to: result)
				buffer.removeAll(keepingCapacity: true)
			}
		}

		append(buffer,
				attribute: lastAttribute,
				isCursor: false,
				to: result)
		return result
	}

	private func append(_ run: String,
						attribute: Attribute,
						isCursor: Bool,
						to result: NSMutableAttributedString) {
		var fgColor = attribute.fg
		var bgColor = attribute.bg

		if attribute.style.contains(.inverse) {
			swap(&bgColor, &fgColor)
			if fgColor == .defaultColor {
				fgColor = .defaultInvertedColor
			}
			if bgColor == .defaultColor {
				bgColor = .defaultInvertedColor
			}
		}

		let foreground = colorMap?.color(for: fgColor,
																 isForeground: true,
																 isBold: attribute.style.contains(.bold),
																 isCursor: isCursor)
		let background = colorMap?.color(for: bgColor,
																 isForeground: false,
																 isCursor: isCursor)

			let font: UIFont
			if attribute.style.contains(.bold) || attribute.style.contains(.blink) {
				font = attribute.style.contains(.italic)
					? fontMetrics?.boldItalicFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
					: fontMetrics?.boldFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
			} else if attribute.style.contains(.dim) {
				font = attribute.style.contains(.italic)
					? fontMetrics?.lightItalicFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .light)
					: fontMetrics?.lightFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .light)
			} else {
				font = attribute.style.contains(.italic)
					? fontMetrics?.italicFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
					: fontMetrics?.regularFont ?? UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
			}

		var attributes: [NSAttributedString.Key: Any] = [
			.font: font,
			.foregroundColor: foreground ?? UIColor.white,
			.backgroundColor: background ?? UIColor.black
		]

		if attribute.style.contains(.underline) {
			attributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
		}
		if attribute.style.contains(.crossedOut) {
			attributes[.strikethroughStyle] = NSUnderlineStyle.single.rawValue
		}

		if !run.isEmpty {
			result.append(NSAttributedString(string: run, attributes: attributes))
		}
	}

}
