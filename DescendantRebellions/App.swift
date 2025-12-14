@_exported import SwiftUI

@main struct DescendantRebellionsApp: App {
	@State var root: Node.Model?
	@AppStorage("depth") var depth = 7
	@AppStorage("width") var width = 6

	func randomize() {
		root = .random(depth: depth, maxWidth: width)
	}

	var body: some Scene {
		WindowGroup {
			NavigationStack {
				ScrollView(.vertical) {
					if let root {
						Node(model: root, inherited: nil)
							.padding(40)
					}
				}
				.toolbar {
					HStack {
						Image(systemName: "arrow.up.and.down")
						Stepper("\(depth)", value: $depth, in: 1...9)
					}
					HStack {
						Image(systemName: "arrow.left.and.right")
						Stepper("\(width)", value: $width, in: 1...9)
					}
					Button(action: randomize) {
						Image(systemName: "dice")
					}
				}
			}
			.onAppear { randomize() }
			.onChange(of: depth) { randomize() }
			.onChange(of: width) { randomize() }
		}
	}
}

extension Node.Model {

	class func random(depth: Int, maxWidth: Int) -> Node.Model {
		let root = Node.Model()
		var currentGeneration = [root]
		for _ in 0..<depth {
			let childCount = Int.random(in: 1...maxWidth)
			let children = (0..<childCount).map { _ in Node.Model() }
			for child in children {
				currentGeneration.randomElement()!.children.append(child)
			}
			currentGeneration = children
		}
		return root
	}
}
