//
//  HUDView.swift
//  NewTerm (iOS)
//
//  Created by Adam Demasi on 25/12/2022.
//

import Combine
import SwiftUI
import SwiftUIX

class HUDViewState: ObservableObject {
	@Published var isVisible = false
}

struct HUDView: View {
	@EnvironmentObject private var state: HUDViewState
	@State private var dismissalTimer: Timer?
	@State private var isOnScreen = false

	var body: some View {
		VisualEffectBlurView(blurStyle: .systemMaterial,
												 vibrancyStyle: .label) {
			Image(systemName: .bell)
				.font(.system(size: 25, weight: .medium))
				.imageScale(.large)
				.foregroundColor(.label)
		}
			.frame(width: 54, height: 54)
			.cornerRadius(16, style: .continuous)
			.visible(state.isVisible, animation: state.isVisible ? nil : .linear(duration: 0.3))
			.accessibilityElement(children: .ignore)
			.accessibilityLabel(Text("Terminal Bell"))
			.accessibilityHidden(!state.isVisible)
			.onAppear {
				isOnScreen = true
				updateDismissalTimer(for: state.isVisible)
			}
			.onReceive(state.$isVisible.receive(on: RunLoop.main)) { isVisible in
				guard isOnScreen else { return }
				updateDismissalTimer(for: isVisible)
			}
			.onDisappear {
				isOnScreen = false
				cancelDismissalTimer()
			}
	}

	private func cancelDismissalTimer() {
		dismissalTimer?.invalidate()
		dismissalTimer = nil
	}

	private func updateDismissalTimer(for isVisible: Bool) {
		cancelDismissalTimer()
		guard isOnScreen, isVisible else { return }
		let timer = Timer(timeInterval: 0.75, repeats: false) { _ in
			guard isOnScreen, state.isVisible else { return }
			state.isVisible = false
		}
		dismissalTimer = timer
		RunLoop.main.add(timer, forMode: .common)
	}
}

struct HUDView_Previews: PreviewProvider {
	private struct Demo: View {
		@StateObject private var state = HUDViewState()

		var body: some View {
			HUDView()
				.environmentObject(state)
				.onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
					state.isVisible = true
				}
		}
	}

	static var previews: some View { Demo() }
}
