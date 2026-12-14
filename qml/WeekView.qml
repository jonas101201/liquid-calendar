import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Theme.js" as Theme
import "Calendar.js" as Cal

Item {
    id: week

    required property date clockNow
    property string selectedKey: ""
    readonly property string today: Qt.formatDateTime(clockNow, "yyyy-MM-dd")
    readonly property int minute: clockNow.getHours() * 60 + clockNow.getMinutes()
    function keyFor(record) {
        return JSON.stringify([record.id, record.occurrenceDate, record.date])
    }
    onSelectedDateChanged: selectedKey = ""
    required property var days
    required property var records
    required property string selectedDate
    required property var groupFor
    required property Component allDayDelegate

    required property bool light
    required property bool motionEnabled
    required property bool appearanceAdjusting
    required property color tint
    required property color accent
    required property color ink
    required property color muted
    required property color line
    required property color danger
    required property color panelColor

    signal editRequested(string eventId, string occurrenceDate, rect bounds)
    signal moveRequested(string eventId, string occurrenceDate, string targetDate, int minute, string fingerprint)

    property alias timeline: timeline
    property alias weekHeader: weekHeader
    property alias timeAxis: timeAxis
    property alias weekHorizontalScroll: weekHorizontalScroll
    property alias weekVerticalScroll: weekVerticalScroll
    property alias weekEventRepeater: weekEventRepeater
    property alias linkConnections: linkConnections

    ColumnLayout {
        anchors.fill:parent;spacing:0
        Item {
            Layout.fillWidth:true;Layout.preferredHeight:80;clip:true
            Row {id:weekHeader;x:timeline.gutter-timeline.contentX;width:timeline.contentWidth-timeline.gutter;spacing:0
                Repeater {
                    model: week.days
                    delegate: Item {
                        required property var modelData
                        width: timeline.columnWidth
                        height: 80
                        Rectangle {width:1; height:parent.height; color:week.line}
                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.name
                                font.pixelSize: 14
                                color: week.muted
                            }
                            Rectangle {
                                property bool current: modelData.date === week.today
                                width: 36; height: 36; radius: 18
                                color: current ? week.accent : "transparent"
                                border.width: modelData.date === week.selectedDate ? 1 : 0
                                border.color: week.accent
                                Label {
                                    anchors.centerIn: parent
                                    text: modelData.number
                                    color: parent.current ? week.panelColor : week.ink
                                    font.pixelSize: 21
                                    font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                }
            }
            Rectangle {width:timeline.gutter;height:parent.height;color:week.panelColor}
            Rectangle {width:parent.width;height:1;anchors.bottom:parent.bottom;color:week.line}
        }
        ListView {
            id:allDayList;visible:count>0;Layout.fillWidth:true;Layout.preferredHeight:34;orientation:ListView.Horizontal;spacing:6;clip:true
            model:week.records.filter(function(v){return v.allDay;})
            delegate:week.allDayDelegate
            ScrollBar.horizontal:GlassScrollBar {light:week.light;accent:week.accent;motionEnabled:week.motionEnabled}
        }
        Flickable {
            id:timeline
            objectName:"timeline"
            Layout.fillWidth:true;Layout.fillHeight:true;clip:true
            readonly property real hourHeight:72
            readonly property real gutter:week.width<900?54:72
            readonly property int dayCount:Math.max(1, week.days.length)
            readonly property real columnWidth:(contentWidth-gutter)/dayCount
            contentWidth:Math.max(width,gutter+dayCount*week.records.reduce(function(n,v){return v.lanes > 1 ? Math.max(n,v.lanes*100) : n;},0));contentHeight:24*hourHeight
            readonly property string selectedDate:week.selectedDate
            function revealSelectedDay() {
                var index=week.days.findIndex(function(day){return day.date===selectedDate;});
                if(index>=0)contentX=Math.max(0,Math.min(contentWidth-width,gutter+(index+.5)*columnWidth-width/2));
            }
            onVisibleChanged:if(visible)Qt.callLater(revealSelectedDay)
            onSelectedDateChanged:if(visible)Qt.callLater(revealSelectedDay)
            onContentWidthChanged:contentX=Math.max(0,Math.min(contentX,contentWidth-width))
            ScrollBar.horizontal:GlassScrollBar {id:weekHorizontalScroll;light:week.light;accent:week.accent;motionEnabled:week.motionEnabled&&!week.appearanceAdjusting;active:timeline.contentWidth>timeline.width}
            Component.onCompleted:{contentY=7.5*hourHeight;Qt.callLater(revealSelectedDay);}
            boundsBehavior:Flickable.StopAtBounds
            ScrollBar.vertical:GlassScrollBar {id:weekVerticalScroll;light:week.light;accent:week.accent;motionEnabled:week.motionEnabled}
            Item {
                id:timeAxis
                parent:timeline
                width:timeline.gutter;height:timeline.height-(weekHorizontalScroll.visible?weekHorizontalScroll.height:0)
                z:25;clip:true
                Rectangle {anchors.fill:parent;color:week.panelColor}
                Repeater {model:24;delegate:Label {required property int index;x:8;y:index*timeline.hourHeight-timeline.contentY-height/2;font.features:({"tnum":1});text:(index<10?"0":"")+index+":00";color:week.muted;font.pixelSize:Theme.type.body}}
                MouseArea {anchors.fill:parent;onWheel:function(wheel){wheel.accepted=false;}}
            }
            Item {
                id:timeContent
                width:timeline.contentWidth;height:timeline.contentHeight
                Repeater {model:24;delegate:Item {required property int index;x:0;y:index*timeline.hourHeight;width:timeContent.width;height:timeline.hourHeight;Rectangle {x:timeline.gutter;y:0;width:parent.width-timeline.gutter;height:1;color:week.line} Rectangle {x:timeline.gutter;y:timeline.hourHeight/2;width:parent.width-timeline.gutter;height:1;color:week.light?"#0b0e254e":"#0affffff"}}}
                Repeater {
                    model:week.days
                    delegate:DropArea {
                        required property var modelData
                        required property int index
                        x:timeline.gutter+index*timeline.columnWidth;y:0;width:timeline.columnWidth;height:timeContent.height
                        enabled:!!modelData.date
                        keys:["liquid-calendar-event"]
                        Rectangle {anchors.left:parent.left;width:1;height:parent.height;color:week.line}
                        Rectangle {anchors.fill:parent;color:parent.containsDrag?Qt.rgba(week.tint.r,week.tint.g,week.tint.b,.2):index>=5?Qt.rgba(week.ink.r,week.ink.g,week.ink.b,.032):"transparent"}
                        Rectangle {
                            visible: modelData.date === week.today
                            width: parent.width
                            y: week.minute * timeline.hourHeight / 60
                            height: 2
                            color: week.accent
                            Rectangle {width:8; height:8; radius:4; anchors.verticalCenter:parent.verticalCenter; color:parent.color}
                        }
                        onDropped:function(drop){
                            var source=drop.source;
                            var steps=Math.round((drop.y-8-source.homeY)/timeline.hourHeight*4);
                            var minute=Math.max(0,Math.min(1439,source.record.start+steps*15));
                            week.moveRequested(source.record.id,source.record.occurrenceDate,modelData.date,minute,source.record.fingerprint);
                            drop.acceptProposedAction();
                        }
                    }
                }
                Canvas {
                    id:linkConnections;objectName:"linkedEventConnections";anchors.fill:parent;z:2
                    visible: records.some(function(e) { return !e.allDay && !e.nested && !e.hasNested && !!e.event.groupId })
                    onVisibleChanged: if (visible) requestPaint()
                    property var records:week.records
                    property real columnWidth:timeline.columnWidth
                    property color connectionColor:week.accent
                    onRecordsChanged:if (visible) requestPaint()
                    onColumnWidthChanged:if (visible) requestPaint()
                    onConnectionColorChanged:if (visible) requestPaint()
                    onWidthChanged:if (visible) requestPaint()
                    onHeightChanged:if (visible) requestPaint()
                    onPaint: {
                        var ctx=getContext("2d");ctx.reset();ctx.clearRect(0,0,width,height);
                        ctx.strokeStyle=connectionColor;ctx.lineWidth=2;ctx.globalAlpha=.65;
                        var groups=Object.create(null);
                        records.forEach(function(e){var id=e.event.groupId;if(id&&!e.allDay&&!e.nested&&!e.hasNested)(groups[id]||(groups[id]=[])).push(e);});
                        function bounds(e){var y=e.start/60*timeline.hourHeight+2;return {x:timeline.gutter+e.dayIndex*columnWidth+e.lane*columnWidth/e.lanes+3,y:y,w:Math.max(1,columnWidth*(e.laneSpan||1)/e.lanes-6),h:Math.min(1440*timeline.hourHeight/60-y,Math.max(20,e.segmentMinutes/60*timeline.hourHeight-4))};}
                        Object.keys(groups).forEach(function(id){
                            var peers=groups[id];
                            // Only connect visible segments within one day; badges identify cross-day links.
                            for(var i=0;i<peers.length;i++)for(var j=i+1;j<peers.length;j++) {
                                if(peers[i].id===peers[j].id||peers[i].date!==peers[j].date)continue;
                                var ra=bounds(peers[i]),rb=bounds(peers[j]),a,b;
                                if(ra.x+ra.w<=rb.x){a={x:ra.x+ra.w,y:ra.y+ra.h/2};b={x:rb.x,y:rb.y+rb.h/2};}
                                else if(rb.x+rb.w<=ra.x){a={x:ra.x,y:ra.y+ra.h/2};b={x:rb.x+rb.w,y:rb.y+rb.h/2};}
                                else if(ra.y<rb.y){a={x:ra.x+ra.w/2,y:ra.y+ra.h};b={x:rb.x+rb.w/2,y:rb.y};}
                                else {a={x:ra.x+ra.w/2,y:ra.y};b={x:rb.x+rb.w/2,y:rb.y+rb.h};}
                                ctx.beginPath();ctx.moveTo(a.x,a.y);ctx.bezierCurveTo(a.x,(a.y+b.y)/2,b.x,(a.y+b.y)/2,b.x,b.y);ctx.stroke();
                            }
                        });
                    }
                }
                Repeater {
                    id:weekEventRepeater
                    model:week.records.filter(function(v){return !v.allDay;})
                    delegate:ContinuousSurface {
                        id:eventBlock
                        required property var modelData
                        objectName:"weekEventBlock"
                        property var record:modelData
                        readonly property var group:week.groupFor(record)
                        readonly property real baseWidth:Math.max(1,timeline.columnWidth*(record.laneSpan||1)/record.lanes-6)
                        readonly property real homeX:timeline.gutter+record.dayIndex*timeline.columnWidth+record.lane*timeline.columnWidth/record.lanes+3+(record.nested?8+record.nestedLane*Math.max(1,baseWidth-16)/record.nestedLanes:0)
                        readonly property real homeY:record.nested?Math.max(record.start/60*timeline.hourHeight+2,record.parentStart/60*timeline.hourHeight+48):record.start/60*timeline.hourHeight+2
                        x:homeX;y:homeY;width:record.nested?Math.max(1,(baseWidth-16)/record.nestedLanes-(record.nestedLanes>1?4:0)):baseWidth
                        height:Math.max(1,Math.min((record.nested?record.parentEnd:1440)*timeline.hourHeight/60-homeY-(record.nested?6:0),Math.max(20,record.nested?record.end/60*timeline.hourHeight-homeY-2:record.segmentMinutes/60*timeline.hourHeight-4)))
                        readonly property bool selected: week.selectedKey === week.keyFor(record)
                        readonly property color foreground: selected ? week.panelColor : week.ink
                        readonly property color detail: selected ? foreground : week.muted
                        readonly property color eventTint: record.calendarColor || record.color
                        readonly property color surfaceColor: Theme.wash(eventTint,week.light,dragMouse.containsMouse)
                        radius:record.hasNested?10:8
                        border.width:group.id||dragMouse.containsMouse||dragMouse.drag.active?1:0
                        border.color:record.conflict?Qt.rgba(week.danger.r,week.danger.g,week.danger.b,.6):dragMouse.containsMouse||dragMouse.drag.active?Qt.rgba(week.tint.r,week.tint.g,week.tint.b,.6):Qt.rgba(eventTint.r,eventTint.g,eventTint.b,record.hasNested?.24:.18)
                        clip:true
                        Behavior on color {enabled:week.motionEnabled; ColorAnimation {duration:120; easing.type:Easing.OutCubic}}
                        color: selected ? week.accent : record.nested ? Qt.tint(week.panelColor,surfaceColor) : surfaceColor
                        Rectangle {x:4;y:8;width:3;height:Math.max(0,parent.height-16);radius:1;color:eventBlock.eventTint;opacity:eventBlock.record.hasNested?.55:.9}
                        z:dragMouse.drag.active?20:(record.nested?4:3)
                        Drag.active:dragMouse.drag.active;Drag.keys:["liquid-calendar-event"];Drag.source:eventBlock;Drag.hotSpot.x:width/2;Drag.hotSpot.y:8
                        // Keep the text in one uninterrupted part of the block.
                        readonly property var textArea: {
                            var top = 0, best = {top:0, height:0}
                            var start = Cal.clockMinutes(record.event.time) - (record.carry ? 1440 : 0)
                            for (var pause of record.event.breaks || []) {
                                var y = (start+pause.offset)*timeline.hourHeight/60 - homeY
                                if (y >= height) break
                                if (y-top >= 48) return {top:top,height:y-top}
                                if (y-top > best.height) best = {top:top,height:y-top}
                                top = Math.max(top,y+pause.minutes*timeline.hourHeight/60)
                            }
                            return height-top > best.height ? {top:top,height:height-top} : best
                        }
                        Column {
                            readonly property real inset: eventBlock.textArea.height < 38 ? 3 : 8
                            x:11; y:eventBlock.textArea.top+inset; spacing:3; clip:true
                            width:Math.max(0,eventBlock.width-x-inset)
                            height:Math.max(0,eventBlock.textArea.height-inset)
                            BalancedTitle {fullTextHint:false;width:parent.width;maximumLineCount:eventBlock.textArea.height>=70&&!eventBlock.record.hasNested?2:1;sourceText:eventBlock.record.title;textFormat:Text.PlainText;color:eventBlock.foreground;font.pixelSize:eventBlock.width<120?Theme.type.body:Theme.type.title;font.weight:Font.DemiBold;elide:Text.ElideRight}
                            Label {width:parent.width;visible:eventBlock.textArea.height>38;text:(eventBlock.record.carry?"Continued · ":"")+eventBlock.record.time+"–"+(Math.floor(eventBlock.record.end/60)<10?"0":"")+Math.floor(eventBlock.record.end/60)+":"+(eventBlock.record.end%60<10?"0":"")+(eventBlock.record.end%60);color:eventBlock.detail;font.pixelSize:Theme.type.body;font.features:({"tnum":1});elide:Text.ElideRight}
                            Label {visible:eventBlock.textArea.height>85&&!!eventBlock.group.id&&!eventBlock.record.hasNested&&!eventBlock.record.nested;width:parent.width;text:eventBlock.group.label;color:eventBlock.detail;font.pixelSize:Theme.type.caption;elide:Text.ElideRight}
                            Label {visible:eventBlock.textArea.height>95&&eventBlock.record.conflict&&!eventBlock.record.hasNested;width:parent.width;text:"Overlap";color:week.danger;font.pixelSize:Theme.type.caption;elide:Text.ElideRight}
                        }
                        Repeater {
                            model: eventBlock.record.event.breaks || []
                            delegate: Rectangle {
                                id: pauseBand
                                objectName: "breakBand"
                                required property var modelData
                                readonly property var source: eventBlock.record.event
                                readonly property int first: Cal.clockMinutes(source.time) + modelData.offset - (eventBlock.record.carry ? 1440 : 0)
                                readonly property int last: first + modelData.minutes
                                readonly property string interval: Cal.endTime(source.time,modelData.offset) + "–" + Cal.endTime(source.time,modelData.offset+modelData.minutes)
                                visible: first < 1440 && last > 0
                                y: Math.max(0, first * timeline.hourHeight / 60 - eventBlock.homeY)
                                height: Math.max(1, Math.min(1440,last) * timeline.hourHeight / 60 - eventBlock.homeY - y)
                                width: eventBlock.width
                                color: week.panelColor
                                Accessible.name: "Break " + interval
                            }
                        }
                        MouseArea {
                            id:dragMouse;anchors.fill:parent;hoverEnabled:true;drag.smoothed:false;drag.target:eventBlock.record.carry?null:eventBlock;drag.minimumX:timeline.gutter;drag.maximumX:timeContent.width-eventBlock.width;drag.minimumY:0;drag.maximumY:timeContent.height-eventBlock.height
                            onReleased:{eventBlock.Drag.drop();eventBlock.x=Qt.binding(function(){return eventBlock.homeX;});eventBlock.y=Qt.binding(function(){return eventBlock.homeY;});}
                            onClicked: week.selectedKey = week.keyFor(eventBlock.record)
                            onDoubleClicked: {
                                var bounds = eventBlock.mapToItem(week, 0, 0, eventBlock.width, eventBlock.height)
                                week.editRequested(eventBlock.record.id,eventBlock.record.occurrenceDate,bounds)
                            }
                        }
                        ToolTip.visible:dragMouse.containsMouse&&!dragMouse.drag.active;ToolTip.delay:400;ToolTip.text:record.time+" · "+record.title+(record.event.breaks?.length?"\n"+Cal.breakLabel(record.event):"")+(record.nested?"\nWithin: "+record.parentTitle:record.hasNested?"\nContains a linked event":"")+(group.id?"\n"+group.label+" · "+group.peers.map(function(e){return e.title;}).join(", "):"")+(record.conflict?"\nOverlaps another event":"")+"\nDouble-click to edit"
                    }
                }
            }
        }
    }
}
