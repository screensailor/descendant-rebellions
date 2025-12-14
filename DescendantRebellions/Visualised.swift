extension Node.Model: Identifiable {
	var id: ObjectIdentifier { ObjectIdentifier(self) }
}

extension Node {
	var marked: Bool? {
		get { model.marked }
		set { model.marked = newValue }
	}
}

protocol Visualised: View {
	var model: Node.Model { get }
	var marked: Bool? { get set }
	var inherited: Bool? { get }
	var down: Bool? { get }
	var up: Bool? { get }
	var children: [Self] { get }
}

extension Bool? {

	var color: Color {
		switch self {
			case nil: .white
			case true: .green
			case false: .red
		}
	}

	var strokeColor: Color {
		switch self {
			case nil: .black
			case true: .green
			case false: .red
		}
	}
}

private struct AnchorsKey: PreferenceKey {
	static var defaultValue: [ObjectIdentifier: (top: Anchor<CGPoint>?, bottom: Anchor<CGPoint>?)] = [:]
	static func reduce(value: inout [ObjectIdentifier: (top: Anchor<CGPoint>?, bottom: Anchor<CGPoint>?)], nextValue: () -> [ObjectIdentifier: (top: Anchor<CGPoint>?, bottom: Anchor<CGPoint>?)]) {
		for (id, anchors) in nextValue() {
			let existing = value[id] ?? (nil, nil)
			value[id] = (anchors.top ?? existing.top, anchors.bottom ?? existing.bottom)
		}
	}
}

extension Visualised {

	var nextMark: Bool? {
		switch marked {
			case nil: inherited == false ? true : false
			case true: inherited == false ? false : nil
			case false: inherited == false ? nil : true
		}
	}

	var generations: [[Self]] {
		var result: [[Self]] = [[self]]
		var current = [self]
		while true {
			let next = current.flatMap { $0.children }
			if next.isEmpty { break }
			result.append(next)
			current = next
		}
		return result
	}

	@ViewBuilder @MainActor func nodeView(_ node: Self) -> some View {
		node.widget
			.anchorPreference(key: AnchorsKey.self, value: .top) { anchor in
				[node.model.id: (top: anchor, bottom: nil)]
			}
			.transformAnchorPreference(key: AnchorsKey.self, value: .bottom) { prefs, anchor in
				let existing = prefs[node.model.id] ?? (nil, nil)
				prefs[node.model.id] = (existing.top, anchor)
			}
	}

	@ViewBuilder @MainActor var body: some View {
		let gens = generations
		VStack(spacing: 24) {
			ForEach(gens.indices, id: \.self) { level in
				HStack(spacing: 0) {
					if level == 0 {
						nodeView(gens[0][0])
					} else {
						ForEach(gens[level - 1], id: \.model.id) { parent in
							Spacer(minLength: 0)
							ForEach(parent.children, id: \.model.id) { child in
								nodeView(child)
							}
							Spacer(minLength: 0)
						}
					}
				}
			}
		}
		.overlayPreferenceValue(AnchorsKey.self) { anchors in
			GeometryReader { proxy in
				Path { path in
					for gen in gens {
						for node in gen {
							if let parentBottom = anchors[node.model.id]?.bottom {
								let from = proxy[parentBottom]
								for child in node.children {
									if let childTop = anchors[child.model.id]?.top {
										let to = proxy[childTop]
										path.move(to: from)
										path.addLine(to: to)
									}
								}
							}
						}
					}
				}
				.stroke(Color.black, lineWidth: 2)
			}
		}
	}

	@ViewBuilder @MainActor var widget: some View {
		VStack(spacing: 0) {
			Circle()
				.fill(up.color)
				.stroke(.black, lineWidth: 2)
				.frame(width: 12, height: 12)
			Circle()
				.fill(up == false ? .black : .white)
				.stroke(marked.strokeColor, lineWidth: marked == nil ? 2 : 4)
				.frame(width: 32, height: 32)
			Circle()
				.fill(down.color)
				.stroke(.black, lineWidth: 2)
				.frame(width: 12, height: 12)
		}
		.padding(.horizontal, 3)
		.onTapGesture {
			var copy = self
			copy.marked = nextMark
		}
	}
}
