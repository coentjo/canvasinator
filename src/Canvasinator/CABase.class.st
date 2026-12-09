Class {
	#name : 'CABase',
	#superclass : 'Object',
	#category : 'Canvasinator-Objects',
	#package : 'Canvasinator',
	#tag : 'Objects'
}

{ #category : 'as yet unclassified' }
CABase class >> fontysWeekCode [
	| wkNr wkNrIn2digits |
	wkNr := CABase fontysWeekNummer asString.
	wkNrIn2digits := wkNr size < 2 ifTrue: ['0',wkNr] ifFalse: [wkNr].
	^ 'wk' , wkNrIn2digits
]

{ #category : 'as yet unclassified' }
CABase class >> fontysWeekNummer [
	^ 14
]

{ #category : 'as yet unclassified' }
CABase >> canvasApiBaseUrl [
	^ self canvasBaseUrl, '/courses/'
]

{ #category : 'as yet unclassified' }
CABase >> canvasBaseUrl [
	^ 'https://fontysict.instructure.com'
]

{ #category : 'as yet unclassified' }
CABase >> contextNameLong [
	^ self contextName
]

{ #category : 'as yet unclassified' }
CABase >> contextNameRoped [
	^ self contextName asRopedText background: Color lightBlue
]

{ #category : 'as yet unclassified' }
CABase >> currentDayNumber [
	^ Date today weekdayIndex - 1
]

{ #category : 'as yet unclassified' }
CABase >> currentDayStringCode [
	^ 'd0' , self currentDayNumber asString
]

{ #category : 'as yet unclassified' }
CABase >> fontysWeekCode [
	^ 'wk' , CABase fontysWeekNummer asString
]

{ #category : 'as yet unclassified' }
CABase >> gtActionPortflowFor: anAction [
	<gtAction>

	^ anAction button
		  icon: BrGlamorousVectorIcons hamburger;
		  priority: 55;
		  tooltip: 'Open Portflow';
		  action: [ WebBrowser openOn: self canvasBaseUrl,'/accounts/1/external_tools/23360?launch_type=global_navigation&toolId=portfolio-23360' ].

]

{ #category : 'as yet unclassified' }
CABase >> gtActionStuBruFor: anAction [
	<gtAction>

	^ anAction button
		  icon: BrGlamorousVectorIcons playinspect;
		  tooltip: 'Studio Brussel';
		  action: [ WebBrowser openOn: 'https://www.youtube.com/watch?v=lCvRP8FhJlI' ]
]

{ #category : 'as yet unclassified' }
CABase >> gtActionWorkMusicFor: anAction [
	<gtAction>

	^ anAction button
		  icon: BrGlamorousVectorIcons play;
		  tooltip: 'Persian';
		  action: [ WebBrowser openOn: 'https://www.youtube.com/watch?v=lCvRP8FhJlI' ]
]
