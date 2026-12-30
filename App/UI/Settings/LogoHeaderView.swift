//
//  LogoHeaderView.swift
//  NewTerm
//
//  Created by Adam Demasi on 19/4/20.
//  Copyright © 2020 HASHBANG Productions. All rights reserved.
//

import UIKit
import SwiftUI

class LogoHeaderView: UIView {

	private var iconWidthConstraint: NSLayoutConstraint!
	private var nameAttributedString: NSAttributedString!

	private var titleTypingTimer: Timer?
	private var blockBlinkTimer: Timer?
	private let nameLabel = UILabel()
	private let blockView = UIView()
	private let titleString = "NewTerm"
	private var didShowTitle = false
	private let outerMargins: CGFloat = 12

	override init(frame: CGRect) {
		super.init(frame: frame)

		let containerView = UIView()
		containerView.translatesAutoresizingMaskIntoConstraints = false
		containerView.backgroundColor = .logoBackground
		addSubview(containerView)

		let iconImageView = UIImageView(image: UIImage(named: "app-icon-big"))
		iconImageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

		nameLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
		let nameFont = UIFont.systemFont(ofSize: 40, weight: .semibold)
		let fontDescriptor = nameFont.fontDescriptor.withDesign(.rounded) ?? nameFont.fontDescriptor
		nameLabel.font = UIFont(descriptor: fontDescriptor, size: 40)
		nameLabel.textColor = .logoName
		nameLabel.text = titleString
		nameLabel.isAccessibilityElement = true
		nameLabel.accessibilityLabel = titleString
		nameLabel.adjustsFontSizeToFitWidth = true
		nameLabel.minimumScaleFactor = 0.6

		blockView.backgroundColor = .logoCursor
		blockView.isAccessibilityElement = false

		let nameStackView = UIStackView(arrangedSubviews: [ nameLabel, blockView ])
		nameStackView.axis = .horizontal
		nameStackView.alignment = .fill
		nameStackView.spacing = 4

		let leftSpacer = UIView()
		let rightSpacer = UIView()

		let stackView = UIStackView(arrangedSubviews: [ leftSpacer, iconImageView, nameStackView, rightSpacer ])
		stackView.translatesAutoresizingMaskIntoConstraints = false
		stackView.axis = .horizontal
		stackView.alignment = .center
		stackView.spacing = 20
		containerView.addSubview(stackView)

		nameAttributedString = NSAttributedString(string: titleString,
																							attributes: [
																								.font: UIFont(descriptor: fontDescriptor, size: 40)
																							])
		iconWidthConstraint = iconImageView.widthAnchor.constraint(lessThanOrEqualToConstant: 0)

		let topSuperOffset: CGFloat = 10000
		let outerMargins = self.outerMargins

		NSLayoutConstraint.activate([
			containerView.topAnchor.constraint(equalTo: self.topAnchor, constant: -topSuperOffset),
			containerView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
			containerView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
			containerView.trailingAnchor.constraint(equalTo: self.trailingAnchor),

			stackView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: topSuperOffset),
			stackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
			stackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: outerMargins),
			stackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -outerMargins),

			leftSpacer.widthAnchor.constraint(equalTo: rightSpacer.widthAnchor),

			iconWidthConstraint,
			iconImageView.heightAnchor.constraint(equalTo: iconImageView.widthAnchor),

			blockView.widthAnchor.constraint(equalTo: blockView.heightAnchor, multiplier: 0.5)
		])

		NotificationCenter.default.addObserver(self, selector: #selector(refreshAnimation), name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
	}

	override func didMoveToWindow() {
		super.didMoveToWindow()
		refreshAnimation()
	}

	@objc private func refreshAnimation() {
		titleTypingTimer?.invalidate()
		titleTypingTimer = nil
		blockBlinkTimer?.invalidate()
		blockBlinkTimer = nil
		blockView.alpha = 1
		guard window != nil else { return }
		let reduceMotion = UIAccessibility.isReduceMotionEnabled
		if !didShowTitle && !reduceMotion {
			didShowTitle = true
			nameLabel.text = ""
			var count = 0
			titleTypingTimer = Timer.scheduledTimer(withTimeInterval: 0.225, repeats: true) { [weak self] timer in
				guard let self = self, self.window != nil else { timer.invalidate(); return }
				count += 1
				self.nameLabel.text = String(self.titleString.prefix(count))
				if count >= self.titleString.count {
					timer.invalidate()
					self.titleTypingTimer = nil
				}
			}
		} else {
			nameLabel.text = titleString
			didShowTitle = true
		}
		guard !reduceMotion else { return }
		blockBlinkTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] timer in
			guard let self = self, self.window != nil else { timer.invalidate(); return }
			self.blockView.alpha = self.blockView.alpha == 1 ? 0 : 1
		}
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func layoutSubviews() {
		super.layoutSubviews()

		let nameFrame = nameAttributedString.boundingRect(with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude),
																											options: [],
																											context: nil)
		let nameWidth = abs(nameFrame.origin.x) + nameFrame.size.width.rounded(.up)
		let available = bounds.width - nameWidth - (nameFrame.size.height * 0.5) - 4 - (20 * 3) - outerMargins * 2
		let width = max(0, min(96, available))
		if iconWidthConstraint.constant != width { iconWidthConstraint.constant = width }
	}

	deinit {
		NotificationCenter.default.removeObserver(self)
		titleTypingTimer?.invalidate()
		blockBlinkTimer?.invalidate()
	}

}

struct LogoHeaderViewRepresentable: UIViewRepresentable {
	func makeUIView(context: Context) -> LogoHeaderView {
		LogoHeaderView()
	}

	func updateUIView(_ uiView: UIViewType, context: Context) {}
}

struct LogoHeaderViewRepresentable_Previews: PreviewProvider {
	static var previews: some View {
		ScrollView {
			VStack {
				LogoHeaderViewRepresentable()
					.frame(height: 200)
			}
		}
		.previewDevice("iPod touch (7th generation)")
	}
}
