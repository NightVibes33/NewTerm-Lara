//
//  SponsorsView.swift
//  NewTerm (iOS)
//
//  Created by Adam Demasi on 21/12/2022.
//

import SwiftUI

fileprivate struct SponsorsObject: Codable {
	let sponsors: [Sponsor]
}

fileprivate struct Sponsor: Codable, Identifiable {
	let name: String
	var id: String { name }
}

struct SponsorsView: View {
	@State private var sponsors: String?
	@State private var isError = false
	@State private var fetchTask: Task<Void, Never>?

	var body: some View {
		Group {
			if let sponsors = sponsors {
				VStack(alignment: .leading, spacing: 10) {
					if sponsors.isEmpty {
						Text("No sponsors are currently listed.")
							.foregroundColor(.secondary)
					} else {
						Text("NewTerm is made available for free thanks to generous support from these fans:")
							.font(.subheadline.weight(.semibold))
						Text(sponsors).font(.subheadline)
					}
				}
				.fixedSize(horizontal: false, vertical: true)
			} else if isError {
				VStack(alignment: .leading, spacing: 8) {
					Text("Unable to load sponsors.")
						.font(.subheadline)
						.foregroundColor(.secondary)
					Button("Retry") { startFetch() }
				}
			} else {
				HStack {
					Spacer()
					ProgressView("Loading sponsors…")
					Spacer()
				}
			}
		}
		.onAppear { if !isError { startFetch() } }
		.onDisappear {
			fetchTask?.cancel()
			fetchTask = nil
		}
	}

	@MainActor private func startFetch() {
		guard sponsors == nil, fetchTask == nil else { return }
		isError = false
		fetchTask = Task { @MainActor in
			defer { if !Task.isCancelled { fetchTask = nil } }
			do {
				let (data, response) = try await URLSession.shared.data(from: URL(string: "https://hashbang.productions/api/sponsors")!)
				guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
					throw URLError(.badServerResponse)
				}
				try Task.checkCancellation()
				let json = try JSONDecoder().decode(SponsorsObject.self, from: data)
				let names = json.sponsors.map(\.name)
				let result = ListFormatter().string(from: names) ?? names.joined(separator: ", ")
				try Task.checkCancellation()
				sponsors = result
			} catch {
				if !Task.isCancelled { isError = true }
			}
		}
	}
}

struct SponsorsView_Previews: PreviewProvider {
	static var previews: some View {
		SponsorsView()
	}
}

