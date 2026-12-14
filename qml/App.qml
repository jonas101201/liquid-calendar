import QtQuick.Shapes
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import "Theme.js" as Theme
import "Calendar.js" as Cal

ApplicationWindow {
    id:win
    objectName:"plannerWindow"
    visible:true
    width:1280; height:860
    minimumWidth:980; minimumHeight:planner.widgetCompatible?680:780
    title:"Lyven Calendar — "+planner.version
    color:uiColors.backgroundStart
    property bool trayAvailable:false
    readonly property bool calendarVisible:planner.view==="month"||planner.view==="week"
    property string calendarPresentation:"today"
    property bool filtersExpanded:false
    readonly property int filterCount:Number(planner.category>=0)+Number(planner.priorityFilter>=0)+Number(planner.projectFilter!=="*")+Number(planner.planningFilter!=="all")
    readonly property string presentationKey:planner.view
    function animateView() {
        // Retarget rapid navigation from the current frame instead of flashing back.
        var interrupted=viewArrival.running;
        viewArrival.stop();
        if(!interrupted){workspace.opacity=.65;workspaceShift.y=6;}
        viewArrival.start();
    }
    onPresentationKeyChanged:if(motionEnabled)animateView()
    onMotionEnabledChanged:if(!motionEnabled){viewArrival.stop();workspace.opacity=1;workspaceShift.y=0;}
    readonly property bool motionEnabled:planner.animationsEnabled
    SystemPalette {id:systemPalette}
    readonly property bool systemLight:(.2126*systemPalette.window.r+.7152*systemPalette.window.g+.0722*systemPalette.window.b)>.5
    readonly property bool light:planner.theme==="light"||(planner.theme==="auto"&&systemLight)
    readonly property color tint:planner.accentColor
    readonly property var uiColors:Theme.palette(light,tint)
    readonly property color ink:uiColors.ink
    readonly property color muted:uiColors.muted
    readonly property color panel:uiColors.panel
    readonly property color field:uiColors.field
    readonly property color line:uiColors.line
    readonly property bool neutral:tint.hslSaturation===0
    readonly property color accent:neutral?ink:light?Qt.darker(planner.accentColor,2.8):planner.accentColor
    readonly property color accentFill:neutral?ink:light?Qt.darker(planner.accentColor,1.9):planner.accentColor
    property real opacityPreview:-1
    readonly property bool appearanceAdjusting:appearanceOpacity.pressed
    readonly property real surfaceOpacity:Math.max(light?.72:.60,opacityPreview>=0?opacityPreview:planner.glassOpacity)
    function flushAppearance() {
        appearanceSave.stop();
        if(opacityPreview<0)return;
        planner.setAppearance(planner.accentColor,opacityPreview);
        opacityPreview=-1;
    }
    Timer {id:appearanceSave;interval:180;repeat:false;onTriggered:win.flushAppearance()}
    readonly property color danger:neutral?ink:light?"#ad2850":"#ffabc6"
    property var planningTask:null
    property var suggestedSlots:[]
    property string exportKind:"json"
    property string slotDate:""
    property string slotError:""
    property var expandedChecklists:({})
    function checklistKey(record){return (record.event.seriesId||record.id)+"|"+(record.event.originalDate||record.occurrenceDate||"");}
    property date clockNow:new Date()
    Timer {interval:60000;running:true;repeat:true;onTriggered:win.clockNow=new Date()}
    // A hidden view must not request or marshal its Python records.
    readonly property var dayRows: planner.view === "today" ? planner.dayItems : []
    readonly property var openTasks: planner.view === "today" ? planner.tasks : []
    readonly property var nextAppointment: {
        var now=Qt.formatDateTime(clockNow,"yyyy-MM-dd");
        var time=Qt.formatDateTime(clockNow,"HH:mm");
        var items=win.dayRows.filter(function(e){return !e.allDay&&!(e.task&&e.done)&&(planner.selected!==now||e.time>=time);});
        return items.length?items[0]:null;
    }
    property bool quitAfterImport:false
    function requestQuit() {
        if(planner.importBusy){quitAfterImport=true;planner.cancelImport();return;}
        win.flushAppearance();Qt.quit();
    }
    onClosing:function(close) {if(planner.importBusy){close.accepted=false;win.requestQuit();return;}win.flushAppearance();if(trayAvailable&&planner.remindersEnabled){close.accepted=false;win.hide();}else Qt.quit();}

    component Action: Button {
        id:button
        enabled:!planner.importBusy
        property bool primary:false
        property bool navigation:false
        property bool floatingSelection:false
        property color textColor:win.ink
        property string shortcutHint:""
        ToolTip.visible:hovered&&shortcutHint.length>0
        ToolTip.delay:600
        ToolTip.text:text+" · "+shortcutHint
        leftPadding:10;rightPadding:10;topPadding:6;bottomPadding:6
        implicitHeight:38
        implicitWidth:Math.max(38,contentItem.implicitWidth+22)
        contentItem:Text {text:button.text; textFormat:Text.PlainText; color:button.primary&&!button.navigation?(win.light?"#ffffff":"#181818"):button.textColor; opacity:button.enabled?1:.45; font.pixelSize:button.text==="+"||button.text==="‹"||button.text==="›"?22:14; font.weight:button.primary?Font.DemiBold:Font.Medium; horizontalAlignment:button.navigation?Text.AlignLeft:Text.AlignHCenter;leftPadding:button.navigation?6:0;verticalAlignment:Text.AlignVCenter;elide:Text.ElideRight}
        scale:button.down&&win.motionEnabled?.97:1
        Behavior on scale {enabled:win.motionEnabled;NumberAnimation {duration:180;easing.type:Easing.OutCubic}}
        background:LiquidSurface {
            light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting
            highlight:button.hovered?1:0
            radius:8
            color:button.floatingSelection?"transparent":button.primary?(button.navigation?(Qt.rgba(win.accent.r,win.accent.g,win.accent.b,.14)):(win.accentFill)):button.hovered?(win.light?"#10000000":"#10ffffff"):"transparent"
            border.width:button.visualFocus?2:0
            border.color:button.activeFocus?win.accent:Qt.rgba(win.accent.r,win.accent.g,win.accent.b,.4)
            Rectangle {visible:button.navigation&&button.primary&&!button.floatingSelection;x:0;anchors.verticalCenter:parent.verticalCenter;width:3;height:16;radius:1;color:win.accent}
        }
    }
    component ThemeChoice: Button {
        id:choice
        required property string themeId
        required property string caption
        readonly property bool previewLight:themeId==="auto"?win.systemLight:themeId==="light"
        readonly property var previewColors:Theme.palette(previewLight,win.tint)
        readonly property color previewInk:previewColors.ink
        implicitWidth:190;implicitHeight:158;padding:12
        checkable:true;checked:planner.theme===themeId
        Accessible.name:text+" · "+caption
        onClicked:planner.setTheme(themeId)
        scale:down&&win.motionEnabled?.98:1
        Behavior on scale {enabled:win.motionEnabled;NumberAnimation {duration:180;easing.type:Easing.OutCubic}}
        background:LiquidSurface {
            light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;glassOpacity:win.surfaceOpacity;radius:18
            highlight:choice.hovered?.7:0
            border.width:choice.checked||choice.activeFocus?2:1
            border.color:choice.checked||choice.activeFocus?win.accent:win.line
        }
        contentItem:Column {
            spacing:8
            Rectangle {
                width:parent.width;height:66;radius:10;clip:true
                border.color:choice.previewColors.line
                gradient:Gradient {
                    GradientStop {position:0;color:choice.previewColors.backgroundStart}
                    GradientStop {position:1;color:choice.previewColors.backgroundEnd}
                }
                Rectangle {
                    x:7;y:7;width:parent.width*.23;height:52;radius:6
                    color:Qt.rgba(win.tint.r,win.tint.g,win.tint.b,choice.previewLight?.12:.16)
                    Column {anchors.fill:parent;anchors.margins:6;spacing:6
                        Repeater {model:3;Rectangle {required property int index;width:parent.width;height:3;radius:1.5;color:choice.previewInk;opacity:index===1?.65:.25}}
                    }
                }
                Rectangle {
                    x:parent.width*.31;y:10;width:parent.width*.62;height:46;radius:6
                    color:choice.previewColors.panel
                    border.color:choice.previewColors.line
                    Rectangle {x:7;y:8;width:parent.width*.55;height:4;radius:2;color:choice.previewInk;opacity:.55}
                    Rectangle {x:7;y:19;width:parent.width-14;height:17;radius:4;color:planner.accentColor;opacity:choice.previewLight?.6:.35}
                }
            }
            Row {
                width:parent.width;spacing:4
                Label {width:parent.width-24;text:choice.text;color:win.ink;font.pixelSize:14;font.bold:true;elide:Text.ElideRight}
                Label {width:20;text:choice.checked?"✓":"";color:win.accent;font.pixelSize:15;horizontalAlignment:Text.AlignRight}
            }
            Label {width:parent.width;text:choice.caption;color:win.muted;font.pixelSize:13;wrapMode:Text.Wrap;maximumLineCount:2;elide:Text.ElideRight}
        }
    }
    component Surface: LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;glassOpacity:win.surfaceOpacity}
    component Field: TextField {
        color:win.ink;placeholderTextColor:win.muted;selectionColor:planner.accentColor;selectedTextColor:"#062333"
        font.pixelSize:13;padding:11;implicitHeight:40;selectByMouse:true
        background:LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;radius:10;glassOpacity:Math.min(.98,win.surfaceOpacity+.06);border.color:parent.activeFocus?win.accent:win.line}
    }
    readonly property var linkedGroups:editorSurface.linkedGroups
    function groupFor(record) {return Cal.groupDetails([],record.event,linkedGroups);}
    component Entry: Surface {
        id:entry
        required property var record
        property bool showDate:false
        property bool compact:false
        readonly property var group:win.groupFor(record)
        readonly property bool checklistExpanded:win.expandedChecklists[win.checklistKey(record)]===true
        function setChecklistExpanded(expanded){var state=Object.assign({},win.expandedChecklists);state[win.checklistKey(record)]=expanded;win.expandedChecklists=state;}
        function toggleStep(stepId){planner.toggleChecklist(record.id,record.occurrenceDate,stepId,record.fingerprint)}
        readonly property real rowHeight:Math.max(42,entryDetails.implicitHeight)
        implicitHeight:rowHeight+24+(checklistExpanded?record.checklist.length*38+8:0)
        radius:10
        border.width:group.id?1:0
        border.color:Qt.rgba(win.tint.r,win.tint.g,win.tint.b,.3)
        readonly property color eventTint: record.calendarColor || win.muted
        color: Theme.wash(eventTint, win.light, entryHover.hovered)
        HoverHandler {id:entryHover}
        Rectangle {x:12;y:parent.height-1;width:parent.width-24;height:1;color:win.line;opacity:.7}
        RowLayout {
            anchors.left:parent.left;anchors.right:parent.right;anchors.top:parent.top;anchors.margins:12;height:entry.rowHeight;spacing:10
            Rectangle {width:3;Layout.preferredHeight:26;Layout.alignment:Qt.AlignVCenter;radius:1;color:entry.eventTint}
            Action {visible:entry.record.task;text:entry.record.done?"✓":"○";Accessible.name:entry.record.repeated&&entry.record.done?"Reopen completed series":"Toggle task completion";onClicked:planner.toggleTask(entry.record.id,entry.record.occurrenceDate,entry.record.fingerprint)}
            Column {
                id:entryDetails
                TapHandler {onTapped:planner.edit(entry.record.id,entry.record.occurrenceDate,true)}
                Layout.fillWidth:true;Layout.minimumWidth:0;Layout.preferredWidth:1;spacing:3
                BalancedTitle {objectName:"entryTitle";width:entryDetails.width;sourceText:entry.record.title;textFormat:Text.PlainText;color:win.ink;font.pixelSize:Theme.type.title;font.weight:Font.DemiBold;font.strikeout:entry.record.done;elide:Text.ElideRight}
                Label {width:entryDetails.width;text:entry.record.unscheduled?"Undated · "+entry.record.minutes+" min":(entry.showDate?entry.record.date+" · ":"")+(entry.record.allDay?"All day":(entry.record.carry?"Continued · ":"")+Cal.timeRange(entry.record.time,entry.record.carry?entry.record.segmentMinutes:entry.record.minutes))+(entry.record.conflict?" · Overlap":"")+((entry.record.event.attachments||[]).length?" · Files: "+entry.record.event.attachments.length:"");color:entry.record.conflict?win.danger:win.muted;font.pixelSize:Theme.type.body;elide:Text.ElideRight}
                Label {
                    width:entryDetails.width; visible:!!text; elide:Text.ElideRight
                    text:Cal.breakLabel(entry.record.event); color:win.muted; font.pixelSize:Theme.type.caption
                }
                Label {visible:!!entry.group.id;objectName:"linkedEventBadge";width:entryDetails.width;text:"↔ "+entry.group.label+" · "+entry.group.peers.map(function(e){return e.title;}).join(", ");textFormat:Text.PlainText;color:win.accent;font.pixelSize:Theme.type.caption;elide:Text.ElideRight;ToolTip.visible:linkedHover.hovered;ToolTip.text:entry.group.peers.map(function(e){return e.date+" · "+(e.allDay?"All day":e.time)+" · "+e.title;}).join("\n");HoverHandler {id:linkedHover}}
                Label {visible:entry.record.task&&(entry.record.priority>0||entry.record.project.length>0);width:entryDetails.width;text:(["","Low priority","Medium priority","High priority"])[entry.record.priority]+(entry.record.priority&&entry.record.project?" · ":"")+entry.record.project;textFormat:Text.PlainText;color:entry.record.priority===3?win.danger:win.accent;font.pixelSize:13;elide:Text.ElideRight}
            }
            Action {visible:entry.record.task&&entry.record.checklist.length>0;text:entry.record.checklistDone+"/"+entry.record.checklist.length+(entry.checklistExpanded?" ▴":" ▾");Accessible.name:"Show checklist progress";onClicked:entry.setChecklistExpanded(!entry.checklistExpanded)}
            Action {visible:entry.record.task&&!entry.record.done;text:entry.compact?"Plan":"Find time";onClicked:win.planTask(entry.record)}
            Action {visible:entry.record.repeated;text:"Series";onClicked:planner.edit(entry.record.id,entry.record.occurrenceDate,false);Accessible.name:"Edit entire series"}
            IconAction {glyph:Theme.paths.edit;Accessible.name:entry.record.task?"Edit task":"Edit event";ToolTip.visible:hovered;ToolTip.text:Accessible.name;onClicked:planner.edit(entry.record.id,entry.record.occurrenceDate,true)}
        }
        ColumnLayout {
            visible:entry.checklistExpanded
            anchors.left:parent.left;anchors.right:parent.right;anchors.top:parent.top;anchors.topMargin:entry.rowHeight+24;anchors.leftMargin:26;anchors.rightMargin:18;spacing:0
            Repeater {model:entry.checklistExpanded?entry.record.checklist:[]
                delegate:RowLayout {
                    required property var modelData
                    Layout.fillWidth:true;Layout.preferredHeight:38
                    Action {text:modelData.done?"✓":"○";Accessible.name:"Toggle checklist step "+modelData.title;onClicked:entry.toggleStep(modelData.id)}
                    Label {Layout.fillWidth:true;text:modelData.title;textFormat:Text.PlainText;color:win.muted;font.pixelSize:Theme.type.caption;font.strikeout:modelData.done;elide:Text.ElideRight}
                }
            }
        }
    }
    function dateValue(s){return new Date(Number(s.slice(0,4)),Number(s.slice(5,7))-1,Number(s.slice(8,10)),12);}
    function refreshSlots(){planner.clearError();slotError="";suggestedSlots=planner.slotsOn(planningTask.id,planningTask.occurrenceDate,slotDate);slotError=planner.error;}
    function planTask(record){planningTask=record;slotDate=planner.selected;slotDateField.text=slotDate;refreshSlots();slotPopup.open();}
    function shiftSlots(n){var d=dateValue(slotDate);d.setDate(d.getDate()+n);slotDate=Qt.formatDateTime(d,"yyyy-MM-dd");slotDateField.text=slotDate;refreshSlots();}
    readonly property bool creationModalOpen:planner.importBusy||creationMenu.visible||quickPopup.visible||templateLibrary.visible||templateEditPopup.visible||datePopup.visible||slotPopup.visible||calendarPopup.visible||projectPopup.visible||commandPalette.visible||shortcutsPopup.visible||saveDialog.visible||importDialog.visible
    function openQuick(){quickInput.text="";quickPopup.preview=({error:"",summary:""});quickPopup.open();quickInput.forceActiveFocus();}
    function newEvent(){editorSurface.openEvent(null,dateValue(planner.selected));}
    function goToDate(value){if(planner.view==="month")editorSurface.jump(dateValue(value));else planner.selectDate(value);}
    function goToToday(){if(!win.calendarVisible&&planner.view!=="agenda")planner.setView("today");planner.today();miniMonth.page=Cal.month(Cal.parse(planner.selected),0);if(planner.view==="month")editorSurface.jump(dateValue(planner.selected));}
    Shortcut {sequence:"Ctrl+N";enabled:!editorSurface.modalOpen&&!win.creationModalOpen;onActivated:win.newEvent()}
    Shortcut {sequence:"Ctrl+F";enabled:!editorSurface.modalOpen&&!win.creationModalOpen;onActivated:{planner.setView("search");globalSearch.forceActiveFocus();}}
    readonly property bool textInputFocused:activeFocusItem!==null&&typeof activeFocusItem.undo==="function"
    Shortcut {sequence:"Ctrl+Z";enabled:!win.textInputFocused&&!editorSurface.modalOpen&&!win.creationModalOpen&&planner.canUndo;onActivated:planner.undo()}
    Shortcut {sequence:"Ctrl+Shift+N";enabled:!editorSurface.modalOpen&&!win.creationModalOpen;onActivated:win.openQuick()}
    Shortcut {sequence:"Ctrl+L";enabled:!editorSurface.modalOpen&&!win.creationModalOpen;onActivated:{jumpDate.text=planner.selected;datePopup.open();}}
    Shortcut {sequence:"Ctrl+K";enabled:!editorSurface.modalOpen&&(!win.creationModalOpen||commandPalette.visible);onActivated:{if(commandPalette.visible)commandPalette.close();else commandPalette.show(win.activeFocusItem);}}
    Shortcut {sequence:"F1";enabled:!editorSurface.modalOpen&&!win.creationModalOpen;onActivated:shortcutsPopup.open()}
    Shortcut {sequence:"Ctrl+Q";onActivated:win.requestQuit()}

    CommandPalette {
        id:commandPalette;light:win.light;accent:win.accent;motionEnabled:win.motionEnabled
        commands:[
            {id:"event",title:"New event",shortcut:"Ctrl+N",keywords:"create appointment"},
            {id:"task",title:"New undated task",keywords:"create todo checklist"},
            {id:"quick",title:"Quick add",shortcut:"Ctrl+Shift+N",keywords:"natural language event"},
            {id:"today",title:"Go to today",keywords:"current day"},
            {id:"month",title:"Calendar · Month",keywords:"view dates"},
            {id:"week",title:"Calendar · Week",keywords:"view timeline"},
            {id:"agenda",title:"Agenda",keywords:"upcoming events view"},
            {id:"tasks",title:"Tasks",keywords:"todo projects view"},
            {id:"search",title:"Search events and tasks",shortcut:"Ctrl+F",keywords:"find title date"},
            {id:"date",title:"Jump to date",shortcut:"Ctrl+L",keywords:"navigate tomorrow"},
            {id:"templates",title:"Event templates",keywords:"saved presets"},
            {id:"undo",title:"Undo last change",shortcut:"Ctrl+Z",keywords:"restore",available:planner.canUndo},
            {id:"settings",title:"Settings",keywords:"theme appearance accent glass reminders"},
            {id:"shortcuts",title:"Keyboard shortcuts",shortcut:"F1",keywords:"help keys"}
        ]
        onChosen:function(command) {
            Qt.callLater(function() {
                if(command==="event")win.newEvent();
                else if(command==="task")editorSurface.openNewTask(win.dateValue(planner.selected));
                else if(command==="quick")win.openQuick();
                else if(command==="today")win.goToToday();
                else if(command==="date"){jumpDate.text=planner.selected;datePopup.open();}
                else if(command==="templates")templateLibrary.open();
                else if(command==="undo")planner.undo();
                else if(command==="shortcuts")shortcutsPopup.open();
                else {planner.setView(command);if(command==="search")globalSearch.forceActiveFocus();}
            });
        }
    }
    Popup {
        id:shortcutsPopup;objectName:"shortcutsPopup";parent:Overlay.overlay;anchors.centerIn:parent
        width:Math.min(win.width-48,480);padding:20;modal:true;focus:true
        background:Surface {glassOpacity:1}
        contentItem:ColumnLayout {
            spacing:12
            Label {text:"Keyboard shortcuts";color:win.ink;font.pixelSize:22;font.weight:Font.DemiBold}
            Repeater {
                model:[{key:"Ctrl+K",label:"Commands"},{key:"Ctrl+N",label:"New event"},{key:"Ctrl+Shift+N",label:"Quick add"},{key:"Ctrl+F",label:"Search"},{key:"Ctrl+L",label:"Jump to date"},{key:"Ctrl+Z",label:"Undo last change"},{key:"F1",label:"Keyboard shortcuts"},{key:"Esc",label:"Close a menu or dialog"},{key:"Ctrl+Q",label:"Quit completely"}]
                delegate:RowLayout {required property var modelData;Layout.fillWidth:true
                    Label {Layout.fillWidth:true;text:modelData.label;color:win.ink;font.pixelSize:13}
                    Label {text:modelData.key;color:win.accent;font.pixelSize:Theme.type.caption}
                }
            }
            Label {Layout.fillWidth:true;text:"Creation and navigation shortcuts pause while editing. Text fields keep their own Undo.";color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.Wrap}
            Action {Layout.alignment:Qt.AlignRight;text:"Close";onClicked:shortcutsPopup.close()}
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:undoToast;objectName:"undoToast";parent:Overlay.overlay
        x:Math.round((parent.width-width)/2);y:parent.height-height-20
        width:Math.min(win.width-48,520);padding:12;modal:false;focus:false;z:100
        closePolicy:Popup.NoAutoClose
        property string message:""
        function show(message) {undoToast.message=message;open();undoExpiry.restart();}
        background:Surface {glassOpacity:1;radius:16}
        HoverHandler {id:undoHover}
        Timer {id:undoExpiry;interval:7000;running:undoToast.visible&&!undoHover.hovered&&!undoAction.activeFocus&&!dismissUndo.activeFocus&&win.active;onTriggered:undoToast.close()}
        contentItem:RowLayout {
            spacing:10
            Label {Layout.fillWidth:true;text:undoToast.message;textFormat:Text.PlainText;color:win.ink;font.pixelSize:13;maximumLineCount:2;wrapMode:Text.Wrap;elide:Text.ElideRight}
            Action {id:undoAction;text:"Undo";shortcutHint:"Ctrl+Z";enabled:planner.canUndo&&!planner.importBusy;onClicked:planner.undo()}
            Action {id:dismissUndo;text:"×";Accessible.name:"Dismiss saved change notification";onClicked:undoToast.close()}
        }
        Connections {target:planner;function onChangeCommitted(label){undoToast.show(label);}function onChanged(){if(!planner.canUndo)undoToast.close();}}
    }

    GlassPopup {
        motionEnabled:win.motionEnabled
        id:quickPopup;parent:Overlay.overlay;anchors.centerIn:parent;width:Math.min(win.width-40,620);modal:true;focus:true;padding:20
        property var preview:({error:"",summary:""})
        function refresh(){preview=planner.quickPreview(quickInput.text);}
        function review(){refresh();if(preview.error)return;var draft=preview.event;close();editorSurface.openDraft(draft);}
        background:LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;radius:18;glassOpacity:1}
        contentItem:ColumnLayout {
            spacing:14
            Label {text:"Quick add";color:win.ink;font.pixelSize:23}
            Field {id:quickInput;Layout.fillWidth:true;maximumLength:1000;placeholderText:"Tomorrow 15:00–15:45 Dentist";Accessible.name:"Quick event input";onTextEdited:quickPopup.refresh();onAccepted:quickPopup.review()}
            Label {text:"English and German dates. Defaults to the selected day, 09:00–10:00.";Layout.fillWidth:true;color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.Wrap}
            Label {visible:!!quickPopup.preview.event;text:quickPopup.preview.event?quickPopup.preview.event.title:"";textFormat:Text.PlainText;Layout.fillWidth:true;color:win.ink;font.pixelSize:17;wrapMode:Text.Wrap}
            Label {text:quickPopup.preview.summary||"";color:win.accent;Layout.fillWidth:true;wrapMode:Text.Wrap}
            Label {visible:quickInput.text.trim().length>0&&!!quickPopup.preview.error;text:quickPopup.preview.error||"";textFormat:Text.PlainText;Layout.fillWidth:true;color:win.danger;wrapMode:Text.Wrap}
            RowLayout {
                Action {text:"Cancel";onClicked:quickPopup.close()}
                Item {Layout.fillWidth:true}
                Action {id:reviewQuickButton;text:"Review event";primary:true;enabled:quickInput.text.trim().length>0&&!quickPopup.preview.error;onClicked:quickPopup.review()}
            }
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:templateLibrary;parent:Overlay.overlay;anchors.centerIn:parent;width:Math.min(win.width-40,650);height:Math.min(win.height-40,520);modal:true;focus:true;padding:20
        background:LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;radius:18;glassOpacity:1}
        contentItem:ColumnLayout {
            spacing:12
            RowLayout {Label {text:"Event templates";color:win.ink;font.pixelSize:23;Layout.fillWidth:true} Action {text:"Close";onClicked:templateLibrary.close()}}
            Label {text:"Save a template from the event editor. Use applies it to the selected day and opens a new draft for review.";Layout.fillWidth:true;color:win.muted;wrapMode:Text.Wrap;font.pixelSize:Theme.type.caption}
            RefreshListView {refreshSource:planner;contextKey:"templates";id:templateList;Layout.fillWidth:true;Layout.fillHeight:true;clip:true;spacing:8;model:planner.templates
                delegate:RowLayout {
                    required property var modelData
                    width:templateList.width;spacing:8
                    ColumnLayout {Layout.fillWidth:true;Layout.minimumWidth:0
                        Label {text:modelData.name;textFormat:Text.PlainText;Layout.fillWidth:true;color:win.ink;elide:Text.ElideRight;font.bold:true}
                        Label {text:modelData.event.allDay?"All day":Cal.timeRange(modelData.event.time,modelData.event.minutes);color:win.muted;font.pixelSize:Theme.type.caption}
                    }
                    Action {text:"Use";onClicked:{var ident=modelData.id;templateLibrary.close();planner.useTemplate(ident);}}
                    Action {text:"Edit…";onClicked:{templateEditPopup.snapshot=JSON.stringify(modelData);templateRename.text=modelData.name;templateEditPopup.problem="";templateEditPopup.open();}}
                }
                ScrollBar.vertical:GlassScrollBar {light:win.light;accent:win.accent;motionEnabled:win.motionEnabled}
                Label {visible:templateList.count===0;anchors.centerIn:parent;text:"No templates yet. Open an event and choose Save template.";width:parent.width;wrapMode:Text.Wrap;color:win.muted;horizontalAlignment:Text.AlignHCenter}
            }
            Label {text:planner.templates.length+" / 50 templates · local to this app · not included in event-only JSON export";Layout.fillWidth:true;wrapMode:Text.Wrap;color:win.muted;font.pixelSize:Theme.type.caption}
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:templateEditPopup;parent:templateLibrary.contentItem;anchors.centerIn:parent;width:Math.min(parent.width-8,420);modal:true;focus:true;padding:16
        property string snapshot:""
        property string problem:""
        background:LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;radius:18;glassOpacity:1}
        contentItem:ColumnLayout {
            spacing:12
            Label {text:"Edit template";color:win.ink;font.pixelSize:20}
            Field {id:templateRename;Layout.fillWidth:true;maximumLength:160;Accessible.name:"Rename template"}
            Label {text:"Delete removes this template only. Existing events are kept. Template changes are not covered by event Undo.";color:win.muted;wrapMode:Text.Wrap;Layout.fillWidth:true;font.pixelSize:Theme.type.caption}
            Label {visible:templateEditPopup.problem!=="";text:templateEditPopup.problem;textFormat:Text.PlainText;color:win.danger;Layout.fillWidth:true;wrapMode:Text.Wrap}
            RowLayout {
                Action {id:deleteTemplateButton;text:"Delete template";onClicked:{if(planner.deleteTemplate(JSON.parse(templateEditPopup.snapshot).id,templateEditPopup.snapshot))templateEditPopup.close();else templateEditPopup.problem=planner.error;}}
                Item {Layout.fillWidth:true}
                Action {text:"Cancel";onClicked:templateEditPopup.close()}
                Action {id:renameTemplateButton;text:"Save name";primary:true;enabled:templateRename.text.trim().length>0;onClicked:{if(planner.renameTemplate(JSON.parse(templateEditPopup.snapshot).id,templateRename.text,templateEditPopup.snapshot))templateEditPopup.close();else templateEditPopup.problem=planner.error;}}
            }
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:projectPopup;parent:Overlay.overlay;anchors.centerIn:parent;width:420;modal:true;focus:true
        background:LiquidSurface {light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;radius:18;glassOpacity:1}
        contentItem:ColumnLayout {
            spacing:12
            Label {text:"Edit project";color:win.ink;font.pixelSize:20}
            Label {text:"Rename to an existing project to merge them. Clearing the project keeps all tasks.";Layout.fillWidth:true;wrapMode:Text.Wrap;color:win.muted}
            Field {id:renameProjectField;Layout.fillWidth:true;maximumLength:160;Accessible.name:"Project name"}
            RowLayout {
                Action {text:"Clear project";onClicked:{planner.renameProject(planner.projectFilter,"");projectPopup.close();}}
                Item {Layout.fillWidth:true}
                Action {text:"Cancel";onClicked:projectPopup.close()}
                Action {text:"Save";primary:true;enabled:renameProjectField.text.trim().length>0&&Array.from(renameProjectField.text.trim()).length<=80&&renameProjectField.text.trim()!=="*";onClicked:{planner.renameProject(planner.projectFilter,renameProjectField.text);projectPopup.close();}}
            }
        }
    }
    component SidebarAction: Action {
        id: nav
        required property string glyph
        Layout.fillWidth: true
        navigation: true
        leftPadding: 34
        LyvenIcon {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            ink: nav.primary ? win.ink : win.muted
            glyph: nav.glyph
        }
    }
    component IconAction: Action {
        id: iconAction
        required property string glyph
        contentItem: LyvenIcon {
            glyph: iconAction.glyph
            ink: iconAction.primary ? win.uiColors.backgroundStart : win.ink
            opacity: iconAction.enabled ? 1 : .45
        }
        ToolTip.visible: hovered
        ToolTip.text: Accessible.name + (shortcutHint ? " · " + shortcutHint : "")
    }
    component CalendarToggle: Action {
        required property var calendar
        navigation: true
        text: calendar.name
        textColor: calendar.shown ? win.ink : win.muted
        leftPadding: 34
        Accessible.checkable: true
        Accessible.checked: calendar.shown
        onClicked: {
            var error = planner.configureCalendar(calendar.name, calendar.color, !calendar.shown)
            if (error) { calendarPopup.open(); calendarPopup.message = error }
        }
        Rectangle {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            width: 16; height: 16; radius: 5
            border.color: parent.calendar.shown ? win.line : parent.calendar.color
            color: parent.calendar.shown ? parent.calendar.color : "transparent"
            Text {anchors.centerIn:parent; text:"✓"; font.bold:true; color:Theme.onColor(parent.color); visible:parent.parent.calendar.shown}
        }
    }
    GlassPopup {
        id: groupPopup
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: 360; padding: 20; modal: true; focus: true
        motionEnabled: win.motionEnabled
        property string target: ""
        property string message: ""
        function edit(row) {
            target = row.name
            groupName.text = row.group
            message = ""
            open()
        }
        function apply(name) {
            message = planner.groupCalendar(target, name)
            if (!message) close()
        }
        onOpened: { groupName.forceActiveFocus(); groupName.selectAll() }
        background: Surface {glassOpacity:1; radius:14}
        contentItem: ColumnLayout {
            spacing: 10
            Label {Layout.fillWidth:true; text:"Group · "+groupPopup.target; textFormat:Text.PlainText; elide:Text.ElideRight; color:win.ink; font.pixelSize:18}
            Field {
                id: groupName
                Layout.fillWidth:true
                placeholderText:"Group name"
                Accessible.name:placeholderText
                maximumLength:32
                onAccepted:groupPopup.apply(text)
            }
            ListView {
                Layout.fillWidth:true; Layout.preferredHeight:Math.min(count,4)*38; clip:true
                model:planner.sidebarRows.filter(function(row){return row.header})
                delegate:Action {
                    required property var modelData
                    width:ListView.view.width; navigation:true; text:modelData.name
                    onClicked:groupPopup.apply(text)
                }
                ScrollIndicator.vertical:ScrollIndicator {}
            }
            Label {Layout.fillWidth:true; visible:!!text; text:groupPopup.message; color:win.danger; wrapMode:Text.Wrap}
            RowLayout {
                Action {text:"Ungroup"; onClicked:groupPopup.apply("")}
                Item {Layout.fillWidth:true}
                Action {text:"Cancel";onClicked:groupPopup.close()}
                Action {text:"Save";primary:true; enabled:!!groupName.text.trim();onClicked:groupPopup.apply(groupName.text)}
            }
        }
    }
    GlassPopup {
        id: calendarPopup
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: 560; padding: 22
        modal: true; focus: true
        motionEnabled: win.motionEnabled
        property string message: ""
        property string selectedColor: planner.calendarPalette[1]
        onOpened: {
            message = ""
            calendarName.clear()
            selectedColor = planner.calendarPalette[planner.calendars.length % planner.calendarPalette.length]
            calendarName.forceActiveFocus()
        }
        function add() {
            var name = calendarName.text.trim()
            if (planner.calendars.some(function(c){ return c.name === name })) {
                message = "This calendar name is already in use."
                return
            }
            message = planner.configureCalendar(name, selectedColor, true)
            if (!message) {
                calendarName.clear()
                selectedColor = planner.calendarPalette[planner.calendars.length % planner.calendarPalette.length]
                calendarList.positionViewAtEnd()
            }
        }
        background: Surface {glassOpacity:1; radius:16}
        contentItem: ColumnLayout {
            spacing: 12
            Label {text:"Calendars"; color:win.ink; font.pixelSize:22; font.weight:Font.DemiBold}
            Label {Layout.fillWidth:true; wrapMode:Text.Wrap; color:win.muted; text:"Hidden calendars still send reminders and reserve time."}
            ListView {
                id: calendarList
                Layout.fillWidth: true; Layout.preferredHeight: Math.min(220, count * 44)
                clip: true
                model: planner.calendars
                ScrollIndicator.vertical: ScrollIndicator {}
                delegate: RowLayout {
                    id: calendarRow
                    required property var modelData
                    height: 44; width: calendarList.width
                    CalendarToggle {Layout.fillWidth:true; Layout.minimumWidth:0; calendar:calendarRow.modelData}
                    Label {text:calendarRow.modelData.count; color:win.muted}
                    Action {
                        Layout.maximumWidth: 132
                        objectName: "calendarGroupButton"
                        text: calendarRow.modelData.group || "+ Group"
                        Accessible.name: "Group for " + calendarRow.modelData.name
                        onClicked: groupPopup.edit(calendarRow.modelData)
                    }
                    ColorButton {
                        colors: win.uiColors; animate: win.motionEnabled
                        value: calendarRow.modelData.color
                        label: "Color · " + calendarRow.modelData.name
                        onChosen: function(hex) {
                            calendarPopup.message = planner.configureCalendar(calendarRow.modelData.name,hex,calendarRow.modelData.shown)
                        }
                    }
                    Action {
                        text:"Remove"
                        enabled:calendarRow.modelData.name!=="Personal" && !calendarRow.modelData.count && !planner.importBusy
                        onClicked:calendarPopup.message=planner.removeCalendar(calendarRow.modelData.name)
                    }
                }
            }
            Rectangle {Layout.fillWidth:true; height:1; color:win.line}
            RowLayout {
                ColorButton {
                    colors: win.uiColors; animate: win.motionEnabled
                    value: calendarPopup.selectedColor
                    label: "New calendar color"
                    onChosen: function(hex) { calendarPopup.selectedColor = hex }
                }
                Field {
                    id: calendarName
                    Layout.fillWidth: true
                    placeholderText: "New calendar name"
                    Accessible.name: placeholderText
                    maximumLength: 48
                    onAccepted: calendarPopup.add()
                }
                Action {text:"Add"; primary:true; enabled:calendarName.text.trim().length>0 && !planner.importBusy; onClicked:calendarPopup.add()}
            }
            Label {Layout.fillWidth:true; color:win.danger; text:calendarPopup.message; textFormat:Text.PlainText; visible:!!text; wrapMode:Text.Wrap}
            RowLayout {
                Label {Layout.fillWidth:true; text:"Only empty custom calendars can be removed."; wrapMode:Text.Wrap; color:win.muted; font.pixelSize:13}
                Action {text:"Done"; onClicked:calendarPopup.close()}
            }
        }
    }
    RowLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.preferredWidth: Math.min(264, Math.round(win.width * .20))
            Layout.fillHeight: true
            color: win.panel
            Rectangle {anchors.right: parent.right; width: 1; height: parent.height; color: win.line}
            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: win.width < 1150 ? 12 : 20
                anchors.rightMargin: anchors.leftMargin
                anchors.bottomMargin: 12
                spacing: win.height < 760 ? 4 : 8
                Row {
                    Layout.preferredHeight: win.height < 760 ? 58 : 76
                    Layout.fillWidth: true
                    spacing: 10
                    Item {
                        width: 32; height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        Shape {
                            scale: .30
                            transformOrigin: Item.TopLeft
                            ShapePath {
                                strokeWidth: -1
                                fillColor: win.ink
                                PathSvg {path: "M14 95Q-6 85 3 70L46 4Q48 1 52 1H68Z M70 2L79 23Q81 28 78 33L55 72H29L36 61L66 51L55 27Z M16 96L23 84Q47 74 56 74H106L93 96Z"}
                            }
                        }
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "<b>Lyven</b> Calendar"
                        font.pixelSize: win.width < 1150 ? 17 : 21
                        color: win.ink
                    }
                }
                MiniMonth {
                    id: miniMonth
                    Layout.fillWidth: true
                    selected: planner.selected
                    compact: win.height < 760
                    today: win.clockNow
                    ink: win.ink
                    muted: win.muted
                    panel: win.panel
                    hoverColor: win.uiColors.lifted
                    onPicked: function(day) {
                        if (!win.calendarVisible && planner.view !== "today" && planner.view !== "agenda")
                            planner.setView(win.calendarPresentation)
                        if (planner.view === "month") {
                            editorSurface.jump(Cal.parse(day))
                        } else {
                            planner.selectDate(day)
                        }
                    }
                }
                Rectangle {Layout.fillWidth: true; height: 1; color: win.line}
                Item {
                    Layout.fillWidth:true;implicitHeight:navigationRail.implicitHeight
                    LiquidSurface {
                        id:navigationHighlight
                        width:parent.width;height:navigationRail.rowHeight;radius:8
                        light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting
                        visible:!!navigationRail.selectedItem
                        y:navigationRail.selectedItem?navigationRail.selectedItem.y:0
                        color:Qt.rgba(win.accent.r,win.accent.g,win.accent.b,.14)
                        border.width:0
                        Behavior on y {enabled:win.motionEnabled;NumberAnimation {duration:260;easing.type:Easing.OutCubic}}
                        Rectangle {x:0;anchors.verticalCenter:parent.verticalCenter;width:3;height:16;radius:1;color:win.accent}
                    }
                    ColumnLayout {
                        id:navigationRail
                        readonly property int rowHeight: win.height < 760 ? 32 : 38
                        anchors.left:parent.left;anchors.right:parent.right;spacing:3
                        readonly property int selectedIndex:win.calendarVisible?0:["today","agenda","tasks","search"].indexOf(planner.view)
                        property var selectedItem:null
                        function updateHighlight(){selectedItem=selectedIndex>=0?navigationItems.itemAt(selectedIndex):null;}
                        onSelectedIndexChanged:updateHighlight()
                        Repeater {
                            id:navigationItems
                            onItemAdded:Qt.callLater(navigationRail.updateHighlight)
                            model:[{id:"month",label:"Calendar"},{id:"agenda",label:"Agenda"},{id:"tasks",label:"Tasks"},{id:"search",label:"Search"}]
                            delegate: SidebarAction {
                                required property var modelData
                                Layout.preferredHeight: navigationRail.rowHeight
                                floatingSelection: true
                                text: modelData.label
                                glyph: ({
                                    month: "M2 4h14v12H2zM2 8h14M5 2v3M13 2v3",
                                    agenda: "M2 4h1M7 4h9M2 9h1M7 9h9M2 14h1M7 14h9",
                                    tasks: "M14 9v6H2V3h9M6 8l3 3 7-8",
                                    search: "M7.5 2a5.5 5.5 0 1 0 .01 0M12 12l4 4"
                                })[modelData.id]
                                primary: planner.view===modelData.id || (modelData.id==="month" && (win.calendarVisible || planner.view==="today"))
                                onClicked: {
                                    planner.setView(modelData.id==="month" ? win.calendarPresentation : modelData.id)
                                    if (modelData.id==="search") globalSearch.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
                Rectangle {Layout.fillWidth:true; height:1; color:win.line}
                Action {
                    id: calendarManager
                    Layout.preferredHeight: 32
                    textColor: win.muted
                    Layout.fillWidth: true
                    navigation: true
                    text: "My calendars"
                    Accessible.name: "Manage calendars"
                    onClicked: calendarPopup.open()
                    Label {
                        anchors.right: parent.right; anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: win.muted
                        text: "+"; font.pixelSize: 21
                    }
                }
                ListView {
                    id: sidebarCalendars
                    Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 0
                    clip: true
                    model: planner.sidebarRows
                    ScrollIndicator.vertical: ScrollIndicator {active: sidebarCalendars.contentHeight > sidebarCalendars.height}
                    delegate: Loader {
                        id: sidebarRow
                        required property var modelData
                        width: sidebarCalendars.width; height: 32
                        sourceComponent: modelData.header ? header : toggle
                        Component {
                            id: header
                            Action {
                                navigation:true; textColor:win.muted
                                text:(sidebarRow.modelData.collapsed ? "▸  " : "▾  ") + sidebarRow.modelData.name + "  ·  " + sidebarRow.modelData.count
                                Accessible.name:(sidebarRow.modelData.collapsed ? "Expand " : "Collapse ") + sidebarRow.modelData.name
                                onClicked:planner.toggleGroup(sidebarRow.modelData.name)
                            }
                        }
                        Component {
                            id: toggle
                            CalendarToggle {calendar:sidebarRow.modelData}
                        }
                    }
                }
                Rectangle {Layout.fillWidth:true; height:1; color:win.line}
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    SidebarAction {
                        text: "Commands"
                        glyph: "M6 6H4a2 2 0 1 1 2-2v10a2 2 0 1 1-2-2h10a2 2 0 1 1-2 2V4a2 2 0 1 1 2 2H6"
                        shortcutHint: "Ctrl+K"
                        onClicked: commandPalette.show(win.activeFocusItem)
                    }
                    SidebarAction {
                        Layout.fillWidth: false
                        Layout.preferredWidth: 42
                        glyph: "M2 5h3M9 5h7M2 13h7M13 13h3M5 5a2 2 0 1 0 4 0a2 2 0 1 0-4 0M9 13a2 2 0 1 0 4 0a2 2 0 1 0-4 0"
                        Accessible.name: "Settings"
                        ToolTip.visible: hovered
                        ToolTip.text: "Settings"
                        primary: planner.view==="settings"
                        onClicked: planner.setView("settings")
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth:true;Layout.fillHeight:true;Layout.minimumWidth:0;spacing:0
            RowLayout {
                Layout.fillWidth:true
                Layout.preferredHeight:76
                Layout.leftMargin:win.width<1150?12:24
                Layout.rightMargin:16
                spacing:4
                BalancedTitle {
                    Layout.fillWidth:true
                    Layout.minimumWidth:0
                    Layout.preferredWidth:240
                    sourceText:planner.view==="today"?planner.dayTitle:planner.view==="agenda"?"Agenda":planner.view==="search"?"Search":planner.view==="tasks"?"Tasks":planner.view==="settings"?"Settings":planner.title
                    color:win.ink
                    font.pixelSize:win.width<1150?22:26
                    font.weight:Font.DemiBold
                    elide:Text.ElideRight
                }
                Surface {
                    id: calendarModeSwitch
                    visible: win.calendarVisible || planner.view === "today"
                    enabled: !planner.importBusy
                    implicitWidth: calendarModeRow.implicitWidth + 6
                    implicitHeight: 44
                    radius: 10
                    color: win.uiColors.lifted
                    border.width: 0

                    readonly property var buttons: [calendarDayButton, calendarMonthButton, calendarWeekButton]
                    readonly property int activeIndex: planner.view === "week" ? 2 : planner.view === "month" ? 1 : 0
                    readonly property int selectedIndex: calendarModePointer.dragging ? calendarModePointer.previewIndex : activeIndex
                    readonly property real firstX: calendarModeRow.x
                    readonly property real lastX: firstX + calendarWeekButton.x
                    readonly property real step: calendarDayButton.width + calendarModeRow.spacing

                    function indexAt(leftEdge) {
                        return Math.round((Math.max(firstX, Math.min(lastX, leftEdge)) - firstX) / step)
                    }
                    function activate(index) {
                        var button = buttons[index]
                        button.forceActiveFocus()
                        button.clicked()
                    }
                    Rectangle {
                        id: calendarModeHighlight
                        y: calendarModeRow.y
                        width: calendarDayButton.width
                        height: calendarDayButton.height
                        radius: 8
                        color: win.accentFill
                        x: calendarModePointer.dragging ? calendarModePointer.previewX
                            : calendarModeRow.x + calendarModeSwitch.buttons[calendarModeSwitch.activeIndex].x
                        Behavior on x {
                            enabled: win.motionEnabled && !calendarModePointer.dragging
                            NumberAnimation {duration:160; easing.type:Easing.OutCubic}
                        }
                    }
                    Row {
                        id: calendarModeRow
                        anchors.centerIn: parent
                        spacing: 2
                        component ModeButton: Action {
                            width: 72
                            floatingSelection: true
                            primary: calendarModeSwitch.buttons[calendarModeSwitch.selectedIndex] === this
                            Accessible.name: text + " view"
                            Accessible.checkable: true
                            Accessible.checked: calendarModeSwitch.buttons[calendarModeSwitch.activeIndex] === this
                            Keys.onLeftPressed: calendarModeSwitch.activate(Math.max(0, calendarModeSwitch.buttons.indexOf(this) - 1))
                            Keys.onRightPressed: calendarModeSwitch.activate(Math.min(2, calendarModeSwitch.buttons.indexOf(this) + 1))
                        }
                        ModeButton {
                            id: calendarDayButton
                            text: "Day"
                            onClicked: planner.setView("today")
                        }
                        ModeButton {
                            id: calendarMonthButton
                            text: "Month"
                            onClicked: {editorSurface.mode = 0; planner.setView("month")}
                        }
                        ModeButton {
                            id: calendarWeekButton
                            text: "Week"
                            onClicked: planner.setView("week")
                        }
                    }
                    MouseArea {
                        id: calendarModePointer
                        anchors.fill: parent
                        preventStealing: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                        property bool dragging: false
                        property real pressX: 0
                        property real grabOffset: 0
                        property real previewX: 0
                        readonly property int previewIndex: calendarModeSwitch.indexAt(previewX)
                        onPressed: function(mouse) {
                            pressX = mouse.x
                            dragging = false
                            var offset = mouse.x - calendarModeHighlight.x
                            grabOffset = offset >= 0 && offset <= calendarModeHighlight.width
                                ? offset : calendarModeHighlight.width / 2
                        }
                        onPositionChanged: function(mouse) {
                            if (!pressed) return
                            if (!dragging && Math.abs(mouse.x - pressX) < Qt.styleHints.startDragDistance) return
                            previewX = Math.max(calendarModeSwitch.firstX, Math.min(calendarModeSwitch.lastX, mouse.x - grabOffset))
                            dragging = true
                        }
                        onReleased: function(mouse) {
                            var index = dragging ? previewIndex : calendarModeSwitch.indexAt(mouse.x - calendarModeHighlight.width / 2)
                            calendarModeSwitch.activate(index)
                            dragging = false
                        }
                        onCanceled: dragging = false
                    }
                }
                Item {Layout.fillWidth:true;visible:win.calendarVisible||planner.view==="today";Layout.minimumWidth:0;Layout.preferredWidth:Math.max(0,win.width/2-510)}
                IconAction {id:previousPeriod;visible:win.calendarVisible||planner.view==="today";enabled:planner.view!=="month"||!editorSurface.globalMode;glyph:Theme.paths.previous;Accessible.name:"Previous period";onClicked:planner.view==="month"?editorSurface.navigate(-1):planner.navigate(-1)}
                Action {id:todayAction;visible:planner.view!=="settings";text:"Today";onClicked:win.goToToday()}
                IconAction {id:nextPeriod;visible:win.calendarVisible||planner.view==="today";enabled:planner.view!=="month"||!editorSurface.globalMode;glyph:Theme.paths.next;Accessible.name:"Next period";onClicked:planner.view==="month"?editorSurface.navigate(1):planner.navigate(1)}
                IconAction {id:toolsButton;visible:planner.view!=="settings";glyph:Theme.paths.more;Accessible.name:"Creation tools";onClicked:creationMenu.open()
                    ActionMenu {accent:win.accent;id:creationMenu;parent:toolsButton;light:win.light;y:toolsButton.height+4;x:Math.min(0,toolsButton.width-width)
                        ActionMenuItem {
                            id: weekendAction
                            accent:win.accent; light:win.light
                            visible:planner.view==="week"
                            text:planner.showWeekends ? "Hide weekends" : "Show weekends"
                            onTriggered:planner.setShowWeekends(!planner.showWeekends)
                        }
                        ActionMenuItem {accent:win.accent;light:win.light;text:"Jump to date…";shortcutHint:"Ctrl+L";onTriggered:{jumpDate.text=planner.selected;datePopup.open()}}
                        ActionMenuItem {accent:win.accent;light:win.light;text:planner.view==="tasks"?"New event":"New task";onTriggered:planner.view==="tasks"?win.newEvent():editorSurface.openNewTask(win.dateValue(planner.selected))}
                        ActionMenuItem {accent:win.accent;id:quickAddAction;light:win.light;text:"Quick add…";shortcutHint:"Ctrl+Shift+N";onTriggered:win.openQuick()}
                        ActionMenuItem {accent:win.accent;id:templatesAction;light:win.light;text:"Event templates…";onTriggered:templateLibrary.open()}
                    }
                }
                Action {visible:planner.view==="tasks";text:"+ Task";primary:planner.view==="tasks";onClicked:editorSurface.openNewTask(win.dateValue(planner.selected))}
                IconAction {visible:planner.view!=="settings"&&planner.view!=="tasks";glyph:Theme.paths.add;Accessible.name:"New event";shortcutHint:"Ctrl+N";primary:planner.view!=="tasks";onClicked:win.newEvent()}
            }
            Rectangle {Layout.fillWidth:true;height:1;color:win.line}
            Label {
                visible:planner.view==="today"&&planner.conflictCount>0
                Layout.leftMargin:16
                text:visible ? planner.conflictCount+" entries overlap" : ""
                color:win.danger
                font.pixelSize:14
            }
            Surface {
                visible:!planner.widgetCompatible
                Layout.fillWidth:true;implicitHeight:76
                RowLayout {
                    anchors.fill:parent;anchors.margins:12
                    Label {Layout.fillWidth:true;text:planner.sandboxed?"Update and reload the Plasma widget from the desktop, then check again. Editing stays disabled until the shared storage is compatible.":"Update the desktop calendar once so the app and widget can share data safely. This briefly reloads the desktop and panels. The app is read-only until connected.";color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.Wrap}
                    Action {text:planner.sandboxed?"Check again":"Connect";primary:true;onClicked:planner.sandboxed?planner.reload():planner.refreshWidget()}
                }
            }
            Surface {
                visible:planner.error!==""
                Layout.fillWidth:true;implicitHeight:Math.max(44,errorLabel.implicitHeight+20)
                RowLayout {anchors.fill:parent;anchors.margins:10;Label {id:errorLabel;Layout.fillWidth:true;text:planner.error;textFormat:Text.PlainText;color:win.danger;wrapMode:Text.Wrap;font.pixelSize:Theme.type.caption} Action {text:"×";onClicked:planner.clearError()}}
            }
            Item {
                id:workspace
                Layout.margins:win.calendarVisible?0:12
                transform:Translate {id:workspaceShift}
                Layout.fillWidth:true;Layout.fillHeight:true;Layout.minimumHeight:200
                // TODAY: real dates and tasks, with an actionable gap finder.
                GridLayout {
                    anchors.fill:parent;visible:planner.view==="today";columns:2;rowSpacing:12;columnSpacing:12
                    Surface {
                        Layout.fillWidth:true;Layout.fillHeight:true;Layout.preferredWidth:600;Layout.minimumHeight:200;Layout.preferredHeight:500
                        ColumnLayout {
                            anchors.fill:parent;anchors.margins:16;spacing:12
                            RowLayout {Layout.fillWidth:true;Label {Layout.fillWidth:true;text:"Your day";font.pixelSize:18;font.weight:Font.DemiBold;color:win.ink} Label {text:win.dayRows.length+(win.dayRows.length===1?" entry":" entries");color:win.muted;font.pixelSize:Theme.type.caption}}
                            Rectangle {
                                visible:win.nextAppointment!==null
                                Layout.fillWidth:true;implicitHeight:74;radius:8
                                color:win.uiColors.lifted
                                RowLayout {
                                    anchors.fill:parent;anchors.margins:12;spacing:12
                                    Label {text:win.nextAppointment?win.nextAppointment.time:"";color:win.accent;font.pixelSize:23;font.weight:Font.DemiBold}
                                    ColumnLayout {Layout.fillWidth:true;spacing:4
                                        Label {text:planner.selected===Qt.formatDateTime(win.clockNow,"yyyy-MM-dd")?"UP NEXT":"FIRST TIME BLOCK";color:win.muted;font.pixelSize:Theme.type.caption;font.weight:Font.Medium}
                                        BalancedTitle {Layout.fillWidth:true;sourceText:win.nextAppointment?win.nextAppointment.title:"";textFormat:Text.PlainText;color:win.ink;font.pixelSize:14;font.weight:Font.DemiBold;elide:Text.ElideRight}
                                    }
                                    Action {text:"Open";onClicked:planner.edit(win.nextAppointment.id,win.nextAppointment.occurrenceDate,true)}
                                }
                            }
                            RefreshListView {refreshSource:planner;contextKey:planner.view+"|"+planner.selected;id:dayList;Layout.fillWidth:true;Layout.fillHeight:true;clip:true;spacing:8;model:win.dayRows;delegate:Entry {required property var modelData;record:modelData;width:dayList.width} ScrollBar.vertical:GlassScrollBar {light:win.light;accent:win.accent;motionEnabled:win.motionEnabled} Label {anchors.centerIn:parent;width:parent.width-20;text:"Nothing planned yet.\nMake room for your next steps.";visible:dayList.count===0;color:win.muted;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.Wrap;lineHeight:1.5}}
                        }
                    }
                    Surface {
                        Layout.fillWidth:true;Layout.fillHeight:false;Layout.alignment:Qt.AlignTop;Layout.preferredWidth:320;Layout.minimumWidth:300;Layout.maximumWidth:360;Layout.minimumHeight:240;Layout.preferredHeight:Math.max(260,Math.min(500,160+win.openTasks.length*104))
                        ColumnLayout {
                            anchors.fill:parent;anchors.margins:16;spacing:10
                            Label {text:"Open tasks";font.pixelSize:18;font.weight:Font.DemiBold;color:win.ink}
                            Action {Layout.fillWidth:true;text:"View all tasks ("+win.openTasks.length+")";onClicked:planner.setView("tasks")}
                            RefreshListView {
                                refreshSource:planner;contextKey:"quickTasks"
                                id:quickTasks;Layout.fillWidth:true;Layout.fillHeight:true;clip:true;spacing:8;model:win.openTasks.slice(0,3)
                                delegate:Item {
                                    required property var modelData;width:quickTasks.width;implicitHeight:104
                                    Rectangle {x:0;y:8;width:3;height:26;radius:1;color:modelData.calendarColor||(win.neutral?win.muted:modelData.color)}
                                    ColumnLayout {anchors.fill:parent;anchors.leftMargin:12;spacing:4
                                        BalancedTitle {Layout.fillWidth:true;sourceText:modelData.title;textFormat:Text.PlainText;color:win.ink;font.pixelSize:13;font.weight:Font.DemiBold;maximumLineCount:2;elide:Text.ElideRight}
                                        Label {Layout.fillWidth:true;text:modelData.unscheduled?"Undated · "+modelData.minutes+" min":modelData.date+" · "+modelData.time;color:win.muted;font.pixelSize:13;elide:Text.ElideRight}
                                        RowLayout {Layout.fillWidth:true
                                            Action {text:"✓";Accessible.name:"Complete task";onClicked:planner.toggleTask(modelData.id,modelData.occurrenceDate,modelData.fingerprint)}
                                            Item {Layout.fillWidth:true}
                                            Action {text:"Schedule";onClicked:win.planTask(modelData)}
                                            IconAction {glyph:Theme.paths.edit;Accessible.name:"Edit task";onClicked:planner.edit(modelData.id,modelData.occurrenceDate,true)}
                                        }
                                    }
                                }
                                ScrollBar.vertical:GlassScrollBar {light:win.light;accent:win.accent;motionEnabled:win.motionEnabled}
                                Label {anchors.centerIn:parent;visible:quickTasks.count===0;text:"All caught up.";color:win.muted;font.pixelSize:13}
                            }
                        }
                    }
                }
                Surface {
                    anchors.fill:parent;visible:planner.view==="agenda"
                    ColumnLayout {anchors.fill:parent;anchors.margins:16;spacing:12
                        RowLayout {Layout.fillWidth:true
                            Label {Layout.fillWidth:true;text:"From "+win.dateValue(planner.selected).toLocaleDateString(Qt.locale("en_GB"),"dd MMMM yyyy");color:win.muted;font.pixelSize:Theme.type.caption}
                            Repeater {model:[7,14,30];delegate:Action {required property int modelData;text:modelData+" days";primary:planner.agendaDays===modelData;onClicked:planner.setAgendaDays(modelData)}}
                        }
                        Label {Layout.fillWidth:true;text:"Events and scheduled tasks · completed tasks hidden";color:win.muted;font.pixelSize:13;wrapMode:Text.Wrap}
                        RefreshListView {refreshSource:planner;contextKey:planner.view+"|"+planner.selected+"|"+planner.agendaDays;id:agendaList;Layout.fillWidth:true;Layout.fillHeight:true;clip:true;spacing:4;model:planner.view==="agenda"?planner.agendaItems:[]
                            section.property:"date";section.criteria:ViewSection.FullString
                            section.delegate:Label {required property string section;width:agendaList.width;height:36;verticalAlignment:Text.AlignVCenter;text:win.dateValue(section).toLocaleDateString(Qt.locale("en_GB"),"dddd, dd MMMM yyyy");color:win.accent;font.pixelSize:13;font.weight:Font.DemiBold}
                            delegate:Entry {required property var modelData;width:agendaList.width;record:modelData}
                            ScrollBar.vertical:GlassScrollBar {light:win.light;accent:win.accent;motionEnabled:win.motionEnabled}
                            Label {anchors.centerIn:parent;width:parent.width-24;visible:agendaList.count===0;text:"No entries in this period.\nChoose another start date or create an event.";wrapMode:Text.Wrap;horizontalAlignment:Text.AlignHCenter;color:win.muted}
                        }
                    }
                }
                Item {
                    anchors.fill:parent;visible:planner.view==="week"
                    WeekView {
                        id:weekView
                        anchors.fill:parent
                        // Keep just the last week mounted while switching views.
                        days: []
                        records: []
                        property string loadedWeek: ""
                        function syncWeek() {
                            if (planner.view !== "week") return
                            var monday = Cal.key(Cal.monday(win.dateValue(planner.selected)))
                            var key = [monday, planner.showWeekends, planner.category, planner.kind].join("|")
                            if (key === loadedWeek) return
                            days = planner.weekDays
                            records = planner.weekItems
                            loadedWeek = key
                        }
                        Component.onCompleted: syncWeek()
                        Connections {
                            target: planner
                            function onCalendarsChanged() { weekView.loadedWeek = "" }
                            function onChanged() { weekView.syncWeek() }
                        }
                        selectedDate:planner.selected
                        groupFor:function(record) { return win.groupFor(record); }
                        light:win.light
                        motionEnabled:win.motionEnabled
                        appearanceAdjusting:win.appearanceAdjusting
                        tint:win.tint
                        accent:win.accent
                        ink:win.ink
                        muted:win.muted
                        line:win.line
                        danger:win.danger
                        panelColor:win.uiColors.backgroundStart
                        clockNow: win.clockNow
                        onEditRequested:function(eventId, occurrenceDate, bounds) {
                            planner.edit(eventId,occurrenceDate,true);
                            editorSurface.positionBeside(bounds)

                        }
                        onMoveRequested:function(eventId, occurrenceDate, targetDate, minute, fingerprint) {
                            planner.move(eventId,occurrenceDate,targetDate,minute,fingerprint);
                        }
                        allDayDelegate:Action {
                            required property var modelData
                            readonly property var group:win.groupFor(modelData)
                            leftPadding: modelData.calendarColor ? 22 : 10
                            Rectangle {x:8;anchors.verticalCenter:parent.verticalCenter;width:8;height:8;radius:4;visible:!!modelData.calendarColor;color:modelData.calendarColor||win.muted}
                            text:(group.id?"↔ "+group.label+" · ":"")+modelData.date.slice(5)+" · "+modelData.title
                            onClicked:planner.edit(modelData.id,modelData.occurrenceDate,true)
                        }
                    }
                }
                Surface {
                    anchors.fill:parent;visible:planner.view==="tasks"||planner.view==="search"
                    ColumnLayout {
                        anchors.fill:parent;anchors.margins:16;spacing:8
                        RowLayout {
                            Layout.fillWidth:true
                            Field {id:globalSearch;Layout.fillWidth:true;placeholderText:"Title, project, checklist, notes or date …";maximumLength:200;text:planner.query;onTextEdited:planner.setQuery(text);Accessible.name:"Global search"}
                            Action {text:"All";primary:planner.kind==="all"||planner.kind==="tasks";onClicked:planner.setFilter(planner.view==="tasks"?"tasks":"all",planner.category)}
                            Action {text:"Open";primary:planner.kind==="open";onClicked:planner.setFilter("open",planner.category)}
                            Action {text:"Completed";primary:planner.kind==="done";onClicked:planner.setFilter("done",planner.category)}
                            Action {visible:planner.projectFilter!=="*"||planner.priorityFilter>=0||planner.category>=0||planner.query.length>0||planner.planningFilter!=="all"||planner.taskOrder!=="default"||["all","tasks"].indexOf(planner.kind)<0;text:"Reset";onClicked:{planner.setTaskFilters("*",-1);planner.setTaskOrder("default");planner.setPlanningFilter("all");planner.setQuery("");planner.setFilter(planner.view==="tasks"?"tasks":"all",-1);}}
                        }
                        RowLayout {
                            Layout.fillWidth:true;spacing:12
                            Action {
                                id: taskFilterButton
                                visible:planner.view==="tasks"
                                text:"Filters"+(win.filterCount ? " · "+win.filterCount : "")+(win.filtersExpanded ? " ▴" : " ▾")
                                primary:win.filterCount>0
                                onClicked:win.filtersExpanded=!win.filtersExpanded
                            }
                            Item {visible:planner.view==="tasks"&&!win.filtersExpanded;Layout.fillWidth:true}
                            Flow {
                                id:taskFilterFlow
                                visible:planner.view!=="tasks" || win.filtersExpanded
                                Layout.fillWidth:true;Layout.preferredHeight:childrenRect.height;spacing:4
                                Action {primary:planner.category>=0;text:(["All categories","Personal","Work","Important","Leisure"])[planner.category+1]+" ▾";onClicked:categoryMenu.open()
                                    ActionMenu {light:win.light;accent:win.accent;id:categoryMenu
                                        Repeater {model:["All categories","Personal","Work","Important","Leisure"];delegate:ActionMenuItem {light:win.light;accent:win.accent;required property int index;required property string modelData;text:modelData;onTriggered:planner.setFilter(planner.kind,index-1)}}
                                    }
                                }
                                Action {visible:planner.view==="tasks";width:Math.min(180,implicitWidth);primary:planner.projectFilter!=="*";text:(planner.projectFilter==="*"?"All projects":planner.projectFilter||"No project")+" ▾";onClicked:taskProjectMenu.open()
                                    ActionMenu {light:win.light;accent:win.accent;id:taskProjectMenu
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"All projects";onTriggered:planner.setTaskFilters("*",planner.priorityFilter)}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"No project";onTriggered:planner.setTaskFilters("",planner.priorityFilter)}
                                        ActionMenuItem {light:win.light;accent:win.accent;visible:planner.projectFilter!=="*"&&planner.projectFilter!=="";text:"Edit selected project…";onTriggered:{renameProjectField.text=planner.projectFilter;projectPopup.open();}}
                                        Repeater {model:planner.projects;delegate:ActionMenuItem {light:win.light;accent:win.accent;required property var modelData;text:modelData.name+" · "+modelData.done+"/"+modelData.total;onTriggered:planner.setTaskFilters(modelData.name,planner.priorityFilter)}}
                                    }
                                }
                                Action {visible:planner.view==="tasks";primary:planner.priorityFilter>=0;text:(["Any priority","No priority","Low","Medium","High"])[planner.priorityFilter+1]+" ▾";onClicked:taskPriorityMenu.open()
                                    ActionMenu {light:win.light;accent:win.accent;id:taskPriorityMenu
                                        Repeater {model:["Any priority","No priority","Low","Medium","High"];delegate:ActionMenuItem {light:win.light;accent:win.accent;required property int index;required property string modelData;text:modelData;onTriggered:planner.setTaskFilters(planner.projectFilter,index-1)}}
                                    }
                                }
                                Action {visible:planner.view==="tasks";primary:planner.planningFilter!=="all";text:(["Any schedule","Undated","Scheduled"])[["all","undated","planned"].indexOf(planner.planningFilter)]+" ▾";onClicked:scheduleMenu.open()
                                    ActionMenu {accent:win.accent;id:scheduleMenu;light:win.light
                                        Repeater {model:[{id:"all",label:"Any schedule"},{id:"undated",label:"Undated"},{id:"planned",label:"Scheduled"}];delegate:ActionMenuItem {accent:win.accent;required property var modelData;light:win.light;text:modelData.label;onTriggered:planner.setPlanningFilter(modelData.id)}}
                                    }
                                }
                                Action {visible:planner.view==="search";text:"Events only";primary:planner.kind==="events";onClicked:planner.setFilter("events",planner.category)}
                                Action {visible:planner.view==="search";text:"Tasks only";primary:planner.kind==="tasks";onClicked:planner.setFilter("tasks",planner.category)}
                            }
                            RowLayout {
                                Layout.alignment:Qt.AlignTop;spacing:4
                                Action {visible:planner.view==="tasks";text:"Sort ▾";onClicked:sortMenu.open()
                                    ActionMenu {light:win.light;accent:win.accent;id:sortMenu
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Default";checkable:true;checked:planner.taskOrder==="default";onTriggered:planner.setTaskOrder("default")}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Priority: high first";checkable:true;checked:planner.taskOrder==="priority";onTriggered:planner.setTaskOrder("priority")}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Project";checkable:true;checked:planner.taskOrder==="project";onTriggered:planner.setTaskOrder("project")}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Title A–Z";checkable:true;checked:planner.taskOrder==="title";onTriggered:planner.setTaskOrder("title")}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Scheduled first";checkable:true;checked:planner.taskOrder==="planned";onTriggered:planner.setTaskOrder("planned")}
                                        ActionMenuItem {light:win.light;accent:win.accent;text:"Shortest duration first";checkable:true;checked:planner.taskOrder==="duration";onTriggered:planner.setTaskOrder("duration")}
                                    }
                                }
                                Label {text:resultList.count+(planner.view==="tasks"?" tasks":" results");color:win.muted;font.pixelSize:Theme.type.caption;leftPadding:6}
                            }
                        }
                        RowLayout {
                            visible:planner.dateHints.length>0
                            Layout.fillWidth:true
                            Repeater {model:planner.dateHints;delegate:Action {required property var modelData;text:modelData.label+" · "+modelData.date;onClicked:{planner.selectDate(modelData.date);planner.setView("today");}}}
                            Item {Layout.fillWidth:true}
                        }
                        Label {visible:planner.view!=="tasks";text:"Search all months and years · includes projects and checklist steps";Layout.fillWidth:true;wrapMode:Text.Wrap;color:win.muted;font.pixelSize:Theme.type.caption}
                        RefreshListView {refreshSource:planner;contextKey:[planner.view,planner.query,planner.kind,planner.category,planner.projectFilter,planner.priorityFilter,planner.taskOrder,planner.planningFilter].join("|");id:resultList;Layout.fillWidth:true;Layout.fillHeight:true;clip:true;spacing:8;model:planner.view==="tasks"||planner.view==="search"?planner.results:[];delegate:Entry {required property var modelData;width:resultList.width;record:modelData;showDate:true} ScrollBar.vertical:GlassScrollBar {light:win.light;accent:win.accent;motionEnabled:win.motionEnabled} Label {anchors.centerIn:parent;text:"No matching entries.";color:win.muted;visible:resultList.count===0}}
                    }
                }
                Surface {
                    anchors.fill:parent;visible:planner.view==="settings"
                    ScrollView {
                        ScrollBar.vertical:GlassScrollBar {id:settingsVerticalScroll;parent:settingsScroll;anchors.right:parent.right;anchors.top:parent.top;anchors.bottom:parent.bottom;light:win.light;accent:win.accent;motionEnabled:win.motionEnabled}
                        id:settingsScroll;anchors.fill:parent;anchors.margins:24;contentWidth:availableWidth;clip:true
                        ColumnLayout {
                            width:settingsScroll.availableWidth-(settingsVerticalScroll.visible?settingsVerticalScroll.width+8:0);spacing:18
                            Label {text:"Your calendar, your data";color:win.ink;font.pixelSize:22;font.bold:true}
                            Label {Layout.fillWidth:true;text:planner.sharedStorage?"The app and widget share a local database. The app backs up your data before changes and detects conflicting edits to the same event.":"Calendar data stays in this app. Import a JSON backup to bring in existing events. Automatic backups protect local changes.";color:win.muted;font.pixelSize:13;wrapMode:Text.Wrap}
                            RowLayout {Action {text:planner.remindersEnabled?"✓ Reminders enabled":"Enable reminders";primary:planner.remindersEnabled;onClicked:planner.setReminders(!planner.remindersEnabled)} Label {Layout.fillWidth:true;text:"Reminders run while the app is open or running in the system tray.";color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.Wrap}}
                            Label {Layout.fillWidth:true;text:win.trayAvailable?"When reminders are enabled, closing the window keeps the app in the system tray. Use the tray menu or Ctrl+Q to quit.":"No system tray available: keep the app open for reminders.";color:win.muted;wrapMode:Text.Wrap;font.pixelSize:Theme.type.caption}
                            Action {text:planner.autoStart?"✓ Start at login":"Start at login";primary:planner.autoStart;onClicked:planner.setAutoStart(!planner.autoStart)}
                            Label {text:"Theme";color:win.ink;font.pixelSize:16;font.bold:true}
                            RowLayout {
                                Layout.fillWidth:true;spacing:10
                                ThemeChoice {id:darkThemeChoice;Layout.fillWidth:true;Layout.minimumWidth:0;themeId:"dark";text:"Dark";caption:"Dark surfaces · light text"}
                                ThemeChoice {id:lightThemeChoice;Layout.fillWidth:true;Layout.minimumWidth:0;themeId:"light";text:"Light";caption:"Light surfaces · dark text"}
                                ThemeChoice {id:systemThemeChoice;Layout.fillWidth:true;Layout.minimumWidth:0;themeId:"auto";text:"System";caption:win.systemLight?"Desktop theme · currently light":"Desktop theme · currently dark"}
                            }
                            Label {text:"Appearance";color:win.ink;font.pixelSize:16;font.bold:true}
                            RowLayout {
                                Label {text:"Accent";color:win.muted;Layout.preferredWidth:80}
                                Repeater {
                                    id:appearanceChoices
                                    model:[{color:"#7ceafa",name:"Ice"},{color:"#8cbcff",name:"Sky"},{color:"#72ebce",name:"Mint"},{color:"#c2adff",name:"Iris"},{color:"#ffa8cf",name:"Rose"},{color:"#f4f4f4",name:"Neutral"}]
                                    delegate:Action {required property var modelData;text:modelData.name;primary:planner.accentColor===modelData.color;Accessible.name:modelData.name+" accent";onClicked:planner.setAppearance(modelData.color,planner.glassOpacity)}
                                }
                            }
                            RowLayout {
                                Label {text:"Opacity";color:win.muted;Layout.preferredWidth:80}
                                Slider {
                                    id:appearanceOpacity;Layout.fillWidth:true;implicitHeight:34
                                    from:win.light?.72:.60;to:.96;stepSize:.01;value:win.surfaceOpacity;live:true
                                    Accessible.name:"Glass opacity"
                                    onMoved:{win.opacityPreview=value;if(!pressed)appearanceSave.restart();}
                                    onPressedChanged:{if(pressed)appearanceSave.stop();else if(win.opacityPreview>=0)appearanceSave.restart();}
                                    background:Rectangle {
                                        x:appearanceOpacity.leftPadding;y:appearanceOpacity.topPadding+(appearanceOpacity.availableHeight-height)/2
                                        width:appearanceOpacity.availableWidth;height:5;radius:2.5;color:win.line
                                        Rectangle {height:parent.height;width:appearanceOpacity.visualPosition*parent.width;radius:2.5;color:win.accent}
                                    }
                                    handle:LiquidSurface {
                                        x:appearanceOpacity.leftPadding+appearanceOpacity.visualPosition*(appearanceOpacity.availableWidth-width)
                                        y:appearanceOpacity.topPadding+(appearanceOpacity.availableHeight-height)/2
                                        implicitWidth:22;implicitHeight:22;radius:11
                                        light:win.light;tint:win.tint;motionEnabled:win.motionEnabled&&!win.appearanceAdjusting;color:win.accentFill;highlight:appearanceOpacity.pressed?1:0
                                        border.color:win.accent
                                    }
                                }
                                Label {text:Math.round(win.surfaceOpacity*100)+"%";color:win.muted;Layout.preferredWidth:38}
                            }
                            Label {Layout.fillWidth:true;text:"Light mode uses at least 72% opacity for readability.";color:win.muted;font.pixelSize:13;wrapMode:Text.Wrap}

                            Action {text:planner.animationsEnabled?"✓ Gentle motion":"Enable motion";primary:planner.animationsEnabled;onClicked:planner.setAnimations(!planner.animationsEnabled)}
                            Label {text:"Backup and sharing";color:win.ink;font.pixelSize:16;font.bold:true}
                            RowLayout {Action {text:"Back up JSON";onClicked:{win.exportKind="json";saveDialog.nameFilters=["JSON backup (*.json)"];saveDialog.defaultSuffix="json";saveDialog.open();}} Action {text:"Import JSON";onClicked:importDialog.open()} Action {text:"Export ICS";onClicked:{win.exportKind="ics";saveDialog.nameFilters=["Calendar (*.ics)"];saveDialog.defaultSuffix="ics";saveDialog.open();}}}
                            Label {Layout.fillWidth:true;text:"ICS exports events for other calendar apps. JSON also preserves tasks, categories, reminders and repeat exceptions, but not the template library. Templates are included in automatic SQLite backups. Import adds new IDs without overwriting existing entries.";color:win.muted;wrapMode:Text.Wrap;font.pixelSize:Theme.type.caption}
                            Label {text:"Keyboard";color:win.ink;font.pixelSize:16;font.bold:true}
                            Label {text:"Ctrl+N · New event\nCtrl+L · Jump to date\nCtrl+F · Search\nCtrl+Z · Undo last change\nCtrl+Q · Quit app and reminders";color:win.muted;font.pixelSize:13;lineHeight:1.7}
                            Label {Layout.fillWidth:true;text:"Database: "+planner.databasePath;textFormat:Text.PlainText;color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.WrapAnywhere}
                            Label {Layout.fillWidth:true;text:"Account sync is not configured. This calendar stores your data locally.";color:win.muted;font.pixelSize:Theme.type.caption;wrapMode:Text.Wrap}
                        }
                    }
                }
                CalendarEditor {
                    id:editorSurface
                    anchors.fill:parent
                    persistence:planner
                    light:win.light
                    motionEnabled:win.motionEnabled&&!win.appearanceAdjusting
                    accent:planner.accentColor
                    glassOpacity:win.surfaceOpacity
                    editorOnly:planner.view!=="month"
                    z:20
                }
            }
            RowLayout {
                Layout.fillWidth:true
                visible:planner.notice!==""||planner.canUndo
                Layout.leftMargin:12;Layout.rightMargin:12
                Label {Layout.fillWidth:true;Layout.minimumWidth:0;text:planner.notice;textFormat:Text.PlainText;color:win.muted;font.pixelSize:13;elide:Text.ElideRight}
                Action {visible:planner.canUndo;text:"Undo";shortcutHint:"Ctrl+Z";onClicked:planner.undo()}
            }
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:slotPopup;anchors.centerIn:Overlay.overlay;width:Math.min(win.width-60,480);modal:true;focus:true
        background:Surface {}
        contentItem:ColumnLayout {
            spacing:14
            Label {Layout.fillWidth:true;text:win.planningTask?win.planningTask.title:"Free time";textFormat:Text.PlainText;color:win.ink;font.pixelSize:20;font.bold:true;wrapMode:Text.Wrap}
            Label {Layout.fillWidth:true;text:win.slotDate+" · "+(win.planningTask?win.planningTask.minutes:0)+" minutes";color:win.muted;wrapMode:Text.Wrap}
            RowLayout {Layout.fillWidth:true
                IconAction {glyph:Theme.paths.previous;Accessible.name:"Previous planning day";onClicked:win.shiftSlots(-1)}
                Field {id:slotDateField;Layout.fillWidth:true;placeholderText:"YYYY-MM-DD";maximumLength:10;Accessible.name:"Date for available time slots";onAccepted:{win.slotDate=text;win.refreshSlots();}}
                IconAction {glyph:Theme.paths.next;Accessible.name:"Next planning day";onClicked:win.shiftSlots(1)}
                Action {text:"Find";onClicked:{win.slotDate=slotDateField.text;win.refreshSlots();}}
            }
            Label {Layout.fillWidth:true;visible:win.slotError!=="";text:win.slotError;color:win.danger;wrapMode:Text.Wrap}
            Repeater {model:win.suggestedSlots;delegate:Action {required property var modelData;Layout.fillWidth:true;text:modelData.time+" · "+modelData.minutes+" minutes to schedule";onClicked:{if(planner.scheduleTask(win.planningTask.id,win.planningTask.occurrenceDate,modelData.date,modelData.minute,win.planningTask.fingerprint))slotPopup.close();else {win.slotError=planner.error;win.suggestedSlots=[];}}}}
            Label {visible:win.suggestedSlots.length===0;Layout.fillWidth:true;text:"No suitable free time between 09:00 and 18:00 on this day. Choose another day or adjust the duration.";color:win.muted;wrapMode:Text.Wrap}
            Action {Layout.fillWidth:true;text:"Cancel";onClicked:slotPopup.close()}
        }
    }
    GlassPopup {
        motionEnabled:win.motionEnabled
        id:datePopup;anchors.centerIn:Overlay.overlay;width:360;modal:true;focus:true
        property string validation:""
        onOpened:{validation="";jumpDate.forceActiveFocus();jumpDate.selectAll();}
        function go(){var result=planner.resolveDate(jumpDate.text);if(result.error){validation=result.error;return;}win.goToDate(result.date);close();}
        background:Surface {glassOpacity:1}
        contentItem:ColumnLayout {spacing:12
            Label {text:"Jump to date";color:win.ink;font.pixelSize:20;font.weight:Font.DemiBold}
            Field {id:jumpDate;Layout.fillWidth:true;maximumLength:40;placeholderText:"2026-11-15 or tomorrow";Accessible.name:"Target date";onAccepted:datePopup.go()}
            Label {Layout.fillWidth:true;visible:datePopup.validation!=="";text:datePopup.validation;color:win.danger;wrapMode:Text.Wrap}
            RowLayout {Action {text:"Cancel";onClicked:datePopup.close()} Item {Layout.fillWidth:true} Action {text:"Open";primary:true;onClicked:datePopup.go()}}
        }
    }
    Timer {id:importReveal;interval:300;onTriggered:if(planner.importBusy)importProgressPopup.open()}
    Shortcut {sequence:"Escape";enabled:importProgressPopup.visible&&planner.importCancellable;onActivated:planner.cancelImport()}
    GlassPopup {
        id:importProgressPopup;objectName:"importProgressPopup";parent:Overlay.overlay;anchors.centerIn:parent
        motionEnabled:win.motionEnabled;width:Math.min(win.width-48,480);padding:22;modal:true;focus:true
        closePolicy:Popup.NoAutoClose
        background:Surface {glassOpacity:1;radius:22}
        contentItem:ColumnLayout {
            spacing:14
            BalancedTitle {Layout.fillWidth:true;sourceText:"Importing your calendar";color:win.ink;font.pixelSize:22;font.weight:Font.DemiBold}
            Label {Layout.fillWidth:true;text:planner.importStage;textFormat:Text.PlainText;color:win.muted;wrapMode:Text.Wrap}
            ColumnLayout {
                objectName:"importSkeleton";visible:planner.importProgress<50;Layout.fillWidth:true;spacing:10
                opacity:.55
                SequentialAnimation on opacity {
                    running:importProgressPopup.visible&&planner.importProgress<50&&win.motionEnabled;loops:Animation.Infinite
                    NumberAnimation {to:.85;duration:600;easing.type:Easing.InOutSine}
                    NumberAnimation {to:.4;duration:600;easing.type:Easing.InOutSine}
                }
                Repeater {model:3;delegate:ContinuousSurface {
                    required property int index
                    Layout.preferredWidth:index===1?220:300;Layout.preferredHeight:12;radius:5
                    color:Qt.rgba(win.tint.r,win.tint.g,win.tint.b,win.light?.2:.16)
                }}
                Label {text:"Reading backup details…";color:win.muted;font.pixelSize:Theme.type.caption}
            }
            ProgressBar {
                Layout.fillWidth:true;from:0;to:100;value:planner.importProgress
                Accessible.name:"Calendar import progress"
                background:ContinuousSurface {implicitHeight:8;radius:4;color:win.field}
                contentItem:Item {implicitHeight:8;ContinuousSurface {width:parent.width*parent.parent.visualPosition;height:parent.height;radius:4;color:win.accent}}
            }
            Label {Layout.fillWidth:true;text:planner.importProgress+"% · Existing entries stay unchanged until the import succeeds.";color:win.muted;font.pixelSize:13;font.features:({"tnum":1});wrapMode:Text.Wrap}
            Action {Layout.alignment:Qt.AlignRight;text:planner.importCancellable?"Cancel import":planner.importStage.indexOf("Cancelling")===0?"Cancelling…":"Finishing…";enabled:planner.importCancellable;onClicked:planner.cancelImport()}
        }
    }
    FileDialog {id:saveDialog;fileMode:FileDialog.SaveFile;onAccepted:planner.exportFile(selectedFile.toString(),win.exportKind)}
    FileDialog {id:importDialog;fileMode:FileDialog.OpenFile;nameFilters:["JSON backup (*.json)"];onAccepted:planner.startImport(selectedFile.toString())}
    ParallelAnimation {
        id:viewArrival
        NumberAnimation {target:workspace;property:"opacity";to:1;duration:220;easing.type:Easing.OutCubic}
        NumberAnimation {target:workspaceShift;property:"y";to:0;duration:260;easing.type:Easing.OutCubic}
    }
    Connections {
        target:planner
        function onImportStateChanged() {
            if(planner.importBusy){if(!importReveal.running&&!importProgressPopup.visible)importReveal.start();}
            else {importReveal.stop();importProgressPopup.close();if(win.quitAfterImport)win.requestQuit();}
        }
        function onEditRequested(event){editorSurface.openEvent(event);}
        function onCreateRequested(event){editorSurface.openDraft(event);}
        function onEventsChanged() {
            if (!editorSurface.modalOpen) editorSurface.events = planner.events
        }
        function onChanged() {
            if (win.calendarVisible || planner.view === "today") win.calendarPresentation = planner.view
            if (!editorSurface.modalOpen && Cal.key(editorSurface.selected) !== planner.selected)
                editorSurface.select(win.dateValue(planner.selected))
        }
    }
}
