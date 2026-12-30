//
//  KeyValueView.swift
//  NewTerm (iOS)
//
//  Created by Adam Demasi on 3/4/21.
//

import SwiftUI

struct KeyValueView<Title: View, Value: View>: View {

	@Environment(\.sizeCategory) private var sizeCategory

	var icon: Image?
	var title: Title
	var value: Value

	init(icon: Image? = nil, title: Title, value: Value) {
		self.icon = icon
		self.title = title
		self.value = value
	}

	init(icon: Image? = nil, title: Title, @ViewBuilder value: () -> (Value)) {
		self.icon = icon
		self.title = title
		self.value = value()
	}

	var body: some View {
		HStack {
			if let icon = icon {
				icon
					.frame(width: 29, height: 29, alignment: .center)
			}
			if sizeCategory.isAccessibilityCategory {
				VStack(alignment: .leading, spacing: 4) {
					title
					value.foregroundColor(.secondary)
				}
				Spacer(minLength: 0)
			} else {
				title
				Spacer(minLength: 8)
				value.foregroundColor(.secondary).multilineTextAlignment(.trailing)
			}
		}
	}

}

struct KeyValueView_Previews: PreviewProvider {
	static var previews: some View {
		List {
			NavigationLink(destination: List() {},
										 label: { KeyValueView(title: Text("Font"),
																					 value: Text("SF Mono")) })
		}
		.listStyle(GroupedListStyle())
	}
}

