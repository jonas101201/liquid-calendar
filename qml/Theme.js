.pragma library

function palette(light, accent) {
    if (accent.hslSaturation === 0) {
        return {
            ink: light ? "#181818" : "#f6f6f6",
            muted: light ? "#555555" : "#bcbcbc",
            panel: light ? "#f4f4f4" : "#222222",
            field: light ? "#ffffff" : "#303030",
            line: light ? "#dedede" : "#353535",
            backgroundStart: light ? "#ffffff" : "#181818",
            backgroundEnd: light ? "#ededed" : "#303030",
            secondary: light ? "#555555" : "#bcbcbc",
            lifted: light ? "#ededed" : "#303030"
        };
    }
    var hue=Math.max(0,accent.hslHue);
    function tone(saturation, luminance) {return Qt.hsla(hue,saturation,luminance,1);}
    return {
        ink:tone(.35,light?.13:.96),
        muted:tone(.25,light?.36:.76),
        panel:tone(.55,light?.985:.075),
        field:tone(.55,light?.955:.12),
        line:Qt.hsla(hue,.45,light?.35:.75,light?.18:.16),
        backgroundStart:tone(.7,light?.965:.04),
        backgroundEnd:Qt.hsla((hue+.045)%1,.6,light?.935:.14,1),
        secondary:Qt.hsla((hue+.075)%1,.7,.65,1),
        lifted:tone(.5,light?.93:.17)
    };
}

// Shared Lyven metrics and color treatments.
var type = { caption: 13, body: 14, title: 16, heading: 20 }
var icon = { size: 18, stroke: 1.6 }
function onColor(c) {
    function linear(x) { return x <= .04045 ? x/12.92 : Math.pow((x+.055)/1.055, 2.4) }
    return .2126*linear(c.r)+.7152*linear(c.g)+.0722*linear(c.b) > .179 ? "#000000" : "#ffffff"
}
function wash(c, light, hovered) {
    return Qt.rgba(c.r, c.g, c.b, (light ? .12 : .16) + (hovered ? .06 : 0))
}
var paths = {
    previous: "M11 3L5 9l6 6",
    next: "M7 3l6 6-6 6",
    add: "M9 2v14M2 9h14",
    more: "M2 9h1M8.5 9h1M15 9h1",
    edit: "M3 11l9-9 4 4-9 9-5 1zM10 4l4 4",
    clock: "M9 1.5a7.5 7.5 0 1 0 .01 0M9 5v4l3 2"
}
