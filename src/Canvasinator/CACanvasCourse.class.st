Class {
	#name : 'CACanvasCourse',
	#superclass : 'CABase',
	#instVars : [
		'rawData',
		'token',
		'courseId',
		'fromSnippet',
		'contextName'
	],
	#category : 'Canvasinator',
	#package : 'Canvasinator'
}

{ #category : 'accessing' }
CACanvasCourse class >> courseId: aCourseId fromSnippet: aSnippet [ 
	^ self new
		courseId: aCourseId;
		fromSnippet: aSnippet;
		loadCourseInfo;
		yourself
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> allLepiterPages [
	^ self lepDatabase pages
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> announcements [
	"remark: limited nr of people (?per_page=110)"

	"courseId := 15575 asString."
	"example: ""https://fhict.instructure.com/courses/15575/users"

	| reply rawDatax|
	reply := ZnClient new
			url: 'https://fhict.instructure.com/' , 'api/v1/' 
				, 'courses/' , self id asString
				, '/announcement';
			headerAt: 'Authorization' put: ' Bearer ' , self token;
			get.
	rawDatax := "STON fromString:" reply.
	^ rawDatax "collect: [ :each | CACanvasPerson on: each ]"
	
]

{ #category : 'accessing' }
CACanvasCourse >> assignmentWithId: assignmentId [
	| reply dictionary url |
	url := 'https://fhict.instructure.com/api/v1/courses/' , self id
			, '/assignments/', assignmentId asString.	"<- show srubric definitions"
	reply := ZnClient new
			url: url;
			headerAt: 'Authorization' put: ' Bearer ' , token;
			get.
	dictionary := STON fromString: reply.
	^ CACanvasAssignment new rawData: dictionary
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> assignments [
	"remark: limited nr (?per_page=110)"
	| reply rawDatax|
	reply := ZnClient new
			url: self canvasBaseUrl,'/' , 'api/v1/' 
				, 'courses/' , self id asString
				, '/assignments';
			headerAt: 'Authorization' put: ' Bearer ' , self token;
			get.
	rawDatax := STON fromString: reply.
	^ rawDatax collect: [ :each | CACanvasAssignment on: each ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> assignments2 [
	"remark: limited nr (?per_page=110)"
	| reply|
	reply := ZnClient new
			url: 'https://fhict.instructure.com/' , 'api/v1/' 
				, 'courses/' , self id asString
				, '/rubrics/_1178?include=assessments&style=full';
			headerAt: 'Authorization' put: ' Bearer ' , self token;
			get.
		^ reply
			"
	rawDatax := STON fromString: reply.
	^ rawDatax collect: [ :each | CACanvasAssignment on: each ]"
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> contextName [
	^ contextName
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> contextName: aString [
	contextName := aString
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> contextNameLong [
	^ self contextName
"	^ parent ifNil: [''] ifNotNil: [parent contextName]""Course has no parent yet"
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> courseId [
	^ courseId
]

{ #category : 'accessing' }
CACanvasCourse >> courseId: aCourseId [ 
	courseId := aCourseId asString
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> course_code [
	^ rawData at: 'course_code' ifAbsent: '-?-?-'
]

{ #category : 'accessing' }
CACanvasCourse >> fromSnippet: thisSnippet [ 
	"store snippet for now, although at this moment I only need the database, which I can get from this snippet"
	fromSnippet := thisSnippet
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtActionFeedpulseFor: anAction [
	<gtAction>
	^ anAction button
		icon: BrGlamorousVectorIcons signal;
		priority: 62;
		tooltip: 'FP';
		action: [
				Clipboard clipboardText: 'wk08 - Coen'.
				WebBrowser
					openOn: self canvasBaseUrl ,'/courses/' , courseId asString , '/external_tools/1067' ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtActionGradesFor: anAction [
	<gtAction>
	^ anAction button
		icon: BrGlamorousVectorIcons performance;
		priority: 58;
		tooltip: 'Grades';
		action: [ WebBrowser openOn: self canvasBaseUrl ,'/courses/', courseId asString , '/gradebook' ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtAsignments2For: aView [
	<gtView>
	"GET /api/v1/courses/:course_id/rubrics/:rubric_id?include=assessments&style=full"
	^ aView columnedList
		title: 'Assignments2';
		priority: 15;
		items: (self assignments2 "sort: [ :a :b | a due_at <= b due_at ]");
		column: 'x' text: [ :each | each  ]
"		column: 'date' text: [ :each | each dueRoped] width: 80;
		column: 'name' text: [ :each | each name asRopedText foreground: each dueDateColor ];
		column: 'obj' text: [ :each | [each asString asRopedText foreground: each dueDateColor ] onErrorDo: ['_'] ]"
		.
		
		
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtAsignmentsFor: aView [
	<gtView>
	"GET /api/v1/courses/:course_id/rubrics/:rubric_id?include=assessments&style=full"
	^ aView columnedList
		title: 'Assignments';
		priority: 13;
		items: (self assignments sort: [ :a :b | a due_at <= b due_at ]);
		column: 'date' text: [ :each | each dueRoped] width: 80;
		column: 'name' text: [ :each | each name asRopedText foreground: each dueDateColor ];
		column: 'published' text: [ :each | each published asString asRopedText foreground: (each published ifTrue: [Color brown] ifFalse: [Color veryVeryLightGray]) ] width: 70;
		column: 'obj' text: [ :each | [each asString asRopedText foreground: each dueDateColor ] onErrorDo: ['_'] ].
		
		
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtLiveFor: aView [
	<gtView>
	| msgs |
	msgs := OrderedCollection new.
	self incompletenessCheck: (self contextName isNil) addMsg: 'When creating this CACanvasCourse use ">>contextName:"' to: msgs.
	self incompletenessCheck: (fromSnippet isNil) addMsg: 'When creating this CACanvasCourse use ">>fromSnippet:"' to: msgs.
	msgs addAll: ({'always'.
			'    remember'.
			'        you are unique'.
			'          ...just like everybody else' asRopedText} collect: [ :each | each asRopedText background: Color yellow]).

	^ aView columnedList
		title: 'Live';
		priority: 5;
		items: msgs;
		column: 'x' text: [ :s | s ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtModulesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Modules';
		priority: 17;
		items: self modules;
		column: 'pos' text: [ :each | each position ] width: 40;
		column: 'module'
			text: [ :each | 
				each asRopedText
					foreground: (each published ifTrue: [ Color orange ] ifFalse: [ Color lightGray ]) ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtPagesFor: aView [
	<gtView>
	| counter allPages studentPages |
	counter := 0.
	allPages := self allLepiterPages.
	studentPages := allPages select: [ :each | each title matchesRegexIgnoringCase: '.*', '202608nj','.*', contextName,'.*', '\.I\d\d\d', '.*' ].
	^ aView columnedList
		title: 'Pages';
		priority: 11;
		items: studentPages sorted
	"
	^ aView columnedList
		title: 'Pages';
		priority: 10;
		items: self people;
		column: 'nr'
			text: [ :eachItem :eachIndex | eachIndex asRopedText foreground: Color gray ]
			width: 35;
		column: 'name'
			text: [ :each | each sortByThisUsing: allPages ]
			width: 200;
		column: 'page'
			text: [ :each | 
				allPages
					detect: [ :page | page title matchesRegex: '202608nj','.*' , each iAccountNumber , '.*' ]
					ifNone: [ each iAccountNumber asRopedText foreground: Color gray ] ];
		send: [ :each | each value ]"
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtPeopleFor: aView [
	<gtView>
	| counter allPages |
	counter := 0.
	allPages := self allLepiterPages.
	^ aView columnedList
		title: 'People';
		priority: 8;
		items: self people;
		column: 'nr'
			text: [ :eachItem :eachIndex | eachIndex asRopedText foreground: Color gray ]
			width: 35;
		column: 'name'
			text: [ :each | each sortByThisUsing: allPages ]
			width: 200;
		column: 'page'
			text: [ :each | 
				allPages
					detect: [ :page | page title matchesRegex: '202608nj','.*' , each iAccountNumber , '.*' ]
					ifNone: [ each iAccountNumber asRopedText foreground: Color gray ] ];
		send: [ :each | each value ];
		actionButtonLabel: 'att'
			tooltip: 'attendance'
			action: [ :aButton | 
				WebBrowser
					openOn: self canvasBaseUrl , '/courses/' , courseId asString , '/external_tools/1663' ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtPeopleSelectedFor: aView [
	<gtView>
	| counter allPages iAccountNrs |
	counter := 0.
	allPages := self allLepiterPages.
	iAccountNrs := self iAccountNrsFromPageTitles: allPages.
	^ aView columnedList
		title: 'Selected';
		priority: 9;
		items: self selectedPeopleWithPage;
		column: 'nr'
			text: [ :eachItem :eachIndex | eachIndex asRopedText foreground: Color gray ]
			width: 35;
		column: 'name'
			text: [ :each | each sortByThisUsing: allPages ]
			width: 200;
		column: 'page'
			text: [ :each | 
				allPages
					detect: [ :page | page title matchesRegex: '.*' , each iAccountNumber , '.*' ]
					ifNone: [ each iAccountNumber asRopedText foreground: Color gray ] ];
		send: [ :each | each value ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> gtPortflowEvaluationsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Grow';
		priority: 12;
		items: ((self portflowAssignments 	) sort: [ :a :b | a due_at <= b due_at ]);
		column: 'date' text: [ :each | each dueRoped] width: 80;
		column: 'name' text: [ :each | each name asRopedText foreground: each dueDateColor ];
		column: 'obj' text: [ :each | [each asString asRopedText foreground: each dueDateColor ] onErrorDo: ['_'] ].
		
		
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> iAccountNrFromPageTitle: aPage [
	| allTitleParts |
	allTitleParts := aPage
			collect: [ :page | page title asLowercase splitOn: $. ].
	^ allTitleParts
		select: [ :part | 
			(part size = 7 and: [ part beginsWith: 'i' caseSensitive: false ])
				and: [ part = ('i' , part allButFirst asInteger asString) ] ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> iAccountNrsFromPageTitles: allPages [
	| allTitleParts |
	allTitleParts := allPages
			flatCollect: [ :page | page title asLowercase splitOn: $. ]
			as: Set.
	^ allTitleParts
		select: [ :part | 
			(part size = 7 and: [ part beginsWith: 'i' caseSensitive: false ])
				and: [ part = ('i' , part allButFirst asInteger asString) ] ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> id [
	^ courseId asString
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> incompletenessCheck: aBool addMsg: aString to: msgs [ 
	aBool ifTrue: [msgs add: (aString asRopedText background: Color orange)]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> lepDatabase [
	^ fromSnippet database
]

{ #category : 'accessing' }
CACanvasCourse >> loadCourseInfo [
	| reply |
	reply := ZnClient new 
	url: self canvasBaseUrl, '/api/v1/courses/', courseId;
	headerAt: 'Authorization' put: ' Bearer ', self token;
	get. 
	rawData := STON fromString: reply.

]

{ #category : 'as yet unclassified' }
CACanvasCourse >> modules [
	"remark: limited nr (?per_page=110)"
	| reply rawDatax|
	reply := ZnClient new
			url: self canvasBaseUrl , '/api/v1/' 
				, 'courses/' , self id asString
				, '/modules';
			headerAt: 'Authorization' put: ' Bearer ' , self token;
			get.
	rawDatax := STON fromString: reply.
	^ rawDatax collect: [ :each | CACanvasModule on: each withParent: self ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> pageFileReference: page [ 
	^ self lepDatabase pageFileReference: page
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> pageFor: anIAccountNr [
	self lepDatabase pages detect: [ :p | p title asString startsWith: anIAccountNr ] ifNone: [ '-' ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> people [
	| people atTheEnd index |
	Cursor wait
		showWhile: [ people := OrderedCollection new.
			atTheEnd := false.
			index := 1.
			[ atTheEnd ]
				whileFalse: [ | newBatch |
					newBatch := self people: index.
					people addAll: newBatch.
					index := index + 1.
					atTheEnd := newBatch size = 0 ] ].
	^ people
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> people: aPageNr [
	"remark: limited nr of people (?per_page=110)"

	"courseId := 15575 asString."

	"example: ""https://fontysict.instructure.com/courses/15575/users"

	| reply rawDatax nrPerPage all |
	nrPerPage := 100 asString.
	reply := ZnClient new
			url: self canvasBaseUrl , '/api/v1/' , 'courses/' , self id asString
					, '/users?per_page=' , nrPerPage , '&page=' , aPageNr asString;
			headerAt: 'Authorization' put: ' Bearer ' , self token;
			get.
	rawDatax := STON fromString: reply.
	all := rawDatax collect: [ :each | CACanvasPerson on: each withParent: self ].
	^ all reject: [ :each | each isTeacher ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> portflowAssignments [
	^ self assignments
		select: [ :each | 
			1
				= (each name
						findString: 'portf'
						startingAt: 1
						caseSensitive: false) ]
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> printOn: aStream [
	aStream
		nextPutAll: 'Canvas Course: ';
		nextPutAll: self course_code;
		cr;
		nextPutAll: 'id: ';
		nextPutAll: self id
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> published [
	^ rawData at: 'published'
]

{ #category : 'accessing' }
CACanvasCourse >> rawData: dictionary [
	rawData := dictionary
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> selectedPeopleWithPage [
	^ self people
]

{ #category : 'as yet unclassified' }
CACanvasCourse >> token [

| canvasTokenFile |
canvasTokenFile := (FileLocator home / 'tokens' / 'token_canvas.txt').
"canvasTokenFile := '~/token_canvas.txt' asFileReference."
^ canvasTokenFile
	ifExists: [ canvasTokenFile contents.
]
	ifAbsent: [ self inform: 'Canvas token needed...'; halt ]
]

{ #category : 'accessing' }
CACanvasCourse >> token: aToken [ 
	token := aToken
]
