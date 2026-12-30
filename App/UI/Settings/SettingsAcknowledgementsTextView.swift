//
//  SettingsAcknowledgementsTextView.swift
//  NewTerm (iOS)
//
//  Created by Adam Demasi on 25/6/21.
//

import SwiftUI
import WebKit

struct SettingsAcknowledgementsTextViewRepresentable: UIViewRepresentable {

	func makeUIView(context: Context) -> UITextView {
		let textView = UITextView()
		textView.isEditable = false
		textView.font = .preferredFont(forTextStyle: .body)
		textView.adjustsFontForContentSizeCategory = true
		textView.textColor = .label

		guard let url = Bundle.main.url(forResource: "acknowledgements", withExtension: "html"), let data = try? Data(contentsOf: url) else {
			textView.text = NSLocalizedString("Unable to load acknowledgements.", comment: "Acknowledgements resource missing")
			return textView
		}

		let preamble = """
		<!DOCTYPE html>
		<html>
		<head>
			<meta charset="utf-8">
			<style>
			html { font: -apple-system-body; }
			body { font-size: 0.9em; }
			.preamble { font-size: 0.92em; text-align: center; }
			</style>
		</head>
		<body>
			<p class="preamble">
				<a href="https://newterm.app/">newterm.app</a>
				<br>
				<a href="https://github.com/hbang/NewTerm">github.com/hbang/NewTerm</a>
			</p>
			<p class="preamble"></p>
		"""
			.data(using: .utf8) ?? Data()
		let postamble = Data("</body></html>".utf8)
		let html = preamble + data + postamble

		let attributedString = NSMutableAttributedString()
		if let image = UIImage(named: "app-icon-basic") {
			let attachmentAttributedString = NSMutableAttributedString(attachment: NSTextAttachment(image: image))
			let paragraphStyle = NSMutableParagraphStyle()
			paragraphStyle.alignment = .center
			paragraphStyle.paragraphSpacing = 15
			attachmentAttributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: attachmentAttributedString.length))
			attributedString.append(attachmentAttributedString)
			attributedString.mutableString.append("\n")
		}

		let completion = { [weak textView] (htmlAttributedString: NSAttributedString?) in
			guard let textView = textView else { return }
			guard let htmlAttributedString = htmlAttributedString else {
				let message = NSLocalizedString("Unable to load acknowledgements.", comment: "Acknowledgements HTML parsing failed")
				textView.text = [message, String(data: data, encoding: .utf8)].compactMap { $0 }.joined(separator: "\n\n")
				return
			}
			attributedString.append(htmlAttributedString)
			attributedString.addAttribute(.foregroundColor, value: UIColor.label, range: NSMakeRange(0, attributedString.length))

			// Sigh, fix paragraph spacing due to silly WebKit bug
			attributedString.beginEditing()
			attributedString.enumerateAttribute(.paragraphStyle, in: NSMakeRange(0, attributedString.length), options: []) { value, range, _ in
				guard let value = value as? NSParagraphStyle else {
					return
				}
				guard let paragraphStyle = value.mutableCopy() as? NSMutableParagraphStyle else { return }
				paragraphStyle.paragraphSpacing = max(paragraphStyle.paragraphSpacing, 6)
				attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: range)
			}
			attributedString.endEditing()

			textView.attributedText = attributedString
		}

		if #available(iOS 14, *) {
			NSMutableAttributedString.loadFromHTML(data: html, options: [:]) { htmlAttributedString, _, error in
				DispatchQueue.main.async { completion(error == nil ? htmlAttributedString : nil) }
			}
		} else {
			completion(try? NSMutableAttributedString(data: html,
																								options: [
																									.documentType: NSAttributedString.DocumentType.html
																								],
																								documentAttributes: nil))
		}

		return textView
	}

	func updateUIView(_ uiView: UIViewType, context: Context) {}

}

struct SettingsAcknowledgementsTextViewRepresentable_Previews: PreviewProvider {
	static var previews: some View {
		SettingsAcknowledgementsTextViewRepresentable()
			.preferredColorScheme(.dark)
			.previewDevice("iPhone 12 Pro")
	}
}
