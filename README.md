# Descendant Rebellions

Every family has secrets, often spanning generations. But different generations have different ideas about what must remain hidden and what should be revealed.

An ancestor marks something red — *this shall not be spoken of* — and the silence cascades down through the generations.

But descendants can rebel. A single green mark — *no, this story deserves to be told* — and the light ripples back up through the family tree.

Family lineages come in all shapes and sizes:

<p align="center">
<img src="screenshots/random-tree-1.png" width="24%">
<img src="screenshots/random-tree-2.png" width="24%">
<img src="screenshots/random-tree-3.png" width="24%">
<img src="screenshots/random-tree-4.png" width="24%">
</p>

Tap the dice to generate a new family tree. Tap any node to mark it. Watch secrets and revelations ripple through the generations.

<p align="center">
<img src="screenshots/story-ch-1.png" width="24%">
<img src="screenshots/story-ch-2.png" width="24%">
<img src="screenshots/story-ch-3.png" width="24%">
<img src="screenshots/story-ch-4.png" width="24%">
</p>

## Legend:

**Large circle fill colour:**\
⚫ hidden\
⚪ revealed

**Large circle stroke colour:**\
⚫ unmarked\
🔴 marked hidden\
🟢 marked revealed

**Small circle on top:**\
⚪ not rebelling\
🔴 rebels to hide\
🟢 rebels to reveal

**Small circle at the bottom:**\
⚪ bestows nothing\
🔴 bestows secret\
🟢 bestows rebellion

## The Algorithm

The entire content of **Node.swift:**

```swift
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
```

`down` flows from ancestors. `up` bubbles from descendants. Green wins — a single rebel can illuminate an entire lineage.

## Building

Open in Xcode, select your development team in Signing & Capabilities, and run.
