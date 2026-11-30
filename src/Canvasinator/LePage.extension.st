Extension { #name : 'LePage' }

{ #category : '*canvasinator' }
LePage >> <= anotherPage [
	^ self title <= anotherPage title
]

{ #category : '*canvasinator' }
LePage >> contextNameRoped [
	| triggerWords colors |
	triggerWords := { 'todo' . 'ongoing' }.
	colors := { Color orange . Color white. Color red . Color lightGray }.
	triggerWords doWithIndex: [ :word :index | 
		(self title matchesRegexIgnoringCase: '.*', word,'.*')
			ifTrue: [ ^ word asRopedText background: (colors at: index) ] ].
	^ '-' asRopedText background: Color veryLightGray lighter
]

{ #category : '*canvasinator' }
LePage >> isCurrentWeek [
	^ self isRelativeWeek: 0
]

{ #category : '*canvasinator' }
LePage >> isRelativeWeek: anInteger [ 
	"Current week is 0, next is 1, previous is -1, ..."
]

{ #category : '*canvasinator' }
LePage >> isTodo [
	^ self title matchesRegexIgnoringCase: '.*todo.*'

]

{ #category : '*canvasinator' }
LePage >> sortingIndex [
	^ self printString
]
