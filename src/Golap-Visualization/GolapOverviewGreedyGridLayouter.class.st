Class {
	#name : 'GolapOverviewGreedyGridLayouter',
	#superclass : 'Object',
	#instVars : [
		'nodes'
	],
	#category : 'Golap-Visualization-Overview',
	#package : 'Golap-Visualization',
	#tag : 'Overview'
}

{ #category : 'operations' }
GolapOverviewGreedyGridLayouter class >> layoutNodes: aCollectionOfGolapNode edges: aCollectionOfGolapEdge model: aGolapModel [

	^ self new layoutNodes: aCollectionOfGolapNode edges: aCollectionOfGolapEdge model: aGolapModel
]

{ #category : 'private' }
GolapOverviewGreedyGridLayouter >> createIsland: edges waitingEdgesInto: waitingEdges [

	| nodeX nodeY occupiedPoints waitingNodes agenda |
	waitingNodes := Set new.
	nodeX := IdentityDictionary new.
	nodeY := IdentityDictionary new.
	occupiedPoints := Set new.
	agenda := edges asOrderedCollection.
	[ :edge |
		nodeX at: edge node1 put: 0.
		nodeY at: edge node1 put: 0 ] value: edges first.
	[ agenda notEmpty ] whileTrue: [
			| edge node1 node2 x1 x2 |
			edge := agenda removeFirst.
			node1 := edge node1.
			node2 := edge node2.
			x1 := nodeX at: node1 ifAbsent: [ nil ].
			x2 := nodeX at: node2 ifAbsent: [ nil ].
			(x1 notNil or: [ x2 notNil ])
				ifTrue: [
						(x1 isNil or: [ x2 isNil ]) ifTrue: [
								x1
									ifNotNil: [
											| p |
											p := self findNearby: x1 @ (nodeY at: node1) except: occupiedPoints.
											occupiedPoints add: p.
											nodeX at: node2 put: p x.
											nodeY at: node2 put: p y ]
									ifNil: [
											| p |
											p := self findNearby: x2 @ (nodeY at: node2) except: occupiedPoints.
											occupiedPoints add: p.
											nodeX at: node1 put: p x.
											nodeY at: node1 put: p y ].
								((waitingNodes includes: node1) or: [ waitingNodes includes: node2 ]) ifTrue: [
										| connectedEdges |
										connectedEdges := OrderedCollection new: agenda size + waitingEdges size.
										waitingEdges removeAllSuchThat: [ :e |
												(e node1 == node1 or: [ e node1 == node2 or: [ e node2 == node1 or: [ e node2 == node2 ] ] ]) and: [
														connectedEdges add: e.
														true ] ].
										waitingNodes := Set new: waitingEdges size * 2.
										waitingEdges do: [ :e |
												waitingNodes
													add: e node1;
													add: e node2 ].
										agenda := connectedEdges
											          addAll: agenda;
											          yourself ] ] ]
				ifFalse: [
						waitingEdges add: edge.
						waitingNodes
							add: node1;
							add: node2 ] ].
	^ {
		  nodeX.
		  nodeY }
]

{ #category : 'private' }
GolapOverviewGreedyGridLayouter >> findNearby: aPoint except: aSetOfPoint [

	self pointsAround: aPoint do: [ :point | (aSetOfPoint includes: point) ifFalse: [ ^ point ] ]
]

{ #category : 'operations' }
GolapOverviewGreedyGridLayouter >> layoutNodes: aCollectionOfGolapNode edges: aCollectionOfGolapEdge model: aGolapModel [

	| edges clusters |
	aCollectionOfGolapNode ifEmpty: [ ^ Dictionary new ].
	aCollectionOfGolapEdge ifEmpty: [ ^ Dictionary new ].
	nodes := aCollectionOfGolapNode asIdentitySet.
	edges := aCollectionOfGolapEdge sorted: [ :edge | aGolapModel valueAtEdge: edge ] descending.
	clusters := OrderedCollection new.
	[ edges notEmpty ] whileTrue: [
			| waitingEdges |
			waitingEdges := OrderedCollection new: edges size.
			clusters add: (self createIsland: edges waitingEdgesInto: waitingEdges).
			edges := waitingEdges ].
	^ self positionsFromClusters: clusters
]

{ #category : 'private' }
GolapOverviewGreedyGridLayouter >> pointsAround: aPoint do: aBlock [

	| d x0 y0 |
	d := 1.
	x0 := aPoint x.
	y0 := aPoint y.
	[
		| d2 d3 |
		d2 := d squared.
		d3 := (d - 1) squared.
		0 to: d do: [ :x |
				| y2 |
				y2 := d2 - x squared.
				y2 >= 0 ifTrue: [
						| y3 |
						y3 := d3 - x squared max: 0.
						y3 sqrt floor to: y2 sqrt ceiling do: [ :y |
								aBlock
									value: x0 + x @ (y0 + y);
									value: x0 + x @ (y0 - y);
									value: x0 - x @ (y0 + y);
									value: x0 - x @ (y0 - y) ] ] ].
		d := d + 1 ] repeat
]

{ #category : 'private' }
GolapOverviewGreedyGridLayouter >> positionsFromClusters: anOrderedCollection [

	| maxX maxY nodePositions |
	maxX := 0.
	maxY := 0.
	nodePositions := Dictionary new.
	(anOrderedCollection sorted: [ :cluster | cluster first size ] ascending) do: [ :cluster |
			| clusterNodeX clusterNodeY clusterMinX clusterMinY clusterMaxX clusterMaxY clusterWidth clusterHeight |
			clusterNodeX := cluster first.
			clusterNodeY := cluster second.
			clusterMinX := clusterNodeX values min.
			clusterMaxX := clusterNodeX values max.
			clusterMinY := clusterNodeY values min.
			clusterMaxY := clusterNodeY values max.
			clusterWidth := clusterMaxX - clusterMinX.
			clusterHeight := clusterMaxY - clusterMinY.
			maxX + clusterWidth >= (maxY + clusterHeight)
				ifTrue: [ "horizontal"
						clusterNodeX keysDo: [ :node |
							nodePositions at: node id put: maxX + 1 + (clusterNodeX at: node) - clusterMinX @ ((clusterNodeY at: node) - clusterMinY) ].
						maxX := maxX + clusterWidth + 1.
						maxY := maxY max: clusterHeight ]
				ifFalse: [ "vertical"
						clusterNodeX keysDo: [ :node |
							nodePositions at: node id put: (clusterNodeX at: node) - clusterMinX @ (maxY + 1 + (clusterNodeY at: node) - clusterMinY) ].
						maxX := maxX max: clusterWidth.
						maxY := maxY + clusterHeight + 1 ] ].
	^ nodePositions
]
