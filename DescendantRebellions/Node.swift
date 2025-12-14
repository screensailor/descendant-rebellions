struct Node: Visualised {

	@Observable class Model {
		var marked: Bool?
		var children: [Model] = []
	}

	var model: Model
	var inherited: Bool?

	var children: [Node] {
		model.children.map { Node(model: $0, inherited: down) }
	}

	var down: Bool? {
		model.marked ?? inherited
	}
	
	var up: Bool? {
		(down ?? true) || children.contains{ $0.up == true }
	}
}
