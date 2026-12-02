Class {
	#name : 'GolapNotepad',
	#superclass : 'SpPresenter',
	#instVars : [
		'sourceText',
		'preview',
		'clipList',
		'appendClipToNoteButton',
		'openClipButton',
		'editClipButton',
		'removeClipButton',
		'clipPreview',
		'notebook',
		'exportButton',
		'closeButton'
	],
	#category : 'Golap-UI-Project',
	#package : 'Golap-UI',
	#tag : 'Project'
}

{ #category : 'operations' }
GolapNotepad >> addClip: aGolapClip [

	self note addClip: aGolapClip.
	self updatePages
]

{ #category : 'operations' }
GolapNotepad >> appendClip: aGolapClip [

	self note appendClip: aGolapClip.
	self updatePages
]

{ #category : 'operations' }
GolapNotepad >> appendClipToNote [

	self selectedClip ifNotNil: [ :clip |
			self note basicAppendClip: clip.
			self updatePages ]
]

{ #category : 'layout' }
GolapNotepad >> clipsPage [

	^ SpBoxLayout newVertical
		  add: clipList;
		  add: clipPreview height: 400;
		  add: (SpBoxLayout newHorizontal
				   add: appendClipToNoteButton expand: true;
				   add: openClipButton expand: true;
				   add: editClipButton expand: true;
				   add: removeClipButton expand: true;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'initialization' }
GolapNotepad >> close [

	self window ifNotNil: #close
]

{ #category : 'layout' }
GolapNotepad >> defaultLayout [

	<script: 'self new open'>
	^ SpBoxLayout newHorizontal
		  add: notebook;
		  yourself
]

{ #category : 'operations' }
GolapNotepad >> editClip [

	self selectedClip ifNotNil: [ :clip | clip asPresenter openModal ]
]

{ #category : 'operations' }
GolapNotepad >> export [

	self alert: '未実装'
]

{ #category : 'initialization' }
GolapNotepad >> initializePresenters [

	super initializePresenters.
	sourceText := self newText
		              whenTextChangedDo: [ self sourceTextChanged ];
		              yourself.
	preview := self instantiate: GolapMicrodownPresenter.
	clipList := self newTable
		            beResizable;
		            addColumn: (SpStringTableColumn title: 'ID' evaluated: [ :clip | clip id ]) beNotSortable;
		            addColumn: (SpStringTableColumn title: 'キャプション' evaluated: [ :clip | clip caption ]) beNotSortable;
		            addColumn:
			            (SpStringTableColumn title: '作成時刻' evaluated: [ :clip | clip timestamp epiceaBrowsersAsString ]) beSortable;
		            whenSelectedItemChangedDo: [ self selectedClipChanged ];
		            yourself.
	appendClipToNoteButton := self newButton
		                          icon: (self iconNamed: #accept);
		                          label: 'ノートに追記';
		                          action: [ self appendClipToNote ];
		                          yourself.
	openClipButton := self newButton
		                  icon: (self iconNamed: #play);
		                  label: '開く';
		                  action: [ self openClip ];
		                  yourself.
	editClipButton := self newButton
		                  icon: (self iconNamed: #edit);
		                  label: '編集';
		                  action: [ self editClip ];
		                  yourself.
	removeClipButton := self newButton
		                    icon: (self iconNamed: #remove);
		                    label: '削除';
		                    action: [ self removeClip ];
		                    yourself.

	clipPreview := self newImage
		               autoScale: true;
		               yourself.
	notebook := self newNotebook
		            addPageTitle: 'プレビュー' provider: [
				            SpPresenter new
					            layout: self previewPage;
					            yourself ];
		            addPageTitle: '編集' provider: [ sourceText ];
		            addPageTitle: 'クリップ' provider: [
			            SpPresenter new
				            layout: self clipsPage;
				            yourself ];
		            whenSelectedPageChangedDo: [ self updatePages ];
		            yourself.
	exportButton := self newButton
		                label: 'エキスポート';
		                action: [ self export ];
		                yourself
]

{ #category : 'initialization' }
GolapNotepad >> initializeWindow: aSpWindowPresenter [

	super initializeWindow: aSpWindowPresenter.
	aSpWindowPresenter
		title: 'ノート';
		initialExtent: 600 @ self currentWorld extent y;
		initialPosition: 0 @ 20.
	aSpWindowPresenter whenOpenedDo: [ self updatePages ]
]

{ #category : 'accessing' }
GolapNotepad >> note [

	^ GolapNote current
]

{ #category : 'operations' }
GolapNotepad >> openClip [

	self selectedClip ifNotNil: [ :clip | clip open ]
]

{ #category : 'layout' }
GolapNotepad >> previewPage [

	^ SpBoxLayout newVertical
		  add: preview;
		  add: exportButton expand: false;
		  yourself
]

{ #category : 'operations' }
GolapNotepad >> removeClip [

	self selectedClip ifNotNil: [ :clip |
			self note removeClip: clip.
			self updatePages ]
]

{ #category : 'operations' }
GolapNotepad >> save [

	self alert: '未実装'
]

{ #category : 'accessing' }
GolapNotepad >> selectClip: aGolapClip [

	(clipList items includes: aGolapClip) ifTrue: [ clipList selectItem: aGolapClip ]
]

{ #category : 'operations' }
GolapNotepad >> selectedClip [

	^ clipList selectedItem
]

{ #category : 'updating' }
GolapNotepad >> selectedClipChanged [

	self
		updateClipsPageButtons;
		updateClipPreview
]

{ #category : 'updating' }
GolapNotepad >> sourceTextChanged [

	self note string: sourceText text
]

{ #category : 'updating' }
GolapNotepad >> updateClipList [

	| selection |
	selection := self selectedClip.
	clipList items: self note clips.
	self selectClip: selection
]

{ #category : 'updating' }
GolapNotepad >> updateClipPreview [

	clipPreview image: (self selectedClip ifNotNil: [ :clip | clip image ])
]

{ #category : 'updating' }
GolapNotepad >> updateClipsPageButtons [

	| selected |
	selected := self selectedClip notNil.
	appendClipToNoteButton enabled: selected.
	openClipButton enabled: selected.
	editClipButton enabled: selected.
	removeClipButton enabled: selected
]

{ #category : 'updating' }
GolapNotepad >> updatePages [

	sourceText isDisplayed ifTrue: [ self updateSourceText ].
	preview isDisplayed ifTrue: [ self updatePreview ].
	clipList isDisplayed ifTrue: [ self updateClipList ].
	clipPreview isDisplayed ifTrue: [ self updateClipPreview ]
]

{ #category : 'updating' }
GolapNotepad >> updatePreview [

	preview documentFromString: self note string.
	preview withAdapterDo: [ :a | a widgetDo: [ :w | w scrollToEndOfText ] ]
]

{ #category : 'updating' }
GolapNotepad >> updateSourceText [

	| newSource |
	(newSource := self note string) ~= sourceText text ifTrue: [
			sourceText text: newSource.
			sourceText withAdapterDo: [ :a | a widgetDo: [ :w | w scrollToEndOfText ] ] ]
]
